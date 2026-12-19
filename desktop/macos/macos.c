/* AppKit binding through the Objective-C runtime (no headers or SDK needed at
 * build time beyond libc).
 *
 * Exports the luna_macos_* shim ABI (protocol v10) described in docs/host-protocol.md.
 * Element kinds: 1 column, 2 label, 3 button, 4 row, 5 input, 6 scroll,
 * 7 checkbox, 8 toggle, 9 textarea, 10 image, 11 select, 12 progress,
 * 13 slider.
 * Event kinds: 0 closed, 1 resized (id=win), 2 pressed, 3 text, 4 toggled,
 * 5 focus, 6 selection, 7 scrolled, 8 key, 9 composition, 10 close-requested,
 * 11 activated, 12 theme-changed, 13 menu-selected, 14 clipboard-read,
 * 15 dialog-result, 16 option-selected, 17 value-changed, 18 image-decoded,
 * 19 clicked, 20 double-clicked, 21 pointer-entered, 22 pointer-exited, 23 pointer-down,
 * 24 pointer-up, 25 submitted, 26 files-dropped, 27 pointer-dragged (a, b = offset from the press in points),
 * 28 tray-activated (protocol v9), 29 window-moved (id=win, a, b = x, y of the window's top-left corner in points),
 * 30 timer-fired (id=tag) (protocol v10). */
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <ctype.h>
#include <stdio.h>
#ifdef __APPLE__
#include <dlfcn.h>
#include <pthread.h>
extern int pthread_main_np(void);
typedef void *Id;
typedef void *Sel;
typedef struct { double x,y; } Point;
typedef struct { double width,height; } Size;
typedef struct { Point origin; Size size; } Rect;
typedef struct { unsigned long location,length; } Range;
typedef struct Win {
  int id;
  Id window, content;
  int width, height, resized, tracking;
  int px, py, pos_known;       /* the last position reported (points, y down from the top of the primary screen) */
  int minw, minh, maxw, maxh;  /* content size limits (0 = none), protocol v10 */
  struct Win *next;
} Win;
typedef struct Vis {
  int has_color,has_bg,has_bc;
  unsigned color,bg,bc; /* 0xrrggbbaa */
  int size100,weight,align,radius100,opacity1000,bw100;
  int bt,br,bb,bl,pt,pr,pb,pl; /* per-side border widths and leaf text padding, logical px * 100 */
  int clip,scroll_x;
  char family[128];
} Vis;
typedef struct Node {
  int id,parent,kind,win_id,cursor,dead;
  Id view;   /* placed with setFrame: (the scroll view for scroll and textarea) */
  Id inner;  /* scroll: the flipped document view; textarea: the NSTextView */
  Id host;   /* the view this node was added to */
  Id deco;   /* column/row: an empty layer-backed view that paints the container's background and border; label/input: the same view
              * behind the control, at the node's whole frame, while the control itself sits inset (see place_node) */
  int has_frame, fx, fy, fw, fh; /* the node's whole frame as last placed by luna_macos_frame (the control's frame is inset from it) */
  Id deffont; /* the control's font as created (retained), restored when a style sets no font */
  int has_vis; struct Vis *vis; /* the last visual style applied (kept to re-apply after SetText) */
  Id sides[4]; /* top, right, bottom, left border edges (retained CALayers) while the four border widths differ */
  int composing, sel_start, sel_end;
  Id image;  /* image: the decoded NSImage (retained), its point size is its pixel size */
  int fit;   /* image: 0 contain, 1 cover, 2 fill, 3 original */
  Id menu;   /* the context menu (an NSMenu, retained) */
  int ord;   /* position among the siblings (the order the core keeps) */
  struct Node *par; /* the parent node (NULL for a window root); outlives its children */
  int interact, hover, pressed, dbl; /* protocol v8: SetInteractive bits (1 click, 2 double, 4 hover, 8 press, 16 drag) and the pointer state */
  double prx, pry;   /* where the primary button went down (window points): a drag is reported relative to it */
  int ldx, ldy;      /* the last drag offset reported */
  int focusable;     /* protocol v10: a container, label or image that takes keyboard focus (click, Tab, Focus) */
  int password;      /* input: shows bullets (a secure cell is installed) */
  int slide_last;    /* slider: the last integer position known to the core (set by SetSliderPosition or reported), so a drag reports each position once */
  struct Node *next;
} Node;
typedef struct Event { int kind,id,a,b; char *text; struct Event *next; } Event;
/* The view that stands for the whole node: its decoration view when it has one, else the control itself. */
#define OUTER_OF(n) ((n)->deco ? (n)->deco : (n)->view)
static void *appkit,*objc;
static Id app,target,pool;
static Win *wins;
static Node *nodes;
static Event *head,*tail;
static int closed, suppress_change, suppress_scroll, in_key_equivalent, focused_id, last_dark, observing_theme;
static Event cur;
/* Foreign-thread wakeup state; see luna_macos_wakeup. Guarded by wake_lock. */
static pthread_mutex_t wake_lock = PTHREAD_MUTEX_INITIALIZER;
static int wake_pending;
static Id wake_app;     /* set while the loop is armed; guarded by wake_lock */
static int class_registered;
#define PROBE_KINDS 14
static Id probe_view[PROBE_KINDS];    /* measurement probes by element kind (retained) */
static Id probe_deffont[PROBE_KINDS];
static int mfont_size,mfont_weight;
static char mfont_family[128];
static int measured_height;
static void *send_msg;
#if defined(__x86_64__)
static void *send_stret;
#endif
static Id (*get_class)(const char *);
static Sel (*selector)(const char *);
static Id (*allocate_class)(Id,const char *,size_t);
static Id (*set_class)(Id,Id);
static void (*register_class)(Id);
static void *(*get_impl)(Id,Sel);
static int (*add_method)(Id,Sel,void *,const char *);

#define M0(obj,name) ((Id (*)(Id,Sel))send_msg)(obj,selector(name))
#define MV0(obj,name) ((void (*)(Id,Sel))send_msg)(obj,selector(name))
#define MV1(obj,name,arg) ((void (*)(Id,Sel,Id))send_msg)(obj,selector(name),arg)
#define MVL(obj,name,arg) ((void (*)(Id,Sel,long))send_msg)(obj,selector(name),(long)(arg))
#define ML0(obj,name) ((long (*)(Id,Sel))send_msg)(obj,selector(name))
static Win *find_win(int id) { for(Win *w=wins;w;w=w->next) if(w->id==id) return w; return NULL; }
static Win *win_for_nswindow(Id nw) { for(Win *w=wins;w;w=w->next) if(w->window==nw) return w; return NULL; }
static void free_node(struct Node *n);
static Node *find(int id) { for(Node *n=nodes;n;n=n->next) if(!n->dead && n->id==id) return n; return NULL; }
static char *copy_cstr(const unsigned char *s,int len) {
  if(len<0 || memchr(s,0,(size_t)len)) return NULL;
  char *p=malloc((size_t)len+1); if(!p) return NULL;
  if(len>0) memcpy(p,s,(size_t)len);
  p[len]=0; return p;
}
static void free_node(Node *n) {
  for(int i=0;i<4;i++) if(n->sides[i]) MV0(n->sides[i],"release");
  if(n->deffont) MV0(n->deffont,"release");
  if(n->image) MV0(n->image,"release");
  if(n->menu) MV0(n->menu,"release");
  free(n->vis);
  free(n);
}
static Id str(const unsigned char *s,int len) {
  if(len<0 || memchr(s,0,(size_t)len)) return NULL;
  Id cls=get_class("NSString");
  return ((Id (*)(Id,Sel,const void *,unsigned long,unsigned long))send_msg)(cls,selector("stringWithBytes:length:encoding:"),s,(unsigned long)len,4);
}
static Id cstr(const char *s) { return str((const unsigned char *)s,(int)strlen(s)); }
static const char *utf8(Id nsstring) {
  return nsstring ? ((const char *(*)(Id,Sel))send_msg)(nsstring,selector("UTF8String")) : NULL;
}
static Rect rect_of(Id obj,const char *name) {
  Rect r;
#if defined(__x86_64__)
  ((void (*)(Rect *,Id,Sel))send_stret)(&r,obj,selector(name));
#else
  r=((Rect (*)(Id,Sel))send_msg)(obj,selector(name));
#endif
  return r;
}
/* Events whose `id` is a node (the others carry a window, menu item or tag). */
static int is_node_event(int kind) { return (kind>=2 && kind<=9) || (kind>=16 && kind<=25); }
static void enqueue(int kind,int id,int a,int b,const char *text) {
  Event *e=calloc(1,sizeof(*e)); if(!e) { closed=1; return; }
  if(text) { e->text=strdup(text); if(!e->text) { free(e); closed=1; return; } }
  e->kind=kind; e->id=id; e->a=a; e->b=b; if(tail) tail->next=e; else head=e; tail=e;
}
static int detect_dark_theme(void) {
  if(!app) return 0;
  Id eff=M0(app,"effectiveAppearance"); if(!eff) return 0;
  const char *nm=utf8(M0(eff,"name"));
  return (nm && strstr(nm,"Dark")!=NULL) ? 1 : 0;
}
static Node *node_for_view(Id v) {
  for(Node *n=nodes;n;n=n->next) if(!n->dead && (n->view==v || n->inner==v || (!n->view && n->deco==v))) return n;
  return NULL;
}
/* The view that holds keyboard focus for a node (protocol v10): a container's decoration view, a scroll container's
 * document view, a text area's text view, otherwise the control itself. */
static Id focus_target(const Node *n) {
  if(n->kind==1 || n->kind==4) return n->deco;
  if(n->kind==6 || n->kind==9) return n->inner;
  return n->view;
}
/* acceptsFirstResponder of the container, label, image and scroll document views: only a node made focusable. */
static signed char on_accepts_responder(Id self,Sel sel) {
  (void)sel;
  for(Node *n=nodes;n;n=n->next) if(!n->dead && n->focusable && focus_target(n)==self) return 1;
  return 0;
}
static Node *node_for_responder(Id r) {
  if(!r) return NULL;
  Node *n=node_for_view(r);
  if(n) return n;
  Id d=M0(r,"delegate");
  return d ? node_for_view(d) : NULL;
}
static void poll_focus(void) {
  Id kw=app ? M0(app,"keyWindow") : NULL;
  if(!kw) { Win *w0=find_win(0); kw=w0 ? w0->window : NULL; }
  if(!kw) return;
  Node *n=node_for_responder(M0(kw,"firstResponder"));
  int id=n ? n->id : 0;
  if(id!=focused_id) {
    if(focused_id) enqueue(5,focused_id,0,0,NULL);
    if(id) enqueue(5,id,1,0,NULL);
    focused_id=id;
  }
}
static void on_click(Id self,Sel sel,Id sender) {
  (void)self;(void)sel;
  enqueue(2,(int)ML0(sender,"tag"),0,0,NULL);
}
static void on_toggle(Id self,Sel sel,Id sender) {
  (void)self;(void)sel;
  if(suppress_change) return;
  enqueue(4,(int)ML0(sender,"tag"),ML0(sender,"state")==1,0,NULL);
}
static void on_menu(Id self,Sel sel,Id sender) {
  (void)self;(void)sel;
  /* A menu item's shortcut is display only (as with the GTK accelerator label and the Win32 menu text): the core
   * matches the chord from the KeyPressed event, so a Cmd+key that AppKit routes to a menu item through its key
   * equivalent must not also report MenuSelected. */
  if(in_key_equivalent) return;
  enqueue(13,(int)ML0(sender,"tag"),0,0,NULL);
}
/* ---- System tray and notifications (protocol v9, set ops 33..36) ----
 * An NSStatusItem in the menu bar; its menu is a plain NSMenu whose items reuse the `lunaMenu:` action, so a choice is
 * a MenuSelected like every other menu. A left click is TrayActivated; a right click (or Control-click) opens the
 * menu: AppKit would otherwise open an attached menu on every click and never report the activation. */
static Id tray_item,tray_menu;
static int tray_menu_items,tray_clicks;
static char tray_text[512];
static char last_notify[8400];
static int notify_count,notify_delivered;
static void on_tray(Id self,Sel sel,Id sender) {
  (void)self;(void)sel;(void)sender;
  Id ev=M0(app,"currentEvent");
  long type=ev ? ML0(ev,"type") : 0; /* NSEventTypeRightMouseUp = 4 */
  unsigned long mods=ev ? (unsigned long)ML0(ev,"modifierFlags") : 0; /* NSEventModifierFlagControl = 1 << 18 */
  int right=type==4 || (mods & (1UL<<18));
  if(right && tray_menu && tray_menu_items>0 && tray_item) {
    Id button=M0(tray_item,"button");
    MV1(tray_item,"setMenu:",tray_menu);
    if(button) MV1(button,"performClick:",NULL);
    MV1(tray_item,"setMenu:",NULL);
  } else {
    tray_clicks++;
    enqueue(28,0,0,0,NULL);
  }
}
static void on_select(Id self,Sel sel,Id sender) {
  (void)self;(void)sel;
  enqueue(16,(int)ML0(sender,"tag"),(int)ML0(sender,"indexOfSelectedItem"),0,NULL);
}
static void on_slide(Id self,Sel sel,Id sender) {
  (void)self;(void)sel;
  double v=((double (*)(Id,Sel))send_msg)(sender,selector("doubleValue"));
  int pos=(int)(v+0.5);
  Node *n=node_for_view(sender);
  if(n) { if(n->slide_last==pos) return; n->slide_last=pos; } /* a drag across one position reports it once */
  enqueue(17,(int)ML0(sender,"tag"),pos,0,NULL);
}
static void report_text(Node *n,Id view_or_editor_text) {
  const char *text=utf8(view_or_editor_text);
  if(!text) { closed=1; return; }
  enqueue(3,n->id,0,0,text);
}
static void on_change(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  if(suppress_change) return;
  Id view=M0(note,"object"); Node *n=node_for_view(view);
  if(!n || n->kind!=5) return;
  Id editor=M0(view,"currentEditor");
  if(editor && (unsigned char)ML0(editor,"hasMarkedText")) {
    Range r=((Range (*)(Id,Sel))send_msg)(editor,selector("markedRange"));
    Id marked=((Id (*)(Id,Sel,Range))send_msg)(M0(editor,"string"),selector("substringWithRange:"),r);
    const char *t=utf8(marked);
    n->composing=1; enqueue(9,n->id,0,0,t ? t : "");
    return;
  }
  if(n->composing) { n->composing=0; enqueue(9,n->id,0,0,""); }
  report_text(n,M0(view,"stringValue"));
}
static void on_text_did_change(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  if(suppress_change) return;
  Id tv=M0(note,"object"); Node *n=node_for_view(tv);
  if(!n || n->kind!=9) return;
  if((unsigned char)ML0(tv,"hasMarkedText")) {
    Range r=((Range (*)(Id,Sel))send_msg)(tv,selector("markedRange"));
    Id marked=((Id (*)(Id,Sel,Range))send_msg)(M0(tv,"string"),selector("substringWithRange:"),r);
    const char *t=utf8(marked);
    n->composing=1; enqueue(9,n->id,0,0,t ? t : "");
    return;
  }
  if(n->composing) { n->composing=0; enqueue(9,n->id,0,0,""); }
  report_text(n,M0(tv,"string"));
}
static void on_selection(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  Id tv=M0(note,"object"); Node *n=node_for_responder(tv);
  if(!n || (n->kind!=5 && n->kind!=9)) return;
  Range r=((Range (*)(Id,Sel))send_msg)(tv,selector("selectedRange"));
  int s=(int)r.location, e=(int)(r.location+r.length);
  if(n->sel_start==s && n->sel_end==e) return;
  n->sel_start=s; n->sel_end=e;
  enqueue(6,n->id,s,e,NULL);
}
static void on_scrolled(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  if(suppress_scroll) return; /* ScrollTo from the core is not a user scroll: no echo */
  Id clip=M0(note,"object");
  for(Node *n=nodes;n;n=n->next) if(!n->dead && n->kind==6 && M0(n->view,"contentView")==clip) {
    Rect b=rect_of(clip,"bounds");
    enqueue(7,n->id,(int)b.origin.x,(int)b.origin.y,NULL);
    return;
  }
}
static signed char on_should_close(Id self,Sel sel,Id sender) {
  (void)self;(void)sel;
  Win *w=win_for_nswindow(sender);
  if(w) enqueue(10,w->id,0,0,NULL);
  return 0; /* defer closing to core */
}
static void on_close(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  Win *w=win_for_nswindow(M0(note,"object"));
  if(w && w->id==0) closed=1;
}
static void on_become_key(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  Win *w=win_for_nswindow(M0(note,"object"));
  if(w) enqueue(11,w->id,1,0,NULL);
}
static void on_resign_key(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  Win *w=win_for_nswindow(M0(note,"object"));
  if(w) enqueue(11,w->id,0,0,NULL);
}
static void on_resize(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  Win *w=win_for_nswindow(M0(note,"object"));
  if(!w || !w->content) return;
  Rect r=rect_of(w->content,"bounds");
  int ww=(int)r.size.width, hh=(int)r.size.height;
  if(ww!=w->width || hh!=w->height) { w->width=ww; w->height=hh; w->resized=1; }
}
/* The top-left corner of a window in points, y down from the top of the primary screen. */
static void win_position(Win *w,int *x,int *y) {
  *x=0; *y=0; if(!w || !w->window) return;
  Id screens=M0(get_class("NSScreen"),"screens");
  Id primary=(screens && ML0(screens,"count")>0) ? ((Id (*)(Id,Sel,unsigned long))send_msg)(screens,selector("objectAtIndex:"),0UL) : NULL;
  Rect pf=primary ? rect_of(primary,"frame") : (Rect){{0,0},{0,0}};
  Rect f=rect_of(w->window,"frame");
  *x=(int)f.origin.x; *y=(int)(pf.size.height-(f.origin.y+f.size.height));
}
static void on_moved(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  Win *w=win_for_nswindow(M0(note,"object")); if(!w) return;
  int x,y; win_position(w,&x,&y);
  if(w->pos_known && (x!=w->px || y!=w->py)) enqueue(29,w->id,x,y,NULL);
  w->px=x; w->py=y; w->pos_known=1;
}
void luna_macos_wakeup(void);
static void on_timer(Id self,Sel sel,Id timer) {
  (void)self;(void)sel;
  Id info=M0(timer,"userInfo"); if(!info) return;
  enqueue(30,((int (*)(Id,Sel))send_msg)(info,selector("intValue")),0,0,NULL);
  luna_macos_wakeup(); /* a timer does not end a blocked poll by itself */
}
static void on_backing(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  Win *w=win_for_nswindow(M0(note,"object"));
  if(w) w->resized=1;
}
static void on_observe(Id self,Sel sel,Id key,Id obj,Id change,void *ctx) {
  (void)self;(void)sel;(void)key;(void)obj;(void)change;(void)ctx;
  int d=detect_dark_theme();
  if(d!=last_dark) { last_dark=d; enqueue(12,0,d,0,NULL); }
}
static Id cursor_for(int code) {
  Id cls=get_class("NSCursor");
  switch(code) {
  case 1: return M0(cls,"pointingHandCursor");
  case 2: return M0(cls,"IBeamCursor");
  case 4: return M0(cls,"crosshairCursor");
  case 5: return M0(cls,"operationNotAllowedCursor");
  case 6: return M0(cls,"resizeLeftRightCursor");
  case 7: return M0(cls,"resizeUpDownCursor");
  default: return M0(cls,"arrowCursor");
  }
}
static signed char on_flipped(Id self,Sel sel) { (void)self;(void)sel; return 1; }
/* A container's decoration view never takes the mouse (the controls it sits
 * under do), except for the right click of a container with a context menu:
 * the empty area of the container is then the target of the menu. */
static Id on_hit_test(Id self,Sel sel,Point p) {
  (void)sel;
  for(Node *n=nodes;n;n=n->next) {
    if(!n->dead && n->deco==self && (n->menu || (n->interact&(1|2|8|16)))) {
      Rect f=rect_of(self,"frame");
      if(p.x>=f.origin.x && p.x<f.origin.x+f.size.width && p.y>=f.origin.y && p.y<f.origin.y+f.size.height) return self;
    }
  }
  return NULL;
}
/* A label shows its context menu on a right click: a plain non-selectable NSTextField returns none from menuForEvent:. */
static Id on_label_menu(Id self,Sel sel,Id event) {
  (void)sel;(void)event;
  return M0(self,"menu");
}
/* The space a node's border (only when a border colour is set) and, for a label, its padding take on each side, in
 * points. Taffy already reserved all of it inside the node's frame; the content (a label's text, an image) lives in
 * what is left: an image draws inside it, a label's NSTextField is framed inside it (see place_node). */
static void vis_insets(const Vis *v,int with_padding,double *t,double *r,double *b,double *l) {
  *t=*r=*b=*l=0;
  if(!v) return;
  if(v->has_bc) { *t+=v->bt/100.0; *r+=v->br/100.0; *b+=v->bb/100.0; *l+=v->bl/100.0; }
  if(with_padding) { *t+=v->pt/100.0; *r+=v->pr/100.0; *b+=v->pb/100.0; *l+=v->pl/100.0; }
}
/* A right click that no control handled reaches the content (or scroll document) view: show the context menu of the
 * innermost node under the pointer. */
static void on_right_mouse_down(Id self,Sel sel,Id event) {
  (void)sel;
  Point wp=((Point (*)(Id,Sel))send_msg)(event,selector("locationInWindow"));
  Point p=((Point (*)(Id,Sel,Point,Id))send_msg)(self,selector("convertPoint:fromView:"),wp,NULL);
  Node *best=NULL; double best_area=0;
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || !n->menu || n->host!=self) continue;
    Id outer=OUTER_OF(n); if(!outer) continue;
    Rect f=rect_of(outer,"frame");
    if(p.x<f.origin.x || p.x>=f.origin.x+f.size.width || p.y<f.origin.y || p.y>=f.origin.y+f.size.height) continue;
    double area=f.size.width*f.size.height;
    if(!best || area<best_area) { best=n; best_area=area; }
  }
  if(best) ((void (*)(Id,Sel,Id,Id,Id))send_msg)(get_class("NSMenu"),selector("popUpContextMenu:withEvent:forView:"),best->menu,event,OUTER_OF(best));
}
/* An image view: draws the node's NSImage inside its bounds by the node's fit. */
static void on_draw_image(Id self,Sel sel,Rect dirty) {
  (void)sel;(void)dirty;
  Node *n=node_for_view(self); if(!n || !n->image) return;
  Rect b=rect_of(self,"bounds");
  Size isz=((Size (*)(Id,Sel))send_msg)(n->image,selector("size"));
  /* the border is drawn by the layer over the node's whole frame: the picture lives inside it */
  double it,ir,ib,il; vis_insets(n->vis,0,&it,&ir,&ib,&il);
  double ox=il, oy=it;
  double iw=isz.width, ih=isz.height, bw=b.size.width-il-ir, bh=b.size.height-it-ib;
  if(iw<=0 || ih<=0 || bw<=0 || bh<=0) return;
  Rect dst={{0,0},{bw,bh}}, src={{0,0},{iw,ih}};
  if(n->fit==0) {
    double r=bw/iw<bh/ih ? bw/iw : bh/ih;
    dst.size.width=iw*r; dst.size.height=ih*r;
    dst.origin.x=(bw-dst.size.width)/2; dst.origin.y=(bh-dst.size.height)/2;
  } else if(n->fit==1) {
    double r=bw/iw>bh/ih ? bw/iw : bh/ih;
    src.size.width=bw/r; src.size.height=bh/r;
    src.origin.x=(iw-src.size.width)/2; src.origin.y=(ih-src.size.height)/2;
  } else if(n->fit==3) {
    if(iw<=bw) { dst.origin.x=(bw-iw)/2; dst.size.width=iw; } else { src.origin.x=(iw-bw)/2; src.size.width=bw; }
    if(ih<=bh) { dst.origin.y=(bh-ih)/2; dst.size.height=ih; } else { src.origin.y=(ih-bh)/2; src.size.height=bh; }
  }
  dst.origin.x+=ox; dst.origin.y+=oy; /* the view is flipped: the top inset is the y offset */
  /* image space is unflipped: the source rectangle counts from the bottom */
  src.origin.y=ih-(src.origin.y+src.size.height);
  ((void (*)(Id,Sel,Rect,Rect,unsigned long,double,signed char,Id))send_msg)(n->image,
    selector("drawInRect:fromRect:operation:fraction:respectFlipped:hints:"),dst,src,2UL,1.0,1,NULL);
}
static void on_reset_cursors(Id self,Sel sel) {
  (void)sel;
  /* Containers (their decoration view) first, so the controls on top of them win where the rectangles overlap. */
  for(int pass=0;pass<2;pass++) {
    for(Node *n=nodes;n;n=n->next) {
      Id outer = pass==0 ? (n->view ? NULL : n->deco) : OUTER_OF(n);
      if(!n->dead && n->cursor>0 && n->host==self && outer) {
        Rect r=rect_of(outer,"frame");
        ((void (*)(Id,Sel,Rect,Id))send_msg)(self,selector("addCursorRect:cursor:"),r,cursor_for(n->cursor));
      }
    }
  }
}


/* ---- Visual style (protocol v5, set op 18) ----
 *
 * Every view that can show a background is layer backed (wantsLayer = YES):
 * background colour, border width/colour and corner radius go to its CALayer,
 * opacity to alphaValue. Text colour, NSFont (size / weight / family) and
 * alignment go to the control itself (NSTextField, NSTextView) or, for an
 * NSButton, into its attributedTitle (re-applied after every SetText, since
 * setTitle: would drop it). Containers have no view of their own in this
 * backend, so each column/row owns an empty "LunaDecoView" (hit-test
 * transparent) that is added before its children and framed with the container.
 * NSButton's bezel is drawn above a layer background, so a plain push button
 * with a background colour is made borderless (the layer then is its face);
 * a toggle or checkbox keeps its bezel and only gets text styling and layer
 * decoration around it. */
static int parse_color(const char *f,int *has,unsigned *out) {
  if(f[0]=='-' && f[1]==0) { *has=0; *out=0; return 0; }
  if(strlen(f)!=8) return -1;
  unsigned v=0;
  for(int i=0;i<8;i++) {
    int c=f[i],d;
    if(c>='0' && c<='9') d=c-'0'; else if(c>='a' && c<='f') d=c-'a'+10; else if(c>='A' && c<='F') d=c-'A'+10; else return -1;
    v=(v<<4)|(unsigned)d;
  }
  *has=1; *out=v; return 0;
}
static int split_tabs(char *line,char **fields,int max) {
  int n=0; char *p=line;
  while(n<max) {
    fields[n++]=p;
    char *t=strchr(p,'\t');
    if(!t) break;
    *t=0; p=t+1;
  }
  return n;
}
static int parse_visual(const unsigned char *text,int len,int bw100,Vis *v) {
  char *buf=copy_cstr(text,len); if(!buf) return -1;
  char *f[20]; int n=split_tabs(buf,f,20);
  int ok = n==20 && strcmp(f[0],"v2")==0
    && parse_color(f[1],&v->has_color,&v->color)==0
    && parse_color(f[2],&v->has_bg,&v->bg)==0
    && parse_color(f[3],&v->has_bc,&v->bc)==0;
  if(ok) {
    v->size100=atoi(f[4]); v->weight=atoi(f[5]); v->align=atoi(f[6]);
    v->radius100=atoi(f[7]); v->opacity1000=atoi(f[8]); v->bw100=bw100;
    v->bt=atoi(f[9]); v->br=atoi(f[10]); v->bb=atoi(f[11]); v->bl=atoi(f[12]);
    v->pt=atoi(f[13]); v->pr=atoi(f[14]); v->pb=atoi(f[15]); v->pl=atoi(f[16]);
    if(v->bt<0) v->bt=0; if(v->br<0) v->br=0; if(v->bb<0) v->bb=0; if(v->bl<0) v->bl=0;
    if(v->pt<0) v->pt=0; if(v->pr<0) v->pr=0; if(v->pb<0) v->pb=0; if(v->pl<0) v->pl=0;
    v->clip=atoi(f[17])!=0; v->scroll_x=atoi(f[18])!=0;
    size_t k=0;
    for(const char *c=f[19];*c && k<sizeof v->family-1;c++) v->family[k++]=*c;
    v->family[k]=0;
  }
  free(buf);
  return ok ? 0 : -1;
}
static Id ns_color(unsigned c) {
  return ((Id (*)(Id,Sel,double,double,double,double))send_msg)(get_class("NSColor"),selector("colorWithSRGBRed:green:blue:alpha:"),
    (double)((c>>24)&255)/255.0,(double)((c>>16)&255)/255.0,(double)((c>>8)&255)/255.0,(double)(c&255)/255.0);
}
static void *cg_color(unsigned c) { return ((void *(*)(Id,Sel))send_msg)(ns_color(c),selector("CGColor")); }
static double point_size(Id font) { return font ? ((double (*)(Id,Sel))send_msg)(font,selector("pointSize")) : 13.0; }
/* An NSFont for size*100 / weight / family; `base` supplies the size when none is given. NULL = default. */
static Id make_font(Id base,int size100,int weight,const char *family) {
  int named = family[0] && strcmp(family,"system")!=0 && strcmp(family,"sans-serif")!=0;
  if(size100<=0 && weight<=0 && !named) return NULL;
  double size = size100>0 ? (double)size100/100.0 : point_size(base);
  double w = weight>=700 ? 0.4 : weight>=600 ? 0.3 : weight>=500 ? 0.23 : 0.0; /* NSFontWeightBold/Semibold/Medium/Regular */
  Id cls=get_class("NSFont"), font=NULL;
  if(strcmp(family,"monospace")==0) {
    if(((signed char (*)(Id,Sel,Sel))send_msg)(cls,selector("respondsToSelector:"),selector("monospacedSystemFontOfSize:weight:")))
      font=((Id (*)(Id,Sel,double,double))send_msg)(cls,selector("monospacedSystemFontOfSize:weight:"),size,w);
    if(!font) font=((Id (*)(Id,Sel,double))send_msg)(cls,selector("userFixedPitchFontOfSize:"),size);
  } else if(named) {
    Id mgr=M0(get_class("NSFontManager"),"sharedFontManager");
    long mw = weight>=700 ? 9 : weight>=600 ? 8 : weight>=500 ? 6 : 5; /* NSFontManager's 0..15 weight scale */
    Id fam=cstr(family);
    if(fam) font=((Id (*)(Id,Sel,Id,unsigned long,long,double))send_msg)(mgr,selector("fontWithFamily:traits:weight:size:"),fam,0UL,mw,size);
  }
  if(!font) font=((Id (*)(Id,Sel,double,double))send_msg)(cls,selector("systemFontOfSize:weight:"),size,w);
  return font;
}
static long ns_align(int a) { return a==1 ? 2 : a==2 ? 1 : 0; } /* NSTextAlignment: left 0, right 1, center 2 */
/* The attributed title of a button for the node's current style. */
static void style_button_title(Node *n) {
  if(!n->has_vis || !n->vis) return;
  Vis *v=n->vis;
  Id title=M0(n->view,"title");
  Id font = make_font(n->deffont,v->size100,v->weight,v->family);
  if(!v->has_color && !font && v->align<0) { MV1(n->view,"setTitle:",title); return; }
  Id *k_color=(Id *)dlsym(appkit,"NSForegroundColorAttributeName");
  Id *k_font=(Id *)dlsym(appkit,"NSFontAttributeName");
  Id *k_para=(Id *)dlsym(appkit,"NSParagraphStyleAttributeName");
  if(!k_color || !k_font || !k_para) return;
  Id keys[3], vals[3]; int c=0;
  Id para=M0(M0(get_class("NSMutableParagraphStyle"),"alloc"),"init");
  ((void (*)(Id,Sel,long))send_msg)(para,selector("setAlignment:"),v->align<0 ? (n->kind==7 ? 0L : 2L) : ns_align(v->align)); /* default: a checkbox's label is left aligned, a button's centred */
  keys[c]=*k_para; vals[c]=para; c++;
  keys[c]=*k_font; vals[c]=font ? font : n->deffont; c++;
  keys[c]=*k_color; vals[c]=v->has_color ? ns_color(v->color) : M0(get_class("NSColor"),"controlTextColor"); c++;
  Id dict=((Id (*)(Id,Sel,Id *,Id *,unsigned long))send_msg)(get_class("NSDictionary"),selector("dictionaryWithObjects:forKeys:count:"),vals,keys,(unsigned long)c);
  Id as=((Id (*)(Id,Sel,Id,Id))send_msg)(M0(get_class("NSAttributedString"),"alloc"),selector("initWithString:attributes:"),title,dict);
  if(as) { MV1(n->view,"setAttributedTitle:",as); MV0(as,"release"); }
  MV0(para,"release");
}
/* Per-side borders. A CALayer has one border width for all four sides; when the four widths differ (borderBottomWidth: 1
 * alone, say) the layer's own border is switched off and each non-zero side is drawn as a thin coloured sublayer along its
 * edge, so a side with no border paints nothing over the content. The sublayers follow the view's bounds (this runs
 * after every style change and every frame change). With equal widths the layer border is used and no sublayer exists. */
static void update_side_borders(Node *n) {
  Id outer = OUTER_OF(n);
  const Vis *v=n->vis;
  int uniform = !outer || !v || !v->has_bc || (v->bt==v->br && v->br==v->bb && v->bb==v->bl);
  if(uniform) {
    for(int i=0;i<4;i++) if(n->sides[i]) { MV0(n->sides[i],"removeFromSuperlayer"); MV0(n->sides[i],"release"); n->sides[i]=NULL; }
    return;
  }
  if(!((signed char (*)(Id,Sel))send_msg)(outer,selector("wantsLayer"))) MVL(outer,"setWantsLayer:",1);
  Id layer=M0(outer,"layer"); if(!layer) return;
  Rect b=rect_of(outer,"bounds");
  double w=b.size.width, h=b.size.height;
  int flipped=((signed char (*)(Id,Sel))send_msg)(layer,selector("isGeometryFlipped"))!=0;
  double wd[4]={v->bt/100.0,v->br/100.0,v->bb/100.0,v->bl/100.0}; /* top, right, bottom, left */
  Rect fr[4];
  fr[0].origin.x=0; fr[0].origin.y=flipped ? 0 : h-wd[0]; fr[0].size.width=w; fr[0].size.height=wd[0];
  fr[2].origin.x=0; fr[2].origin.y=flipped ? h-wd[2] : 0; fr[2].size.width=w; fr[2].size.height=wd[2];
  fr[1].origin.x=w-wd[1]; fr[1].origin.y=0; fr[1].size.width=wd[1]; fr[1].size.height=h;
  fr[3].origin.x=0; fr[3].origin.y=0; fr[3].size.width=wd[3]; fr[3].size.height=h;
  Id tx=get_class("CATransaction");
  MV0(tx,"begin"); MVL(tx,"setDisableActions:",1); /* no implicit animation of the edges */
  for(int i=0;i<4;i++) {
    if(wd[i]<=0) {
      if(n->sides[i]) { MV0(n->sides[i],"removeFromSuperlayer"); MV0(n->sides[i],"release"); n->sides[i]=NULL; }
      continue;
    }
    if(!n->sides[i]) {
      n->sides[i]=M0(M0(get_class("CALayer"),"alloc"),"init");
      if(!n->sides[i]) continue;
      MV1(layer,"addSublayer:",n->sides[i]);
    }
    ((void (*)(Id,Sel,void *))send_msg)(n->sides[i],selector("setBackgroundColor:"),cg_color(v->bc));
    ((void (*)(Id,Sel,Rect))send_msg)(n->sides[i],selector("setFrame:"),fr[i]);
  }
  MV0(tx,"commit");
}

static void sync_order(Node *n,int force);
static void invalidate_cursors(Node *n) {
  if(n->cursor<=0) return;
  Win *win=find_win(n->win_id);
  if(win && win->window && n->host) MV1(win->window,"invalidateCursorRectsForView:",n->host);
}
/* A label or an input whose box is decorated (background, border, radius, padding) is two views: `deco`, an empty
 * layer-backed view that paints the background, the corner radius and the borders over the node's whole frame, and the
 * NSTextField itself, transparent and framed inside the border and the padding. The control keeps no layer decoration of
 * its own and its text is drawn at the origin of its (inset) frame, so this does not depend on how AppKit draws a
 * layer-backed text field (which bypasses NSCell drawInteriorWithFrame:inView:). */
#define INPUT_PAD 4.0 /* horizontal room between a custom input border and its text, points */
static int wants_deco(const Node *n,const Vis *v) {
  int border = v->has_bc && (v->bt|v->br|v->bb|v->bl)>0;
  if(n->kind==2) return v->has_bg || border || v->radius100>0 || (v->pt|v->pr|v->pb|v->pl)>0;
  if(n->kind==5) return border;
  return 0;
}
/* The control's frame inside the node's whole frame (fx,fy,fw,fh): inside the border and, for a label, the padding. An
 * input's text is also centred vertically (a borderless NSTextField does not do it by itself in a layer-backed tree). */
static Rect control_frame(Node *n) {
  Rect c={{n->fx,n->fy},{n->fw,n->fh}};
  if(!n->deco) return c;
  double t,r,b,l; vis_insets(n->vis,n->kind==2,&t,&r,&b,&l);
  if(n->kind==5) { l+=INPUT_PAD; r+=INPUT_PAD; }
  c.origin.x+=l; c.origin.y+=t;
  c.size.width-=l+r; c.size.height-=t+b;
  if(c.size.width<0) c.size.width=0;
  if(c.size.height<0) c.size.height=0;
  if(n->kind==5 && n->view) {
    Id cell=M0(n->view,"cell");
    double th=cell ? ((Size (*)(Id,Sel))send_msg)(cell,selector("cellSize")).height : 0;
    if(th>0 && th<c.size.height) { c.origin.y+=(c.size.height-th)/2; c.size.height=th; }
  }
  return c;
}
/* Puts the node's views where its last frame says: the decoration over the whole frame, the control inside it. */
static void place_node(Node *n) {
  if(!n->has_frame || !n->view) return;
  Rect o={{n->fx,n->fy},{n->fw,n->fh}};
  if(n->deco) ((void (*)(Id,Sel,Rect))send_msg)(n->deco,selector("setFrame:"),o);
  Rect c=control_frame(n);
  ((void (*)(Id,Sel,Rect))send_msg)(n->view,selector("setFrame:"),c);
}
/* Creates or drops the decoration view of a label / input as its style asks. Safe to call before or after the node has a frame. */
static void sync_deco(Node *n,const Vis *v) {
  int want=wants_deco(n,v);
  if(want && !n->deco && n->host) {
    Rect tiny={{0,0},{1,1}};
    n->deco=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("LunaDecoView"),"alloc"),selector("initWithFrame:"),tiny);
    if(!n->deco) return;
    MVL(n->deco,"setWantsLayer:",1);
    if(n->menu) MV1(n->deco,"setMenu:",n->menu);
    MV1(n->host,"addSubview:",n->deco); MV0(n->deco,"release");
    sync_order(n,1); /* right behind the control */
    invalidate_cursors(n);
  } else if(!want && n->deco) {
    for(int i=0;i<4;i++) if(n->sides[i]) { MV0(n->sides[i],"removeFromSuperlayer"); MV0(n->sides[i],"release"); n->sides[i]=NULL; }
    MV1(n->deco,"setMenu:",NULL);
    MV0(n->deco,"removeFromSuperview");
    n->deco=NULL;
    invalidate_cursors(n);
  }
}
static void apply_visual(Node *n,const Vis *v) {
  if(!n->view && !n->deco) return;
  if(!n->vis) n->vis=calloc(1,sizeof(Vis));
  if(n->vis) { *n->vis=*v; n->has_vis=1; }
  if(n->view && (n->kind==2 || n->kind==5)) sync_deco(n,v);
  Id outer = OUTER_OF(n);
  int border = v->has_bc && (v->bt|v->br|v->bb|v->bl)>0;
  int uniform_border = v->bt==v->br && v->br==v->bb && v->bb==v->bl;
  int input_native = n->kind==5 && !n->deco; /* an input without a custom border keeps its native bezel, which paints the background */
  int decor = (v->has_bg && !input_native) || border || v->radius100>0;
  /* layer decoration */
  if(decor || n->kind==1 || n->kind==4) MVL(outer,"setWantsLayer:",1);
  Id layer=((signed char (*)(Id,Sel))send_msg)(outer,selector("wantsLayer")) ? M0(outer,"layer") : NULL;
  int own_bg = (n->kind==9 || n->kind==5 || n->kind==2);
  if(layer) {
    /* a custom-bordered input has no native background: its decoration paints one under the transparent control */
    void *layer_bg = input_native || n->kind==9 ? NULL : v->has_bg ? cg_color(v->bg) : (n->kind==5 ? ((void *(*)(Id,Sel))send_msg)(M0(get_class("NSColor"),"textBackgroundColor"),selector("CGColor")) : NULL);
    ((void (*)(Id,Sel,void *))send_msg)(layer,selector("setBackgroundColor:"),layer_bg);
    /* equal sides use the layer's own border; different sides are edge sublayers (update_side_borders) */
    ((void (*)(Id,Sel,double))send_msg)(layer,selector("setBorderWidth:"),(border && uniform_border) ? (double)v->bt/100.0 : 0.0);
    ((void (*)(Id,Sel,void *))send_msg)(layer,selector("setBorderColor:"),v->has_bc ? cg_color(v->bc) : NULL);
    ((void (*)(Id,Sel,double))send_msg)(layer,selector("setCornerRadius:"),(double)v->radius100/100.0);
    /* a corner radius must clip the content too (an image, the text of a text area), not only the background */
    /* (overflow: hidden|clip clips the node's own layer too; descendants are separate sibling views, see platform-hosts.md) */
    MVL(layer,"setMasksToBounds:",(v->radius100>0 || v->clip) ? 1 : 0);
  }
  update_side_borders(n);
  (void)own_bg;
  ((void (*)(Id,Sel,double))send_msg)(outer,selector("setAlphaValue:"),(double)v->opacity1000/1000.0);
  /* a decorated label / input is two sibling views: each fades by the same alpha (the decoration is empty, the control
   * is transparent, so nothing is faded twice except the soft edge of the text over its own background) */
  if(n->view && n->view!=outer) ((void (*)(Id,Sel,double))send_msg)(n->view,selector("setAlphaValue:"),(double)v->opacity1000/1000.0);
  /* text */
  Id font=NULL;
  switch(n->kind) {
  case 2: case 5: {
    font=make_font(n->deffont,v->size100,v->weight,v->family);
    MV1(n->view,"setFont:",font ? font : n->deffont);
    MV1(n->view,"setTextColor:",v->has_color ? ns_color(v->color) : M0(get_class("NSColor"),n->kind==2 ? "labelColor" : "controlTextColor"));
    ((void (*)(Id,Sel,long))send_msg)(n->view,selector("setAlignment:"),ns_align(v->align<0 ? 0 : v->align));
    if(n->kind==5) {
      if(n->deco) {
        /* a custom border replaces the native bezel (else both are drawn): the decoration paints the background and the
         * border, the control is transparent and framed inside them */
        MVL(n->view,"setDrawsBackground:",0);
        MVL(n->view,"setBezeled:",0); MVL(n->view,"setBordered:",0);
      } else {
        /* the native bezel stays (its border, its inner margin and its vertical centring); a background colour is the
         * field's own, drawn inside the bezel */
        MVL(n->view,"setBezeled:",1);
        MVL(n->view,"setDrawsBackground:",1);
        MV1(n->view,"setBackgroundColor:",v->has_bg ? ns_color(v->bg) : M0(get_class("NSColor"),"textBackgroundColor"));
      }
    }
    break; }
  case 9: {
    font=make_font(n->deffont,v->size100,v->weight,v->family);
    MV1(n->inner,"setFont:",font ? font : n->deffont);
    MV1(n->inner,"setTextColor:",v->has_color ? ns_color(v->color) : M0(get_class("NSColor"),"textColor"));
    /* the text view only covers its own (content-sized) area: the scroll view paints the same colour around it */
    if(v->has_bg) {
      MV1(n->inner,"setBackgroundColor:",ns_color(v->bg)); MVL(n->inner,"setDrawsBackground:",1);
      MV1(n->view,"setBackgroundColor:",ns_color(v->bg)); MVL(n->view,"setDrawsBackground:",1);
    } else {
      MV1(n->inner,"setBackgroundColor:",M0(get_class("NSColor"),"textBackgroundColor"));
      MV1(n->view,"setBackgroundColor:",M0(get_class("NSColor"),"textBackgroundColor")); MVL(n->view,"setDrawsBackground:",1);
    }
    MVL(n->view,"setBorderType:",border ? 0 : 2); /* NSNoBorder when the layer draws the border, else NSBezelBorder */
    ((void (*)(Id,Sel,long))send_msg)(n->inner,selector("setAlignment:"),ns_align(v->align<0 ? 0 : v->align));
    break; }
  case 11:
    /* the pop-up button: font only (its title colour and alignment belong to the system's menu cell) */
    font=make_font(n->deffont,v->size100,v->weight,v->family);
    MV1(n->view,"setFont:",font ? font : n->deffont);
    break;
  case 3: case 7: case 8:
    if(n->kind==3) MVL(n->view,"setBordered:",(v->has_bg || border) ? 0 : 1); /* the layer is the face of a filled or outlined button */
    style_button_title(n);
    break;
  case 6:
    /* overflowX: scroll turns the horizontal scroller on (it autohides unless the content is wider) */
    MVL(n->view,"setHasHorizontalScroller:",v->scroll_x ? 1 : 0);
    break;
  }
  if(n->view && (n->kind==2 || n->kind==5)) place_node(n); /* after the font: an input's text is centred by its line height */
  if(n->kind==10) MVL(n->view,"setNeedsDisplay:",1); /* the picture is inset by the border */
  if(getenv("LUNA_VISUAL_READBACK")) {
    double sz = n->kind==9 ? point_size(M0(n->inner,"font")) : (n->kind==2 || n->kind==5) ? point_size(M0(n->view,"font")) : 0.0;
    double alpha=((double (*)(Id,Sel))send_msg)(outer,selector("alphaValue"));
    fprintf(stderr,"luna-visual: id=%d layer=%d opacity=%.3f font=%.1f\n",n->id,layer?1:0,alpha,sz);
    fflush(stderr);
  }
}

/* The protocol's RGBA8 pixels are straight; an NSBitmapImageRep holds premultiplied alpha. */
static void premultiply_rgba(unsigned char *dst,const unsigned char *src,long pixels) {
  for(long i=0;i<pixels;i++) {
    unsigned al=src[i*4+3];
    dst[i*4+0]=(unsigned char)((src[i*4+0]*al+127)/255);
    dst[i*4+1]=(unsigned char)((src[i*4+1]*al+127)/255);
    dst[i*4+2]=(unsigned char)((src[i*4+2]*al+127)/255);
    dst[i*4+3]=(unsigned char)al;
  }
}
/* A selection that setSelectedRange: accepts: both ends inside `text` (an NSString, UTF-16 length), start <= end. */
static Range clamp_range(int a,int b,Id text) {
  long len=text ? ML0(text,"length") : 0;
  long s=a<0 ? 0 : (a>len ? len : a), e=b<0 ? 0 : (b>len ? len : b);
  Range r; r.location=(unsigned long)(s<e ? s : e); r.length=(unsigned long)(s<e ? e-s : s-e);
  return r;
}
static void accept_file_drops(Id view);
static Win *open_win(int id,const char *title,int w,int h) {
  if(find_win(id)) return NULL;
  int ww=w>0?w:360, hh=h>0?h:240;
  Rect r={{100.0+(double)(id*30),100.0+(double)(id*30)},{(double)ww,(double)hh}};
  Id nw=((Id (*)(Id,Sel,Rect,unsigned long,unsigned long,int))send_msg)(M0(get_class("NSWindow"),"alloc"),selector("initWithContentRect:styleMask:backing:defer:"),r,15UL,2UL,0);
  if(!nw) return NULL;
  ((void (*)(Id,Sel,int))send_msg)(nw,selector("setReleasedWhenClosed:"),0);
  MV1(nw,"setDelegate:",target);
  Rect cr={{0,0},{(double)ww,(double)hh}};
  Id flipped=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("LunaFlippedView"),"alloc"),selector("initWithFrame:"),cr);
  if(!flipped) { MV0(nw,"release"); return NULL; }
  MV1(nw,"setContentView:",flipped); MV0(flipped,"release");
  Id content=M0(nw,"contentView");
  accept_file_drops(content);
  MV1(nw,"setTitle:",cstr(title));
  Win *entry=calloc(1,sizeof(*entry));
  if(!entry) { MV1(nw,"setDelegate:",NULL); MV0(nw,"release"); return NULL; }
  entry->id=id; entry->window=nw; entry->content=content;
  entry->width=ww; entry->height=hh; entry->next=wins; wins=entry;
  MV1(nw,"makeKeyAndOrderFront:",NULL);
  win_position(entry,&entry->px,&entry->py); entry->pos_known=1;
  return entry;
}

/* ---- Pointer interaction, input extras, file drops, OpenExternal (protocol v8, set ops 29..32) ----
 *
 * A container's decoration view, a label and an image are siblings of the nodes inside them, so a click on a label inside
 * a card reaches the label's view, not the card's. Every click is therefore routed by geometry: the innermost (deepest,
 * then topmost) interactive node whose visible rectangle holds the pointer receives it, and there is no bubbling to
 * interactive ancestors. A control that handles the mouse itself (button, input, slider ...) never reaches this code, so
 * a button inside a card does not click the card. Hover is geometry too: every hover-tracking node whose rectangle holds
 * the pointer is hovered, which keeps a card hovered while the pointer is over a button inside it. */
#define IA_CLICK 1
#define IA_DOUBLE 2
#define IA_HOVER 4
#define IA_PRESS 8
#define IA_DRAG 16
#define MV1R(obj,name,arg) ((Id (*)(Id,Sel,Id))send_msg)(obj,selector(name),arg)
static int node_cmp(const Node *a,const Node *b);
static int node_depth(const Node *n);
static int descendant(Node *n,int id);
static Rect rect_to_window(Id view,Rect r) {
  Rect o;
#if defined(__x86_64__)
  ((void (*)(Rect *,Id,Sel,Rect,Id))send_stret)(&o,view,selector("convertRect:toView:"),r,NULL);
#else
  o=((Rect (*)(Id,Sel,Rect,Id))send_msg)(view,selector("convertRect:toView:"),r,NULL);
#endif
  return o;
}
/* The node's rectangle in window coordinates (its bounds), clipped by the clip views of the scroll views around it;
 * 0 when it is hidden, detached or scrolled out. */
static int node_window_rect(Node *n,Rect *out) {
  Id outer=OUTER_OF(n); if(!outer) return 0;
  if(!M0(outer,"window")) return 0;
  if((unsigned char)ML0(outer,"isHiddenOrHasHiddenAncestor")) return 0;
  Rect r=rect_to_window(outer,rect_of(outer,"bounds"));
  Id clip_cls=get_class("NSClipView");
  for(Id sv=M0(outer,"superview");sv;sv=M0(sv,"superview")) {
    if(!(unsigned char)((signed char (*)(Id,Sel,Id))send_msg)(sv,selector("isKindOfClass:"),clip_cls)) continue;
    Rect c=rect_to_window(sv,rect_of(sv,"bounds"));
    double x0=r.origin.x>c.origin.x ? r.origin.x : c.origin.x, y0=r.origin.y>c.origin.y ? r.origin.y : c.origin.y;
    double x1=r.origin.x+r.size.width<c.origin.x+c.size.width ? r.origin.x+r.size.width : c.origin.x+c.size.width;
    double y1=r.origin.y+r.size.height<c.origin.y+c.size.height ? r.origin.y+r.size.height : c.origin.y+c.size.height;
    r.origin.x=x0; r.origin.y=y0; r.size.width=x1-x0; r.size.height=y1-y0;
    if(r.size.width<=0 || r.size.height<=0) return 0;
  }
  *out=r;
  return r.size.width>0 && r.size.height>0;
}
static int rect_has(Rect r,Point p) { return p.x>=r.origin.x && p.x<r.origin.x+r.size.width && p.y>=r.origin.y && p.y<r.origin.y+r.size.height; }
/* The topmost interactive node of window `win_id` (with one of `mask`'s bits) under the window point: the last in
 * paint order (pre-order), so a node inside another wins over it, and an overlay painted after the page (a modal's
 * backdrop) wins over whatever lies below it, however deep that is. */
static Node *pick_target(int win_id,Point p,int mask) {
  Node *best=NULL;
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || n->win_id!=win_id || !(n->interact&mask)) continue;
    Rect r; if(!node_window_rect(n,&r) || !rect_has(r,p)) continue;
    if(!best || node_cmp(n,best)>0) best=n;
  }
  return best;
}
/* Is `n` hidden from the pointer at `p` by a pointer-taking node painted over it (one that is not inside it)? */
static int covered_by(Node *n,Node *top) { return top && top!=n && node_cmp(top,n)>0 && !descendant(top,n->id); }
/* Hover is whatever the geometry says; `outside` means the pointer left the window. */
static void hover_update(int win_id,Point p,int outside) {
  Node *top=outside ? NULL : pick_target(win_id,p,IA_CLICK|IA_DOUBLE|IA_PRESS|IA_DRAG);
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || n->win_id!=win_id || !(n->interact&IA_HOVER)) continue;
    Rect r; int inside=!outside && node_window_rect(n,&r) && rect_has(r,p) && !covered_by(n,top);
    if(inside && !n->hover) { n->hover=1; enqueue(21,n->id,0,0,NULL); }
    else if(!inside && n->hover) { n->hover=0; enqueue(22,n->id,0,0,NULL); }
  }
}
/* Returns 1 when a node took the press (the view must not pass it on). */
static int pointer_down(Id event) {
  Win *w=win_for_nswindow(M0(event,"window")); if(!w) return 0;
  Point p=((Point (*)(Id,Sel))send_msg)(event,selector("locationInWindow"));
  Node *n=pick_target(w->id,p,IA_CLICK|IA_DOUBLE|IA_PRESS|IA_DRAG);
  if(!n) return 0;
  for(Node *x=nodes;x;x=x->next) x->pressed=0; /* a lost mouse-up must not leave a stale press behind */
  n->pressed=1;
  n->prx=p.x; n->pry=p.y; n->ldx=0; n->ldy=0;
  n->dbl=ML0(event,"clickCount")>=2;
  if(n->interact&IA_PRESS) enqueue(23,n->id,0,0,NULL);
  return 1;
}
static int pointer_up(Id event) {
  Win *w=win_for_nswindow(M0(event,"window")); if(!w) return 0;
  Node *n=NULL; for(Node *x=nodes;x;x=x->next) if(!x->dead && x->pressed && x->win_id==w->id) { n=x; break; }
  if(!n) return 0;
  Point p=((Point (*)(Id,Sel))send_msg)(event,selector("locationInWindow"));
  n->pressed=0;
  Rect r; int inside=node_window_rect(n,&r) && rect_has(r,p);
  if(n->interact&IA_PRESS) enqueue(24,n->id,0,0,NULL);
  if(inside) {
    if(n->dbl && (n->interact&IA_DOUBLE)) enqueue(20,n->id,0,0,NULL);
    else if(n->interact&IA_CLICK) enqueue(19,n->id,0,0,NULL);
  }
  n->dbl=0;
  hover_update(w->id,p,0); /* the pointer may have been dragged off the node while the button was down */
  return 1;
}
/* The primary button is held and the pointer moved: report the offset from the press (window points, y down). */
static int pointer_drag(Id event) {
  Win *w=win_for_nswindow(M0(event,"window")); if(!w) return 0;
  Node *n=NULL; for(Node *x=nodes;x;x=x->next) if(!x->dead && x->pressed && x->win_id==w->id) { n=x; break; }
  if(!n || !(n->interact&IA_DRAG)) return 0;
  Point p=((Point (*)(Id,Sel))send_msg)(event,selector("locationInWindow"));
  int dx=(int)(p.x-n->prx), dy=(int)(n->pry-p.y);
  if(dx!=n->ldx || dy!=n->ldy) { n->ldx=dx; n->ldy=dy; enqueue(27,n->id,dx,dy,NULL); }
  return 1;
}
/* A press on a focusable container, label or image (the innermost one under the pointer, unless an overlay painted
 * over it takes the pointer) gives it keyboard focus. */
static void focus_click(Id event) {
  Win *w=win_for_nswindow(M0(event,"window")); if(!w) return;
  Point p=((Point (*)(Id,Sel))send_msg)(event,selector("locationInWindow"));
  Node *best=NULL;
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || n->win_id!=w->id || !n->focusable) continue;
    Rect r; if(!node_window_rect(n,&r) || !rect_has(r,p)) continue;
    if(!best || node_cmp(n,best)>0) best=n;
  }
  if(!best) return;
  if(covered_by(best,pick_target(w->id,p,IA_CLICK|IA_DOUBLE|IA_PRESS|IA_DRAG))) return;
  Id t=focus_target(best); if(!t) return;
  MV1(w->window,"makeFirstResponder:",t);
  poll_focus();
}
/* A view that is not interactive itself passes an unclaimed press on to the next responder, as NSView does. */
static void on_mouse_down(Id self,Sel sel,Id event) {
  (void)sel;
  focus_click(event);
  if(pointer_down(event)) return;
  Id next=M0(self,"nextResponder"); if(next) MV1(next,"mouseDown:",event);
}
static void on_mouse_up(Id self,Sel sel,Id event) {
  (void)sel;
  if(pointer_up(event)) return;
  Id next=M0(self,"nextResponder"); if(next) MV1(next,"mouseUp:",event);
}
static void on_mouse_dragged(Id self,Sel sel,Id event) {
  (void)sel;
  if(pointer_drag(event)) return;
  Id next=M0(self,"nextResponder"); if(next) MV1(next,"mouseDragged:",event);
}
static signed char on_accepts_first_mouse(Id self,Sel sel,Id event) { (void)self;(void)sel;(void)event; return 1; }
static void on_mouse_moved(Id self,Sel sel,Id event) {
  (void)self;(void)sel;
  Win *w=win_for_nswindow(M0(event,"window")); if(!w) return;
  hover_update(w->id,((Point (*)(Id,Sel))send_msg)(event,selector("locationInWindow")),0);
}
static void on_mouse_exited(Id self,Sel sel,Id event) {
  (void)self;(void)sel;
  Win *w=win_for_nswindow(M0(event,"window")); if(!w) return;
  Point none={-1e9,-1e9};
  hover_update(w->id,none,1);
}
/* One tracking area over the window's content view delivers the pointer moves to the target. */
static void ensure_tracking(Win *w) {
  if(w->tracking || !w->content) return;
  Rect r=rect_of(w->content,"bounds");
  /* NSTrackingMouseEnteredAndExited | NSTrackingMouseMoved | NSTrackingActiveAlways | NSTrackingInVisibleRect */
  Id area=((Id (*)(Id,Sel,Rect,unsigned long,Id,Id))send_msg)(M0(get_class("NSTrackingArea"),"alloc"),selector("initWithRect:options:owner:userInfo:"),r,0x283UL,target,NULL);
  if(!area) return;
  MV1(w->content,"addTrackingArea:",area); MV0(area,"release");
  w->tracking=1;
}
static int set_interactive(Node *n,int mask) {
  if(mask<0 || mask>31 || !(n->kind==1 || n->kind==4 || n->kind==6 || n->kind==2 || n->kind==10)) return -1;
  Win *w=find_win(n->win_id); if(!w) return -1;
  if(mask==n->interact) return 0;
  if(n->hover && !(mask&IA_HOVER)) { n->hover=0; enqueue(22,n->id,0,0,NULL); }
  if(n->pressed && !(mask&(IA_CLICK|IA_DOUBLE|IA_PRESS|IA_DRAG))) n->pressed=0;
  n->interact=mask;
  if(mask&IA_HOVER) ensure_tracking(w);
  return 0;
}

/* ---- Return in an <Input> (Submitted) ---- */
static signed char on_do_command(Id self,Sel sel,Id control,Id text_view,Sel command) {
  (void)self;(void)sel;(void)text_view;
  if(command!=selector("insertNewline:")) return 0;
  Node *n=node_for_view(control);
  if(!n || n->kind!=5) return 0;
  if(suppress_change) return 1;
  enqueue(25,n->id,0,0,NULL);
  return 1; /* handled: the field keeps the focus and its text, as the GTK and Win32 inputs do */
}

/* ---- Files dropped on a window ---- */
/* The local paths on a dragging pasteboard, joined by newlines (a name holding a line break is skipped); the count. */
static int pasteboard_paths(Id pasteboard,char **joined) {
  *joined=NULL;
  Id items=M0(pasteboard,"pasteboardItems"); if(!items) return 0;
  long cnt=ML0(items,"count");
  size_t cap=1,used=0; char *buf=calloc(1,1); if(!buf) return 0;
  int found=0;
  for(long i=0;i<cnt;i++) {
    Id item=((Id (*)(Id,Sel,unsigned long))send_msg)(items,selector("objectAtIndex:"),(unsigned long)i);
    Id urlstr=item ? MV1R(item,"stringForType:",cstr("public.file-url")) : NULL;
    Id url=urlstr ? MV1R(get_class("NSURL"),"URLWithString:",urlstr) : NULL;
    if(!url || !(unsigned char)ML0(url,"isFileURL")) continue;
    const char *path=utf8(M0(url,"path"));
    if(!path || !*path || strpbrk(path,"\r\n")) continue;
    size_t pl=strlen(path);
    char *nb=realloc(buf,cap+pl+1); if(!nb) break;
    buf=nb; cap+=pl+1;
    if(found) buf[used++]='\n';
    memcpy(buf+used,path,pl); used+=pl; buf[used]=0;
    found++;
  }
  if(!found) { free(buf); return 0; }
  *joined=buf; return found;
}
static unsigned long on_dragging_entered(Id self,Sel sel,Id sender) {
  (void)sel;(void)self;
  char *paths; int n=pasteboard_paths(M0(sender,"draggingPasteboard"),&paths);
  free(paths);
  return n>0 ? 1UL : 0UL; /* NSDragOperationCopy */
}
static int deliver_drop(int win_id,Id pasteboard) {
  char *paths; int n=pasteboard_paths(pasteboard,&paths);
  if(n<=0) return 0;
  enqueue(26,win_id,0,0,paths); free(paths);
  return n;
}
static signed char on_perform_drag(Id self,Sel sel,Id sender) {
  (void)sel;
  Win *w=win_for_nswindow(M0(self,"window")); if(!w) return 0;
  return deliver_drop(w->id,M0(sender,"draggingPasteboard")) > 0;
}
static void accept_file_drops(Id view) {
  Id types=MV1R(get_class("NSArray"),"arrayWithObject:",cstr("public.file-url"));
  MV1(view,"registerForDraggedTypes:",types);
}

/* ---- OpenExternal (set op 32): the same safety rules as core.is_safe_external_target ---- */
static int ext_has_ctl(const char *s) { for(;*s;s++) if((unsigned char)*s<32 || (unsigned char)*s==127) return 1; return 0; }
static int ext_blocked_ext(const char *t) {
  static const char *bad[]={"exe","bat","cmd","com","scr","msi","ps1","vbs","vbe","wsf","jar","lnk","pif","app","command","sh","desktop","reg","hta","cpl","dll",NULL};
  size_t end=strcspn(t,"?#");
  while(end>0 && (t[end-1]=='.' || t[end-1]==' ')) end--;
  long dot=-1,sep=-1;
  for(size_t i=0;i<end;i++) { if(t[i]=='.') dot=(long)i; else if(t[i]=='/' || t[i]=='\\') sep=(long)i; }
  if(dot<0 || dot<sep) return 0;
  char ext[16]; size_t k=0;
  if(end-(size_t)dot-1>=sizeof ext) return 0;
  for(size_t i=(size_t)dot+1;i<end && k<sizeof ext-1;i++) ext[k++]=(char)tolower((unsigned char)t[i]);
  ext[k]=0;
  for(int i=0;bad[i];i++) if(strcmp(ext,bad[i])==0) return 1;
  return 0;
}
static int external_target_ok(const char *t) {
  size_t n=strlen(t);
  if(n==0 || n>8192 || ext_has_ctl(t) || t[0]==' ' || t[n-1]==' ') return 0;
  size_t i=0; int scheme=0;
  if(isalpha((unsigned char)t[0])) {
    for(i=1;t[i] && (isalnum((unsigned char)t[i]) || t[i]=='+' || t[i]=='-' || t[i]=='.');i++) {}
    if(t[i]==':' && !(i==1 && (t[2]==0 || t[2]=='/' || t[2]=='\\'))) scheme=1;
  }
  if(!scheme) return t[0]!='-' && !ext_blocked_ext(t);
  if(i==4 && strncasecmp(t,"http",4)==0) return strncmp(t+4,"://",3)==0 && t[7] && t[7]!='/' && t[7]!='?' && t[7]!='#';
  if(i==5 && strncasecmp(t,"https",5)==0) return strncmp(t+5,"://",3)==0 && t[8] && t[8]!='/' && t[8]!='?' && t[8]!='#';
  if(i==6 && strncasecmp(t,"mailto",6)==0) return t[7]!=0;
  if(i==4 && strncasecmp(t,"file",4)==0) return strncasecmp(t,"file://",7)==0 && t[7] && !ext_blocked_ext(t);
  return 0;
}
static char last_external[8200];
static int open_external(const char *target) {
  if(!external_target_ok(target)) return -1;
  snprintf(last_external,sizeof last_external,"%s",target);
  const char *off=getenv("LUNA_DISABLE_EXTERNAL_OPEN");
  if(off && *off && strcmp(off,"0")!=0) return 0; /* tests: validated and recorded, never launched */
  Id s=cstr(target); if(!s) return 0;
  int is_url=strncasecmp(target,"http://",7)==0 || strncasecmp(target,"https://",8)==0 || strncasecmp(target,"mailto:",7)==0 || strncasecmp(target,"file://",7)==0;
  Id url=is_url ? MV1R(get_class("NSURL"),"URLWithString:",s) : MV1R(get_class("NSURL"),"fileURLWithPath:",s);
  if(url) ((signed char (*)(Id,Sel,Id))send_msg)(M0(get_class("NSWorkspace"),"sharedWorkspace"),selector("openURL:"),url);
  return 0; /* best effort: a missing handler must not close the application */
}
static Id build_context_menu(const unsigned char *data,int len);
static void tray_clear_menu(void) {
  if(tray_menu) { MV0(tray_menu,"release"); tray_menu=NULL; }
  tray_menu_items=0;
}
static void tray_destroy(void) {
  if(tray_item) {
    Id bar=M0(get_class("NSStatusBar"),"systemStatusBar");
    MV1(M0(tray_item,"button"),"setTarget:",NULL);
    if(bar) MV1(bar,"removeStatusItem:",tray_item);
    MV0(tray_item,"release");
    tray_item=NULL;
  }
  tray_clear_menu();
}
/* payload = title, tooltip and the menu text; id = menu length, a = title length, b = tooltip length */
static int tray_set(int menu_len,int title_len,int tip_len,const unsigned char *text,int len) {
  if(!app || title_len<0 || tip_len<0 || menu_len<0 || (long)title_len+tip_len+menu_len!=len) return -1;
  Id title=str(text,title_len), tip=str(text+title_len,tip_len);
  if(!title || !tip) return -1;
  if(!tray_item) {
    Id bar=M0(get_class("NSStatusBar"),"systemStatusBar"); if(!bar) return 0; /* no menu bar: quiet */
    Id item=((Id (*)(Id,Sel,double))send_msg)(bar,selector("statusItemWithLength:"),-1.0); /* NSVariableStatusItemLength */
    if(!item) return 0;
    M0(item,"retain");
    tray_item=item;
    Id button=M0(item,"button");
    if(button) {
      MV1(button,"setTarget:",target);
      ((void (*)(Id,Sel,Sel))send_msg)(button,selector("setAction:"),selector("lunaTray:"));
      ((long (*)(Id,Sel,unsigned long))send_msg)(button,selector("sendActionOn:"),(1UL<<2)|(1UL<<4)); /* left and right mouse up */
    }
  }
  Id button=M0(tray_item,"button");
  if(button) { MV1(button,"setTitle:",title); MV1(button,"setToolTip:",tip); }
  tray_clear_menu();
  if(menu_len>0) {
    Id m=build_context_menu(text+title_len+tip_len,menu_len);
    if(m) {
      tray_menu=m;
      for(unsigned long i=0,n=(unsigned long)ML0(m,"numberOfItems"); i<n; i++) {
        Id mi=((Id (*)(Id,Sel,long))send_msg)(m,selector("itemAtIndex:"),(long)i);
        if(mi && ML0(mi,"tag")>0) tray_menu_items++;
      }
    }
  }
  snprintf(tray_text,sizeof tray_text,"%.*s",title_len<(int)sizeof tray_text-1 ? title_len : (int)sizeof tray_text-1,(const char *)text);
  return 0;
}
static int tray_set_icon(int w,int h,const unsigned char *rgba,int len) {
  if(!tray_item) return 0;
  Id button=M0(tray_item,"button"); if(!button) return 0;
  if(w==0) { MV1(button,"setImage:",NULL); return 0; }
  if(w<0 || h<0 || (long)w*h*4!=len) return -1;
  typedef Id (*BmpInitFn)(Id,Sel,unsigned char **,long,long,long,long,signed char,signed char,Id,long,long);
  Id *cs_ptr=(Id *)dlsym(appkit,"NSDeviceRGBColorSpace");
  Id cs=(cs_ptr && *cs_ptr) ? *cs_ptr : cstr("NSDeviceRGBColorSpace");
  Id rep=((BmpInitFn)send_msg)(M0(get_class("NSBitmapImageRep"),"alloc"),
    selector("initWithBitmapDataPlanes:pixelsWide:pixelsHigh:bitsPerSample:samplesPerPixel:hasAlpha:isPlanar:colorSpaceName:bytesPerRow:bitsPerPixel:"),
    NULL,(long)w,(long)h,8L,4L,(signed char)1,(signed char)0,cs,(long)(w*4),32L);
  if(!rep) return -1;
  unsigned char *dst=((unsigned char *(*)(Id,Sel))send_msg)(rep,selector("bitmapData"));
  if(dst) premultiply_rgba(dst,rgba,(long)w*h);
  Size sz={(double)w,(double)h};
  Id img=((Id (*)(Id,Sel,Size))send_msg)(M0(get_class("NSImage"),"alloc"),selector("initWithSize:"),sz);
  if(!img) { MV0(rep,"release"); return -1; }
  MV1(img,"addRepresentation:",rep); MV0(rep,"release");
  /* the menu bar is 22 points high: show the image at most 18 points tall, keeping its aspect */
  double scale=18.0/(double)(w>h ? w : h);
  Size shown={(double)w*scale,(double)h*scale};
  ((void (*)(Id,Sel,Size))send_msg)(img,selector("setSize:"),shown);
  MV1(button,"setImage:",img); MV0(img,"release");
  return 0;
}
/* A notification (payload = title then body, id = title length). It is best effort and never a failure: an unbundled
 * binary (a CLI run from a terminal or CI: no bundle identifier) is not allowed to use the notification centre, so
 * nothing is shown and, above all, nothing is called that would raise; a bundled app delivers through the
 * (deprecated, but present on every supported macOS) NSUserNotificationCenter. LUNA_DISABLE_NOTIFY=1 records only. */
static int notify_show(int title_len,const unsigned char *text,int len) {
  if(title_len<=0 || title_len>len) return -1;
  char *title=copy_cstr(text,title_len); if(!title) return -1;
  char *body=copy_cstr(text+title_len,len-title_len); if(!body) { free(title); return -1; }
  snprintf(last_notify,sizeof last_notify,"%s\n%s",title,body);
  notify_count++;
  const char *off=getenv("LUNA_DISABLE_NOTIFY");
  if(!(off && *off && strcmp(off,"0")!=0) && app) {
    Id bundle=M0(get_class("NSBundle"),"mainBundle");
    Id bid=bundle ? M0(bundle,"bundleIdentifier") : NULL;
    Id ncls=get_class("NSUserNotificationCenter"), ucls=get_class("NSUserNotification");
    if(bid && ncls && ucls) {
      Id center=M0(ncls,"defaultUserNotificationCenter");
      Id note=M0(M0(ucls,"alloc"),"init");
      if(center && note) {
        MV1(note,"setTitle:",cstr(title));
        MV1(note,"setInformativeText:",cstr(body));
        MV1(center,"deliverNotification:",note);
        notify_delivered++;
      }
      if(note) MV0(note,"release");
    }
  }
  free(title); free(body);
  return 0;
}
/* An input's placeholder text, and bullets instead of its text. */
static int set_placeholder(Node *n,const unsigned char *text,int len) {
  if(n->kind!=5 || !n->view) return -1;
  Id s=str(text,len); if(!s) return -1;
  MV1(n->view,"setPlaceholderString:",s);
  return 0;
}
static int set_password(Node *n,int on) {
  if(n->kind!=5 || !n->view) return -1;
  on=on?1:0;
  if(on==n->password) return 0;
  Win *w=find_win(n->win_id);
  int had_focus=w && w->window && M0(n->view,"currentEditor")!=NULL;
  Id old=M0(n->view,"cell");
  Id value=M0(n->view,"stringValue"); if(value) M0(value,"retain");
  Id placeholder=M0(old,"placeholderString"); if(placeholder) M0(placeholder,"retain");
  suppress_change++;
  if(had_focus) MV1(w->window,"makeFirstResponder:",NULL);
  Id cell=((Id (*)(Id,Sel,Id))send_msg)(M0(get_class(on?"NSSecureTextFieldCell":"NSTextFieldCell"),"alloc"),selector("initTextCell:"),value ? value : cstr(""));
  if(cell) {
    MV1(cell,"setFont:",M0(old,"font"));
    ((void (*)(Id,Sel,long))send_msg)(cell,selector("setAlignment:"),ML0(old,"alignment"));
    MVL(cell,"setEditable:",(unsigned char)ML0(old,"isEditable"));
    MVL(cell,"setSelectable:",(unsigned char)ML0(old,"isSelectable"));
    MVL(cell,"setScrollable:",(unsigned char)ML0(old,"isScrollable"));
    MVL(cell,"setEnabled:",(unsigned char)ML0(old,"isEnabled"));
    MVL(cell,"setBezeled:",(unsigned char)ML0(old,"isBezeled"));
    MVL(cell,"setBordered:",(unsigned char)ML0(old,"isBordered"));
    MVL(cell,"setDrawsBackground:",(unsigned char)ML0(old,"drawsBackground"));
    MV1(cell,"setBackgroundColor:",M0(old,"backgroundColor"));
    MV1(cell,"setTextColor:",M0(old,"textColor"));
    if(placeholder) MV1(cell,"setPlaceholderString:",placeholder);
    MV1(n->view,"setCell:",cell); MV0(cell,"release");
    set_class(n->view,get_class(on?"NSSecureTextField":"NSTextField"));
    n->password=on;
  }
  suppress_change--;
  if(value) MV0(value,"release");
  if(placeholder) MV0(placeholder,"release");
  if(had_focus) MV1(w->window,"makeFirstResponder:",n->view);
  if(n->has_vis && n->vis) { Vis v=*n->vis; apply_visual(n,&v); }
  return cell ? 0 : -1;
}

#define LOAD(dst,lib,name) do { *(void **)(&(dst))=dlsym(lib,name); if(!(dst)) goto fail; } while(0)
int luna_macos_open(void) {
  if(!pthread_main_np() || wins) return -1;
  if(!appkit) {
    objc=dlopen("/usr/lib/libobjc.A.dylib",RTLD_NOW|RTLD_LOCAL);
    appkit=dlopen("/System/Library/Frameworks/AppKit.framework/AppKit",RTLD_NOW|RTLD_LOCAL);
    if(!objc || !appkit) goto fail;
    LOAD(send_msg,objc,"objc_msgSend"); LOAD(get_class,objc,"objc_getClass"); LOAD(selector,objc,"sel_registerName");
#if defined(__x86_64__)
    LOAD(send_stret,objc,"objc_msgSend_stret");
#endif
    LOAD(allocate_class,objc,"objc_allocateClassPair"); LOAD(register_class,objc,"objc_registerClassPair"); LOAD(add_method,objc,"class_addMethod"); LOAD(set_class,objc,"object_setClass"); LOAD(get_impl,objc,"class_getMethodImplementation");
  }
  pool=M0(M0(get_class("NSAutoreleasePool"),"alloc"),"init");
  if(!class_registered) {
    Id cls=allocate_class(get_class("NSObject"),"LunaNativeTarget",0); if(!cls) goto fail;
    if(!add_method(cls,selector("lunaClick:"),(void *)on_click,"v@:@") ||
       !add_method(cls,selector("lunaToggle:"),(void *)on_toggle,"v@:@") ||
       !add_method(cls,selector("lunaMenu:"),(void *)on_menu,"v@:@") ||
       !add_method(cls,selector("lunaTray:"),(void *)on_tray,"v@:@") ||
       !add_method(cls,selector("lunaSelect:"),(void *)on_select,"v@:@") ||
       !add_method(cls,selector("lunaSlide:"),(void *)on_slide,"v@:@") ||
       !add_method(cls,selector("controlTextDidChange:"),(void *)on_change,"v@:@") ||
       !add_method(cls,selector("textDidChange:"),(void *)on_text_did_change,"v@:@") ||
       !add_method(cls,selector("lunaSelection:"),(void *)on_selection,"v@:@") ||
       !add_method(cls,selector("lunaScrolled:"),(void *)on_scrolled,"v@:@") ||
       !add_method(cls,selector("windowShouldClose:"),(void *)on_should_close,"c@:@") ||
       !add_method(cls,selector("windowWillClose:"),(void *)on_close,"v@:@") ||
       !add_method(cls,selector("windowDidBecomeKey:"),(void *)on_become_key,"v@:@") ||
       !add_method(cls,selector("windowDidResignKey:"),(void *)on_resign_key,"v@:@") ||
       !add_method(cls,selector("windowDidResize:"),(void *)on_resize,"v@:@") ||
       !add_method(cls,selector("windowDidMove:"),(void *)on_moved,"v@:@") ||
       !add_method(cls,selector("lunaTimer:"),(void *)on_timer,"v@:@") ||
       !add_method(cls,selector("windowDidChangeBackingProperties:"),(void *)on_backing,"v@:@") ||
       !add_method(cls,selector("observeValueForKeyPath:ofObject:change:context:"),(void *)on_observe,"v@:@@@*") ||
       !add_method(cls,selector("mouseMoved:"),(void *)on_mouse_moved,"v@:@") ||
       !add_method(cls,selector("mouseEntered:"),(void *)on_mouse_moved,"v@:@") ||
       !add_method(cls,selector("mouseExited:"),(void *)on_mouse_exited,"v@:@") ||
       !add_method(cls,selector("control:textView:doCommandBySelector:"),(void *)on_do_command,"c@:@@:")) goto fail;
    register_class(cls);
    Id flipped_cls=allocate_class(get_class("NSView"),"LunaFlippedView",0); if(!flipped_cls) goto fail;
    if(!add_method(flipped_cls,selector("isFlipped"),(void *)on_flipped,"c@:") ||
       !add_method(flipped_cls,selector("resetCursorRects"),(void *)on_reset_cursors,"v@:") ||
       !add_method(flipped_cls,selector("rightMouseDown:"),(void *)on_right_mouse_down,"v@:@") ||
       !add_method(flipped_cls,selector("mouseDown:"),(void *)on_mouse_down,"v@:@") ||
       !add_method(flipped_cls,selector("mouseUp:"),(void *)on_mouse_up,"v@:@") ||
       !add_method(flipped_cls,selector("mouseDragged:"),(void *)on_mouse_dragged,"v@:@") ||
       !add_method(flipped_cls,selector("acceptsFirstMouse:"),(void *)on_accepts_first_mouse,"c@:@") ||
       !add_method(flipped_cls,selector("acceptsFirstResponder"),(void *)on_accepts_responder,"c@:") ||
       !add_method(flipped_cls,selector("draggingEntered:"),(void *)on_dragging_entered,"Q@:@") ||
       !add_method(flipped_cls,selector("draggingUpdated:"),(void *)on_dragging_entered,"Q@:@") ||
       !add_method(flipped_cls,selector("performDragOperation:"),(void *)on_perform_drag,"c@:@")) goto fail;
    register_class(flipped_cls);
    Id deco_cls=allocate_class(get_class("NSView"),"LunaDecoView",0); if(!deco_cls) goto fail;
    if(!add_method(deco_cls,selector("isFlipped"),(void *)on_flipped,"c@:") ||
       !add_method(deco_cls,selector("hitTest:"),(void *)on_hit_test,"@@:{CGPoint=dd}") ||
       !add_method(deco_cls,selector("mouseDown:"),(void *)on_mouse_down,"v@:@") ||
       !add_method(deco_cls,selector("mouseUp:"),(void *)on_mouse_up,"v@:@") ||
       !add_method(deco_cls,selector("mouseDragged:"),(void *)on_mouse_dragged,"v@:@") ||
       !add_method(deco_cls,selector("acceptsFirstResponder"),(void *)on_accepts_responder,"c@:") ||
       !add_method(deco_cls,selector("acceptsFirstMouse:"),(void *)on_accepts_first_mouse,"c@:@")) goto fail;
    register_class(deco_cls);
    Id image_cls=allocate_class(get_class("NSView"),"LunaImageView",0); if(!image_cls) goto fail;
    if(!add_method(image_cls,selector("isFlipped"),(void *)on_flipped,"c@:") ||
       !add_method(image_cls,selector("drawRect:"),(void *)on_draw_image,"v@:{CGRect={CGPoint=dd}{CGSize=dd}}") ||
       !add_method(image_cls,selector("mouseDown:"),(void *)on_mouse_down,"v@:@") ||
       !add_method(image_cls,selector("mouseUp:"),(void *)on_mouse_up,"v@:@") ||
       !add_method(image_cls,selector("mouseDragged:"),(void *)on_mouse_dragged,"v@:@") ||
       !add_method(image_cls,selector("acceptsFirstResponder"),(void *)on_accepts_responder,"c@:") ||
       !add_method(image_cls,selector("acceptsFirstMouse:"),(void *)on_accepts_first_mouse,"c@:@")) goto fail;
    register_class(image_cls);
    Id label_cls=allocate_class(get_class("NSTextField"),"LunaLabel",0); if(!label_cls) goto fail;
    if(!add_method(label_cls,selector("menuForEvent:"),(void *)on_label_menu,"@@:@") ||
       !add_method(label_cls,selector("mouseDown:"),(void *)on_mouse_down,"v@:@") ||
       !add_method(label_cls,selector("mouseUp:"),(void *)on_mouse_up,"v@:@") ||
       !add_method(label_cls,selector("mouseDragged:"),(void *)on_mouse_dragged,"v@:@") ||
       !add_method(label_cls,selector("acceptsFirstResponder"),(void *)on_accepts_responder,"c@:") ||
       !add_method(label_cls,selector("acceptsFirstMouse:"),(void *)on_accepts_first_mouse,"c@:@")) goto fail;
    register_class(label_cls);
    class_registered=1;
  }
  target=M0(M0(get_class("LunaNativeTarget"),"alloc"),"init");
  app=M0(get_class("NSApplication"),"sharedApplication");
  ((int (*)(Id,Sel,long))send_msg)(app,selector("setActivationPolicy:"),0);
  MV0(app,"finishLaunching");
  /* A 10 Hz heartbeat: luna_macos_wakeup covers the async scheduler (it posts an NSEvent), but two things reach this
   * backend without any NSEvent and would otherwise sit unnoticed in a blocked poll(-1): a focus change made through
   * Accessibility (System Events `set focused`) and the KVO callback of a system appearance change.
   * Each poll ends with poll_focus() and a ready_now() check. */
  ((void (*)(Id,Sel,double,double))send_msg)(get_class("NSEvent"),selector("startPeriodicEventsAfterDelay:withPeriod:"),0.1,0.1);
  if(!open_win(0,"Luna Native",360,240)) goto fail;
  { Id nc=M0(get_class("NSNotificationCenter"),"defaultCenter");
    Id *sel_name=(Id *)dlsym(appkit,"NSTextViewDidChangeSelectionNotification");
    if(sel_name && *sel_name) ((void (*)(Id,Sel,Id,Sel,Id,Id))send_msg)(nc,selector("addObserver:selector:name:object:"),target,selector("lunaSelection:"),*sel_name,NULL); }
  last_dark=detect_dark_theme();
  ((void (*)(Id,Sel,Id,Id,unsigned long,void *))send_msg)(app,selector("addObserver:forKeyPath:options:context:"),target,cstr("effectiveAppearance"),0UL,NULL);
  observing_theme=1;
  ((void (*)(Id,Sel,int))send_msg)(app,selector("activateIgnoringOtherApps:"),1);
  closed=0;
  pthread_mutex_lock(&wake_lock); wake_app=app; pthread_mutex_unlock(&wake_lock);
  return 0;
fail:
  if(target) { MV0(target,"release"); target=NULL; }
  if(pool) { MV0(pool,"drain"); pool=NULL; }
  if(!class_registered) {
    if(appkit) dlclose(appkit);
    if(objc) dlclose(objc);
    appkit=NULL; objc=NULL;
  }
  return -1;
}

static Id host_view(Node *p,int win_id) {
  while(p) { if(p->kind==6) return p->inner; p=p->par; }
  Win *w=find_win(win_id);
  return w ? w->content : NULL;
}
static int descendant(Node *n,int id);
/* ---- sibling order -------------------------------------------------------
 * Frames are absolute, but the order of the subviews is the z-order and the
 * order System Events / VoiceOver walk, so it must follow the core's child
 * order (Create at an index, Move). `ord` is the position among the siblings;
 * `sync_order` sorts the host's subviews into pre-order without removing any
 * of them (a removed first responder would lose focus and its text). */
typedef struct { Id view; Node *node; int rank; } VN;
static VN *sort_vn; static int sort_vn_n;
static int has_outer(Node *n) { return n->view || n->deco; }
static int node_depth(const Node *n) { int d=0; for(;n;n=n->par) d++; return d; }
/* Pre-order of two nodes of one tree: compares the `ord` path from the root, an ancestor before its descendants.
 * Walks the parent links, so a tree of any depth sorts correctly (no fixed-size path). */
static int node_cmp(const Node *a,const Node *b) {
  if(a==b) return 0;
  int da=node_depth(a),db=node_depth(b),a_deeper=da>db;
  while(da>db) { a=a->par; da--; }
  while(db>da) { b=b->par; db--; }
  if(a==b) return a_deeper ? 1 : -1; /* one is an ancestor of the other: it comes first */
  while(a->par!=b->par) { a=a->par; b=b->par; }
  return a->ord==b->ord ? 0 : (a->ord<b->ord ? -1 : 1);
}
static int vn_by_path(const void *a,const void *b) {
  const VN *x=a,*y=b;
  int c=node_cmp(x->node,y->node);
  if(c || x->node!=y->node) return c;
  /* the two views of one node: the decoration (painted first) before the control */
  int xd=x->view==x->node->deco, yd=y->view==y->node->deco;
  return xd==yd ? 0 : (xd ? -1 : 1);
}
static int vn_by_view(const void *a,const void *b) { Id x=((const VN *)a)->view,y=((const VN *)b)->view; return x<y ? -1 : (x>y); }
static long view_order(Id a,Id b,void *ctx) {
  (void)ctx;
  VN ka,kb; memset(&ka,0,sizeof ka); memset(&kb,0,sizeof kb); ka.view=a; kb.view=b;
  VN *x=bsearch(&ka,sort_vn,(size_t)sort_vn_n,sizeof(VN),vn_by_view);
  VN *y=bsearch(&kb,sort_vn,(size_t)sort_vn_n,sizeof(VN),vn_by_view);
  int rx=x ? x->rank : -1, ry=y ? y->rank : -1;
  return rx<ry ? -1 : (rx>ry ? 1 : 0);
}
/* Reorder the subviews of `n`'s host unless `n` is already the last one in pre-order. */
static void sync_order(Node *n,int force) {
  if(!has_outer(n) || !n->host) return;
  int total=0,later=0;
  for(Node *x=nodes;x;x=x->next) {
    if(x->dead || x->host!=n->host || !has_outer(x)) continue;
    total++;
    if(x==n) continue;
    if(node_cmp(x,n)>0) later++;
  }
  if(!later && !force) return;
  VN *all=calloc((size_t)total*2+1,sizeof(VN)); if(!all) return;
  int k=0;
  /* a node with a decoration view and a control (a padded label) takes two slots: the decoration right behind the control */
  for(Node *x=nodes;x;x=x->next) {
    if(x->dead || x->host!=n->host || !has_outer(x)) continue;
    if(x->deco) { all[k].view=x->deco; all[k].node=x; k++; }
    if(x->view) { all[k].view=x->view; all[k].node=x; k++; }
  }
  qsort(all,(size_t)k,sizeof(VN),vn_by_path);
  for(int i=0;i<k;i++) all[i].rank=i;
  qsort(all,(size_t)k,sizeof(VN),vn_by_view);
  sort_vn=all; sort_vn_n=k;
  ((void (*)(Id,Sel,void *,void *))send_msg)(n->host,selector("sortSubviewsUsingFunction:context:"),(void *)view_order,NULL);
  sort_vn=NULL; sort_vn_n=0; free(all);
}
/* Siblings under `parent` with from <= ord <= to move by `delta` (never `skip`). */
static void shift_siblings(int parent,int from,int to,int delta,Node *skip) {
  for(Node *x=nodes;x;x=x->next) if(!x->dead && x!=skip && x->parent==parent && x->ord>=from && x->ord<=to) x->ord+=delta;
}
int luna_macos_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
  if(!wins || id<=0 || index<0 || find(id) || kind<1 || kind>13) return -1;
  Node *p=NULL; int win_id=0;
  if(parent<=0) {
    win_id=-parent;
    if(!find_win(win_id)) return -1;
    for(Node *n=nodes;n;n=n->next) if(!n->dead && n->parent==parent) return -1;
  } else {
    p=find(parent);
    if(!p || (p->kind!=1 && p->kind!=4 && p->kind!=6)) return -1;
    win_id=p->win_id;
    int count=0; for(Node *n=nodes;n;n=n->next) if(!n->dead && n->parent==parent) count++;
    if(index>count) return -1; /* any position up to the end; frames are absolute; the subview order follows the core (sync_order) */
  }
  Id s=str(text,len); if(!s) return -1;
  Node *n=calloc(1,sizeof(*n)); if(!n) return -1;
  Id view=NULL, inner=NULL; int owned=0;
  Rect tiny={{0,0},{1,1}};
  if(kind==2) {
    view=((Id (*)(Id,Sel,Id))send_msg)(get_class("NSTextField"),selector("wrappingLabelWithString:"),s);
    if(view) ((void (*)(Id,Sel,int))send_msg)(view,selector("setSelectable:"),0);
    if(view) set_class(view,get_class("LunaLabel"));
  }
  if(kind==3 || kind==8) {
    view=((Id (*)(Id,Sel,Id,Id,Sel))send_msg)(get_class("NSButton"),selector("buttonWithTitle:target:action:"),s,target,selector(kind==8 ? "lunaToggle:" : "lunaClick:"));
    if(view) { MVL(view,"setTag:",id); if(kind==8) MVL(view,"setButtonType:",1); }
  }
  if(kind==7) {
    view=((Id (*)(Id,Sel,Id,Id,Sel))send_msg)(get_class("NSButton"),selector("checkboxWithTitle:target:action:"),s,target,selector("lunaToggle:"));
    if(view) MVL(view,"setTag:",id);
  }
  if(kind==5) {
    view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSTextField"),"alloc"),selector("initWithFrame:"),tiny);
    if(view) { owned=1; MV1(view,"setStringValue:",s); MV1(view,"setDelegate:",target); }
  }
  if(kind==6) {
    view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSScrollView"),"alloc"),selector("initWithFrame:"),tiny);
    inner=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("LunaFlippedView"),"alloc"),selector("initWithFrame:"),tiny);
    if(view && inner) {
      owned=1;
      MVL(view,"setHasVerticalScroller:",1); MVL(view,"setHasHorizontalScroller:",0); MVL(view,"setAutohidesScrollers:",1);
      MVL(view,"setScrollerStyle:",1); MVL(view,"setDrawsBackground:",0);
      MV1(view,"setDocumentView:",inner); MV0(inner,"release");
      Id clip=M0(view,"contentView"); MVL(clip,"setPostsBoundsChangedNotifications:",1);
      Id nc=M0(get_class("NSNotificationCenter"),"defaultCenter");
      Id *name=(Id *)dlsym(appkit,"NSViewBoundsDidChangeNotification");
      if(name && *name) ((void (*)(Id,Sel,Id,Sel,Id,Id))send_msg)(nc,selector("addObserver:selector:name:object:"),target,selector("lunaScrolled:"),*name,clip);
    }
  }
  if(kind==9) {
    view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSScrollView"),"alloc"),selector("initWithFrame:"),tiny);
    inner=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSTextView"),"alloc"),selector("initWithFrame:"),tiny);
    if(view && inner) {
      owned=1;
      MVL(view,"setHasVerticalScroller:",1); MVL(view,"setAutohidesScrollers:",1); MVL(view,"setBorderType:",2);
      Size big={1e7,1e7}, zero={0,0};
      ((void (*)(Id,Sel,Size))send_msg)(inner,selector("setMaxSize:"),big);
      ((void (*)(Id,Sel,Size))send_msg)(inner,selector("setMinSize:"),zero);
      MVL(inner,"setVerticallyResizable:",1); MVL(inner,"setHorizontallyResizable:",0); MVL(inner,"setAutoresizingMask:",2);
      MVL(M0(inner,"textContainer"),"setWidthTracksTextView:",1);
      MVL(inner,"setRichText:",0); MVL(inner,"setAllowsUndo:",1);
      MV1(inner,"setString:",s); MV1(inner,"setDelegate:",target);
      MV1(view,"setDocumentView:",inner); MV0(inner,"release");
    }
  }
  if(kind==10) {
    view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("LunaImageView"),"alloc"),selector("initWithFrame:"),tiny);
    if(view) owned=1;
  }
  if(kind==11) {
    view=((Id (*)(Id,Sel,Rect,signed char))send_msg)(M0(get_class("NSPopUpButton"),"alloc"),selector("initWithFrame:pullsDown:"),tiny,0);
    if(view) { owned=1; MV1(view,"setTarget:",target); ((void (*)(Id,Sel,Sel))send_msg)(view,selector("setAction:"),selector("lunaSelect:")); MVL(view,"setTag:",id); }
  }
  if(kind==12) {
    view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSProgressIndicator"),"alloc"),selector("initWithFrame:"),tiny);
    if(view) {
      owned=1;
      MVL(view,"setStyle:",0); /* NSProgressIndicatorStyleBar */
      ((void (*)(Id,Sel,double))send_msg)(view,selector("setMinValue:"),0.0);
      ((void (*)(Id,Sel,double))send_msg)(view,selector("setMaxValue:"),1.0);
      MVL(view,"setIndeterminate:",0);
    }
  }
  if(kind==13) {
    view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSSlider"),"alloc"),selector("initWithFrame:"),tiny);
    if(view) {
      owned=1;
      ((void (*)(Id,Sel,double))send_msg)(view,selector("setMinValue:"),0.0);
      ((void (*)(Id,Sel,double))send_msg)(view,selector("setMaxValue:"),10000.0);
      ((void (*)(Id,Sel,double))send_msg)(view,selector("setDoubleValue:"),0.0);
      MVL(view,"setContinuous:",1);
      MV1(view,"setTarget:",target); ((void (*)(Id,Sel,Sel))send_msg)(view,selector("setAction:"),selector("lunaSlide:")); MVL(view,"setTag:",id);
    }
  }
  if((kind!=1 && kind!=4) && !view) { free(n); return -1; }
  n->id=id;n->parent=parent;n->kind=kind;n->win_id=win_id;n->view=view;n->inner=inner;
  n->par=p; n->ord=parent>0 ? index : 0;
  if(parent>0) shift_siblings(parent,index,1<<30,1,NULL);
  n->host=host_view(p,win_id);n->next=nodes;nodes=n;
  if(view) { MV1(n->host,"addSubview:",view); if(owned) MV0(view,"release"); }
  if(kind==2 || kind==5 || kind==3 || kind==7 || kind==8 || kind==11) { n->deffont=M0(view,"font"); if(n->deffont) M0(n->deffont,"retain"); }
  if(kind==9 && inner) { n->deffont=M0(inner,"font"); if(n->deffont) M0(n->deffont,"retain"); }
  if(!view && (kind==1 || kind==4)) {
    n->deco=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("LunaDecoView"),"alloc"),selector("initWithFrame:"),tiny);
    if(n->deco) { MVL(n->deco,"setWantsLayer:",1); MV1(n->host,"addSubview:",n->deco); MV0(n->deco,"release"); }
  }
  sync_order(n,0);
  return 0;
}
int luna_macos_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if(!n || !n->view || n->kind==6) return -1;
  if(n->kind>=10) return 0; /* image, select, progress and slider show no text */
  Id s=str(text,len); if(!s) return -1;
  suppress_change=1;
  if(n->kind==9) MV1(n->inner,"setString:",s);
  else MV1(n->view,(n->kind==3 || n->kind==7 || n->kind==8) ? "setTitle:" : "setStringValue:",s);
  if(n->has_vis && (n->kind==3 || n->kind==7 || n->kind==8)) style_button_title(n);
  suppress_change=0; return 0;
}

/* One menu line, `S` or `I<TAB>id<TAB>enabled<TAB>shortcut<TAB>label`, added to an NSMenu. */
static void append_menu_line(Id menu,char *p) {
  if(p[0]=='S' && p[1]==0) { MV1(menu,"addItem:",M0(get_class("NSMenuItem"),"separatorItem")); return; }
  if(!(p[0]=='I' && p[1]=='\t')) return;
  char *t1=strchr(p+2,'\t');
  char *t2=t1 ? strchr(t1+1,'\t') : NULL;
  char *t3=t2 ? strchr(t2+1,'\t') : NULL;
  if(!t1 || !t2 || !t3) return;
  *t1=0; *t2=0; *t3=0;
  int item_id=atoi(p+2);
  int en=atoi(t1+1);
  const char *sc=t2+1;
  const char *lbl=t3+1;
  Id mi=((Id (*)(Id,Sel,Id,Sel,Id))send_msg)(M0(get_class("NSMenuItem"),"alloc"),selector("initWithTitle:action:keyEquivalent:"),cstr(lbl),selector("lunaMenu:"),cstr(sc));
  MV1(mi,"setTarget:",target); MVL(mi,"setTag:",item_id); MVL(mi,"setEnabled:",en?1:0);
  MV1(menu,"addItem:",mi); MV0(mi,"release");
}
/* The NSMenu of a context menu payload (see luna_macos_set op 27). */
static Id build_context_menu(const unsigned char *data,int len) {
  char *buf=copy_cstr(data,len); if(!buf) return NULL;
  Id menu=M0(M0(get_class("NSMenu"),"alloc"),"init");
  if(!menu) { free(buf); return NULL; }
  MVL(menu,"setAutoenablesItems:",0);
  char *p=buf;
  while(*p) {
    char *nl=strchr(p,'\n'); if(nl) *nl=0;
    append_menu_line(menu,p);
    if(!nl) break;
    p=nl+1;
  }
  free(buf);
  return menu;
}

static int apply_menu(const unsigned char *data,int len) {
  Id main_menu=M0(M0(get_class("NSMenu"),"alloc"),"init");
  if(!main_menu) return -1;
  /* AppKit always reserves index 0 of mainMenu for the application menu. */
  Id app_item=M0(M0(get_class("NSMenuItem"),"alloc"),"init");
  Id app_sub=((Id (*)(Id,Sel,Id))send_msg)(M0(get_class("NSMenu"),"alloc"),selector("initWithTitle:"),cstr("Luna Native"));
  MV1(app_item,"setSubmenu:",app_sub); MV1(main_menu,"addItem:",app_item);
  MV0(app_sub,"release"); MV0(app_item,"release");
  if(len>0) {
    char *buf=copy_cstr(data,len); if(!buf) { MV0(main_menu,"release"); return -1; }
    Id cur_sub=NULL;
    char *p=buf;
    while(*p) {
      char *nl=strchr(p,'\n'); if(nl) *nl=0;
      if(p[0]=='M' && p[1]=='\t') {
        Id top=M0(M0(get_class("NSMenuItem"),"alloc"),"init");
        cur_sub=((Id (*)(Id,Sel,Id))send_msg)(M0(get_class("NSMenu"),"alloc"),selector("initWithTitle:"),cstr(p+2));
        MVL(cur_sub,"setAutoenablesItems:",0);
        MV1(top,"setSubmenu:",cur_sub); MV1(main_menu,"addItem:",top);
        MV0(cur_sub,"release"); MV0(top,"release");
      } else if(cur_sub) {
        append_menu_line(cur_sub,p);
      }
      if(!nl) break;
      p=nl+1;
    }
    free(buf);
  }
  MV1(app,"setMainMenu:",main_menu); MV0(main_menu,"release");
  return 0;
}

static void remove_nodes_for_window(int win_id) {
  Id nc=M0(get_class("NSNotificationCenter"),"defaultCenter");
  for(Node *n=nodes;n;n=n->next) if(!n->dead && n->win_id==win_id) n->dead=1;
  Event **e=&head; tail=NULL;
  while(*e) {
    Event *v=*e; int drop=0;
    if((v->kind==1 || v->kind==10 || v->kind==11) && v->id==win_id) drop=1;
    else if(is_node_event(v->kind) && v->id) {
      for(Node *x=nodes;x;x=x->next) if(x->id==v->id && x->dead) { drop=1; break; }
    }
    if(drop) { *e=v->next; free(v->text); free(v); } else { tail=v; e=&v->next; }
  }
  for(Node *n=nodes;n;n=n->next) {
    if(!n->dead || !n->view) continue;
    if(n->id==focused_id) focused_id=0;
    if(n->kind==5) MV1(n->view,"setDelegate:",NULL);
    if(n->kind==9) MV1(n->inner,"setDelegate:",NULL);
    if(n->kind==6) ((void (*)(Id,Sel,Id,Id,Id))send_msg)(nc,selector("removeObserver:name:object:"),target,NULL,M0(n->view,"contentView"));
  }
  Node **p=&nodes; while(*p) { Node *n=*p; if(n->dead) { *p=n->next; free_node(n); } else p=&n->next; }
}

/* op: 1 checked, 2 enabled, 3 focus, 4 selection, 5 scroll-to, 6 cursor,
 * 7 open-window, 8 close-window, 9 set-title, 10 set-icon, 11 set-menu,
 * 12 set-clipboard, 13 read-clipboard, 14 open-file, 15 save-file, 16 message,
 * 17 set-window-size, 18 set-visual-style, 19 set-measure-font,
 * 20 set-image, 21 set-image-fit, 22 set-options, 23 set-selected,
 * 24 set-progress, 25 set-slider-ticks, 26 set-slider-position,
 * 27 set-context-menu, 28 move, 29 set-interactive, 30 set-placeholder,
 * 31 set-password, 32 open-external, 33 set-tray, 34 set-tray-icon,
 * 35 remove-tray, 36 notify */
/* ---- Protocol v10 ops 37..45 ---- */
#define FLT_MAX_SIZE 3.4028234663852886e38
static Rect primary_screen_rect(const char *which) {
  Id screens=M0(get_class("NSScreen"),"screens");
  Id primary=(screens && ML0(screens,"count")>0) ? ((Id (*)(Id,Sel,unsigned long))send_msg)(screens,selector("objectAtIndex:"),0UL) : NULL;
  Rect none={{0,0},{0,0}};
  return primary ? rect_of(primary,which) : none;
}
static void apply_limits(Win *w) {
  Size mn={(double)(w->minw>0 ? w->minw : 0),(double)(w->minh>0 ? w->minh : 0)};
  Size mx={w->maxw>0 ? (double)w->maxw : FLT_MAX_SIZE,w->maxh>0 ? (double)w->maxh : FLT_MAX_SIZE};
  ((void (*)(Id,Sel,Size))send_msg)(w->window,selector("setContentMinSize:"),mn);
  ((void (*)(Id,Sel,Size))send_msg)(w->window,selector("setContentMaxSize:"),mx);
}
static int v10_set(int op,int id,int a,int b) {
  if(op==38) { /* blur: no node keeps keyboard focus */
    for(Win *w=wins;w;w=w->next) if(w->window) MV1(w->window,"makeFirstResponder:",NULL);
    poll_focus(); return 0; }
  if(op==39) { /* set-timer: id = tag, a = delay ms */
    if(id<=0 || a<0) return -1;
    Id num=((Id (*)(Id,Sel,int))send_msg)(get_class("NSNumber"),selector("numberWithInt:"),id);
    ((Id (*)(Id,Sel,double,Id,Sel,Id,signed char))send_msg)(get_class("NSTimer"),selector("scheduledTimerWithTimeInterval:target:selector:userInfo:repeats:"),(double)a/1000.0,target,selector("lunaTimer:"),num,(signed char)0);
    return 0; }
  if(op==37) { /* set-focusable */
    Node *n=find(id); if(!n) return -1;
    if(!(n->kind==1 || n->kind==2 || n->kind==4 || n->kind==6 || n->kind==10)) return 0; /* native controls always take focus */
    n->focusable=a!=0;
    return 0; }
  Win *w=find_win(id); if(!w || !w->window) return -1;
  switch(op) {
  case 40: /* focus-window */
    MV1(w->window,"makeKeyAndOrderFront:",NULL);
    ((void (*)(Id,Sel,int))send_msg)(app,selector("activateIgnoringOtherApps:"),1);
    return 0;
  case 41: if(a<0 || b<0) return -1; w->minw=a; w->minh=b; apply_limits(w); return 0;
  case 42: if(a<0 || b<0) return -1; w->maxw=a; w->maxh=b; apply_limits(w); return 0;
  case 43: { /* set-window-position: the top-left corner, y down from the top of the primary screen */
    Rect pf=primary_screen_rect("frame");
    Point tl={(double)a,pf.size.height-(double)b};
    ((void (*)(Id,Sel,Point))send_msg)(w->window,selector("setFrameTopLeftPoint:"),tl);
    return 0; }
  case 44: { /* center-window: the middle of the primary screen's usable area (NSWindow center is not the middle) */
    Rect vf=primary_screen_rect("visibleFrame");
    Rect f=rect_of(w->window,"frame");
    Point o={vf.origin.x+(vf.size.width-f.size.width)/2.0,vf.origin.y+(vf.size.height-f.size.height)/2.0};
    ((void (*)(Id,Sel,Point))send_msg)(w->window,selector("setFrameOrigin:"),o);
    return 0; }
  case 45: /* set-always-on-top: NSFloatingWindowLevel (3) / NSNormalWindowLevel (0) */
    MVL(w->window,"setLevel:",a ? 3 : 0);
    return 0;
  }
  return -1;
}
int luna_macos_set(int op,int id,int a,int b,const unsigned char *text,int len) {
  if(op>=37 && op<=45) return v10_set(op,id,a,b);
  if(op>=1 && op<=6) {
    Node *n=find(id); if(!n) return -1;
    Win *w=find_win(n->win_id);
    switch(op) {
    case 1:
      if(!n->view || (n->kind!=7 && n->kind!=8)) return -1;
      suppress_change=1; MVL(n->view,"setState:",a?1:0); suppress_change=0; return 0;
    case 2:
      if(!n->view || n->kind==6) return -1;
      if(n->kind==9) { MVL(n->inner,"setEditable:",a?1:0); MVL(n->inner,"setSelectable:",a?1:0); }
      else if(n->kind==10 || n->kind==12) return 0; /* a plain NSView (image, progress bar): no setEnabled:, sending it throws */
      else MVL(n->view,"setEnabled:",a?1:0); /* label, button, input, checkbox, toggle, select, slider: NSControls */
      return 0;
    case 3: {
      if(!w) return -1;
      Id t;
      if(n->kind==1 || n->kind==2 || n->kind==4 || n->kind==6 || (n->kind==10 && n->focusable)) {
        if(!n->focusable) return -1; /* protocol v10: only what SetFocusable made focusable */
        t=focus_target(n);
      } else {
        if(!n->view) return -1;
        t=n->kind==9 ? n->inner : n->view;
      }
      if(!t) return -1;
      MV1(w->window,"makeFirstResponder:",t);
      poll_focus(); return 0; }
    case 4: {
      if(!n->view || !w) return -1;
      /* An out-of-range NSRange makes setSelectedRange: throw NSRangeException: clamp both ends to the text (UTF-16 units). */
      if(n->kind==9) {
        Range r=clamp_range(a,b,M0(n->inner,"string"));
        ((void (*)(Id,Sel,Range))send_msg)(n->inner,selector("setSelectedRange:"),r); return 0;
      }
      if(n->kind==5) {
        Id editor=M0(n->view,"currentEditor");
        if(!editor) { MV1(w->window,"makeFirstResponder:",n->view); poll_focus(); editor=M0(n->view,"currentEditor"); }
        if(!editor) return -1;
        Range r=clamp_range(a,b,M0(editor,"string"));
        ((void (*)(Id,Sel,Range))send_msg)(editor,selector("setSelectedRange:"),r); return 0;
      }
      return -1; }
    case 5: {
      if(!n->view || n->kind!=6) return -1;
      Id clip=M0(n->view,"contentView");
      Point pt={(double)a,(double)b};
      suppress_scroll=1; /* the bounds-changed notification is posted synchronously: not a user scroll, not reported */
      ((void (*)(Id,Sel,Point))send_msg)(clip,selector("scrollToPoint:"),pt);
      MV1(n->view,"reflectScrolledClipView:",clip);
      suppress_scroll=0; return 0; }
    case 6:
      if(a<0 || a>7) return -1;
      n->cursor=a;
      if(w && n->host) MV1(w->window,"invalidateCursorRectsForView:",n->host);
      return 0;
    }
  }
  if(op>=20 && op<=28) {
    Node *n=find(id); if(!n) return -1;
    switch(op) {
    case 20: { /* set-image: a=-1 clears, a,b>0 raw RGBA8, otherwise an encoded PNG/JPEG */
      if(n->kind!=10) return -1;
      Id img=NULL;
      if(a==-1) {
        /* cleared */
      } else if(a>0 && b>0) {
        if(a>65535 || b>65535 || (long long)a*b*4!=(long long)len) return -1;
        typedef Id (*BmpInitFn)(Id,Sel,unsigned char **,long,long,long,long,signed char,signed char,Id,long,long);
        Id *cs_ptr=(Id *)dlsym(appkit,"NSDeviceRGBColorSpace");
        Id cs=(cs_ptr && *cs_ptr) ? *cs_ptr : cstr("NSDeviceRGBColorSpace");
        Id rep=((BmpInitFn)send_msg)(M0(get_class("NSBitmapImageRep"),"alloc"),
          selector("initWithBitmapDataPlanes:pixelsWide:pixelsHigh:bitsPerSample:samplesPerPixel:hasAlpha:isPlanar:colorSpaceName:bytesPerRow:bitsPerPixel:"),
          NULL,(long)a,(long)b,8L,4L,(signed char)1,(signed char)0,cs,(long)(a*4),32L);
        if(rep) {
          unsigned char *dst=((unsigned char *(*)(Id,Sel))send_msg)(rep,selector("bitmapData"));
          if(dst) {
            premultiply_rgba(dst,text,(long)a*b); /* the representation holds premultiplied alpha; the protocol's pixels are not */
            Size sz={(double)a,(double)b};
            img=((Id (*)(Id,Sel,Size))send_msg)(M0(get_class("NSImage"),"alloc"),selector("initWithSize:"),sz);
            if(img) MV1(img,"addRepresentation:",rep);
          }
          MV0(rep,"release");
        }
      } else {
        /* ImageIO behind NSImage decodes it; unreadable data gives nil or an empty image */
        Id data=((Id (*)(Id,Sel,const void *,unsigned long))send_msg)(get_class("NSData"),selector("dataWithBytes:length:"),text,(unsigned long)(len>0 ? len : 0));
        if(data && len>0) {
          Id cand=((Id (*)(Id,Sel,Id))send_msg)(M0(get_class("NSImage"),"alloc"),selector("initWithData:"),data);
          if(cand) {
            Id reps=M0(cand,"representations");
            Id rep=(reps && ML0(reps,"count")>0) ? ((Id (*)(Id,Sel,unsigned long))send_msg)(reps,selector("objectAtIndex:"),0UL) : NULL;
            long pw=rep ? ML0(rep,"pixelsWide") : 0, ph=rep ? ML0(rep,"pixelsHigh") : 0;
            if(pw>0 && ph>0) {
              Size sz={(double)pw,(double)ph}; /* 1 image pixel = 1 logical pixel, whatever the file's DPI says */
              ((void (*)(Id,Sel,Size))send_msg)(cand,selector("setSize:"),sz);
              img=cand;
            } else MV0(cand,"release");
          }
        }
      }
      if(n->image) MV0(n->image,"release");
      n->image=img;
      MVL(n->view,"setNeedsDisplay:",1);
      if(a!=-1) {
        Size isz={0,0};
        if(img) isz=((Size (*)(Id,Sel))send_msg)(img,selector("size"));
        enqueue(18,id,(int)isz.width,(int)isz.height,NULL);
      }
      return 0; }
    case 21:
      if(n->kind!=10 || a<0 || a>3) return -1;
      n->fit=a; MVL(n->view,"setNeedsDisplay:",1); return 0;
    case 22: { /* options joined by newlines; a = how many */
      if(n->kind!=11 || a<0) return -1;
      char *buf=copy_cstr(text,len); if(!buf) return -1;
      MV0(n->view,"removeAllItems");
      Id menu=M0(n->view,"menu");
      char *p=buf;
      for(int i=0;i<a;i++) {
        char *nl=strchr(p,'\n'); if(nl) *nl=0;
        Id mi=((Id (*)(Id,Sel,Id,Sel,Id))send_msg)(M0(get_class("NSMenuItem"),"alloc"),selector("initWithTitle:action:keyEquivalent:"),cstr(p),NULL,cstr(""));
        MV1(menu,"addItem:",mi); MV0(mi,"release");
        if(!nl) break;
        p=nl+1;
      }
      free(buf);
      MVL(n->view,"selectItemAtIndex:",-1);
      return 0; }
    case 23: { /* an index outside the items (or -1) selects none: selectItemAtIndex: throws on an invalid one */
      if(n->kind!=11) return -1;
      long count=ML0(n->view,"numberOfItems");
      MVL(n->view,"selectItemAtIndex:",(a>=0 && a<count) ? (long)a : -1L); return 0; }
    case 24: {
      if(n->kind!=12 || a<0 || a>10000) return -1;
      MVL(n->view,"setIndeterminate:",b!=0);
      ((void (*)(Id,Sel,double))send_msg)(n->view,selector("setDoubleValue:"),a/10000.0);
      if(b) MV1(n->view,"startAnimation:",NULL); else MV1(n->view,"stopAnimation:",NULL);
      return 0; }
    case 25:
      if(n->kind!=13 || a<1) return -1;
      ((void (*)(Id,Sel,double))send_msg)(n->view,selector("setMaxValue:"),(double)a);
      n->slide_last=(int)(((double (*)(Id,Sel))send_msg)(n->view,selector("doubleValue"))+0.5); /* the range may have clamped the position */
      return 0;
    case 26:
      if(n->kind!=13) return -1;
      ((void (*)(Id,Sel,double))send_msg)(n->view,selector("setDoubleValue:"),(double)a);
      n->slide_last=(int)(((double (*)(Id,Sel))send_msg)(n->view,selector("doubleValue"))+0.5); return 0;
    case 27: { /* a view shows its `menu` on right click by itself; a container's decoration view does too */
      if(!n->view && !n->deco) return -1;
      if(n->menu) { if(n->view) MV1(n->view,"setMenu:",NULL); if(n->deco) MV1(n->deco,"setMenu:",NULL); MV0(n->menu,"release"); n->menu=NULL; }
      if(len==0) return 0;
      Id m=build_context_menu(text,len); if(!m) return -1;
      if(n->view) MV1(n->view,"setMenu:",m);
      if(n->deco) MV1(n->deco,"setMenu:",m); /* the padding and the border belong to the label too */
      n->menu=m; /* keep our reference: released with the node */
      return 0; }
    case 28: { /* move: reorder the siblings and the subviews, keeping every view (and its focus) */
      if(n->parent!=a) return -1;
      if(n->parent<=0) return b==0 ? 0 : -1;
      int siblings=0; for(Node *x=nodes;x;x=x->next) if(!x->dead && x->parent==a) siblings++;
      if(b<0 || b>=siblings) return -1;
      int old=n->ord;
      if(b>old) shift_siblings(a,old+1,b,-1,n);
      else if(b<old) shift_siblings(a,b,old-1,1,n);
      n->ord=b;
      for(Node *x=nodes;x;x=x->next) if(!x->dead && (x==n || descendant(x,id))) sync_order(x,1);
      return 0; }
    }
  }
  switch(op) {
  case 29: { /* set-interactive: a = bits (1 click, 2 double-click, 4 hover, 8 press, 16 drag) */
    Node *n=find(id); if(!n) return -1;
    return set_interactive(n,a); }
  case 30: { /* set-placeholder: payload = the text */
    Node *n=find(id); if(!n) return -1;
    return set_placeholder(n,text,len); }
  case 31: { /* set-password: a = 1 shows bullets */
    Node *n=find(id); if(!n) return -1;
    return set_password(n,a); }
  case 33: return tray_set(id,a,b,text,len); /* set-tray */
  case 34: return tray_set_icon(a,b,text,len); /* set-tray-icon */
  case 35: tray_destroy(); return 0; /* remove-tray */
  case 36: return notify_show(id,text,len); /* notify */
  case 32: { /* open-external: payload = the target (id, a, b unused) */
    char *t=copy_cstr(text,len); if(!t) return -1;
    int rc=open_external(t); free(t); return rc; }
  case 18: { /* set-visual-style: a=border width*100, payload = encode_visual line */
    Node *n=find(id); if(!n) return -1;
    Vis v; memset(&v,0,sizeof v);
    if(parse_visual(text,len,a,&v)!=0) return -1;
    apply_visual(n,&v);
    return 0; }
  case 19: { /* set-measure-font: a=size*100 (0 = default), b=weight, payload = family */
    char *f=copy_cstr(text,len); if(!f) return -1;
    mfont_size=a; mfont_weight=b;
    snprintf(mfont_family,sizeof mfont_family,"%s",f);
    free(f); return 0; }
  case 7: { /* open-window */
    if(id<=0) return -1;
    char *t=copy_cstr(text,len); if(!t) return -1;
    Win *w=open_win(id,t,a,b); free(t);
    return w ? 0 : -1; }
  case 8: { /* close-window */
    if(id<=0) return -1;
    Win **pp=&wins;
    while(*pp && (*pp)->id!=id) pp=&(*pp)->next;
    if(!*pp) return -1;
    Win *w=*pp; *pp=w->next;
    remove_nodes_for_window(id);
    if(w->window) { MV1(w->window,"setDelegate:",NULL); MV0(w->window,"close"); MV0(w->window,"release"); }
    free(w);
    return 0; }
  case 9: { /* set-title */
    Win *w=find_win(id); if(!w || !w->window) return -1;
    Id s=str(text,len); if(!s) return -1;
    MV1(w->window,"setTitle:",s); return 0; }
  case 17: { /* set-window-size: a=width, b=height (logical px of the content area) */
    Win *w=find_win(id); if(!w || !w->window || a<=0 || b<=0) return -1;
    Rect old=rect_of(w->window,"frame");
    Point top_left={old.origin.x,old.origin.y+old.size.height};
    Size sz={(double)a,(double)b};
    ((void (*)(Id,Sel,Size))send_msg)(w->window,selector("setContentSize:"),sz);
    ((void (*)(Id,Sel,Point))send_msg)(w->window,selector("setFrameTopLeftPoint:"),top_left); /* grow downwards, keep the title bar in place */
    w->width=a; w->height=b;
    return 0; }
  case 10: { /* set-icon (raw RGBA -> app dock icon on macOS) */
    if(!find_win(id) || a<=0 || b<=0 || len!=a*b*4) return -1;
    if(id!=0) return 0;
    typedef Id (*BmpInitFn)(Id,Sel,unsigned char **,long,long,long,long,signed char,signed char,Id,long,long);
    Id *cs_ptr=(Id *)dlsym(appkit,"NSDeviceRGBColorSpace");
    Id cs=(cs_ptr && *cs_ptr) ? *cs_ptr : cstr("NSDeviceRGBColorSpace");
    Id rep=((BmpInitFn)send_msg)(M0(get_class("NSBitmapImageRep"),"alloc"),
      selector("initWithBitmapDataPlanes:pixelsWide:pixelsHigh:bitsPerSample:samplesPerPixel:hasAlpha:isPlanar:colorSpaceName:bytesPerRow:bitsPerPixel:"),
      NULL,(long)a,(long)b,8L,4L,(signed char)1,(signed char)0,cs,(long)(a*4),32L);
    if(!rep) return -1;
    unsigned char *dst=((unsigned char *(*)(Id,Sel))send_msg)(rep,selector("bitmapData"));
    if(dst) premultiply_rgba(dst,text,(long)a*b);
    Size sz={(double)a,(double)b};
    Id img=((Id (*)(Id,Sel,Size))send_msg)(M0(get_class("NSImage"),"alloc"),selector("initWithSize:"),sz);
    if(!img) { MV0(rep,"release"); return -1; }
    MV1(img,"addRepresentation:",rep); MV0(rep,"release");
    MV1(app,"setApplicationIconImage:",img); MV0(img,"release");
    return 0; }
  case 11: { /* set-menu (macOS main menu bar on window 0) */
    if(!find_win(id)) return -1;
    if(id!=0) return 0;
    return apply_menu(text,len); }
  case 12: { /* set-clipboard */
    Id s=str(text,len); if(!s) return -1;
    Id pb=M0(get_class("NSPasteboard"),"generalPasteboard");
    Id *pt=(Id *)dlsym(appkit,"NSPasteboardTypeString");
    Id type=(pt && *pt) ? *pt : cstr("public.utf8-plain-text");
    ML0(pb,"clearContents");
    ((signed char (*)(Id,Sel,Id,Id))send_msg)(pb,selector("setString:forType:"),s,type);
    return 0; }
  case 13: { /* read-clipboard */
    Id pb=M0(get_class("NSPasteboard"),"generalPasteboard");
    Id *pt=(Id *)dlsym(appkit,"NSPasteboardTypeString");
    Id type=(pt && *pt) ? *pt : cstr("public.utf8-plain-text");
    Id s=((Id (*)(Id,Sel,Id))send_msg)(pb,selector("stringForType:"),type);
    const char *t=utf8(s);
    enqueue(14,id,0,0,t ? t : "");
    return 0; }
  case 14: { /* open-file-dialog */
    Id t=str(text,len); if(!t) return -1;
    Id panel=M0(get_class("NSOpenPanel"),"openPanel");
    MV1(panel,"setTitle:",t); MVL(panel,"setCanChooseFiles:",1); MVL(panel,"setCanChooseDirectories:",0);
    long r=ML0(panel,"runModal");
    if(r==1) { Id url=M0(panel,"URL"); const char *p=utf8(url?M0(url,"path"):NULL); enqueue(15,id,p!=NULL,0,p?p:""); }
    else enqueue(15,id,0,0,"");
    return 0; }
  case 15: { /* save-file-dialog: a=title_len */
    if(a<0 || a>len) return -1;
    Id t=str(text,a), nm=str(text+a,len-a); if(!t || !nm) return -1;
    Id panel=M0(get_class("NSSavePanel"),"savePanel");
    MV1(panel,"setTitle:",t);
    if(len>a) MV1(panel,"setNameFieldStringValue:",nm);
    long r=ML0(panel,"runModal");
    if(r==1) { Id url=M0(panel,"URL"); const char *p=utf8(url?M0(url,"path"):NULL); enqueue(15,id,p!=NULL,0,p?p:""); }
    else enqueue(15,id,0,0,"");
    return 0; }
  case 16: { /* message-dialog: a=confirm, b=title_len */
    if(b<0 || b>len) return -1;
    Id t=str(text,b), m=str(text+b,len-b); if(!t || !m) return -1;
    Id alert=M0(M0(get_class("NSAlert"),"alloc"),"init");
    MV1(alert,"setMessageText:",t); MV1(alert,"setInformativeText:",m);
    ((Id (*)(Id,Sel,Id))send_msg)(alert,selector("addButtonWithTitle:"),cstr("OK"));
    if(a) ((Id (*)(Id,Sel,Id))send_msg)(alert,selector("addButtonWithTitle:"),cstr("Cancel"));
    long r=ML0(alert,"runModal"); MV0(alert,"release");
    enqueue(15,id,r==1000 ? 1 : 0,0,"");
    return 0; }
  }
  return -1;
}

static int has_removed_ancestor(Node *n) {
  /* walk the parent links: find() skips the dead nodes this is looking for */
  for(Node *a=n->par;a;a=a->par) if(a->dead && a->view) return 1;
  return 0;
}
static int descendant(Node *n,int id) { for(;n;n=n->par) if(n->id==id) return 1; return 0; }
int luna_macos_remove(int id) {
  Node *gone=find(id); if(!gone) return -1;
  if(gone->parent>0) shift_siblings(gone->parent,gone->ord+1,1<<30,-1,gone);
  for(Node *n=nodes;n;n=n->next) if(!n->dead && descendant(n,id)) n->dead=1;
  Event **e=&head; tail=NULL;
  while(*e) { Event *v=*e; Node *n=NULL; if(is_node_event(v->kind) && v->id) for(Node *x=nodes;x;x=x->next) if(x->id==v->id && x->dead) { n=x; break; }
    if(n) { *e=v->next; free(v->text); free(v); } else { tail=v; e=&v->next; } }
  Id nc=M0(get_class("NSNotificationCenter"),"defaultCenter");
  for(Node *n=nodes;n;n=n->next) {
    if(!n->dead || !n->view) continue;
    if(n->id==focused_id) focused_id=0;
    if(n->kind==5) MV1(n->view,"setDelegate:",NULL);
    if(n->kind==9) MV1(n->inner,"setDelegate:",NULL);
    if(n->kind==6) ((void (*)(Id,Sel,Id,Id,Id))send_msg)(nc,selector("removeObserver:name:object:"),target,NULL,M0(n->view,"contentView"));
    n->composing=0;
  }
  for(Node *n=nodes;n;n=n->next) {
    if(!n->dead || !(n->view || n->deco) || has_removed_ancestor(n)) continue;
    if(n->deco) MV0(n->deco,"removeFromSuperview");
    if(n->view) MV0(n->view,"removeFromSuperview");
  }
  Node **p=&nodes; while(*p) { Node *n=*p; if(n->dead) { *p=n->next; free_node(n); } else p=&n->next; }
  return 0;
}
static int key_event(Id event) {
  long flags=ML0(event,"modifierFlags");
  int code=(int)(ML0(event,"keyCode") & 0xFFFF);
  int mods=0; char name[16]={0};
  if(flags & 0x20000) mods|=1;
  if(flags & 0x40000) mods|=2;
  if(flags & 0x80000) mods|=4;
  if(flags & 0x100000) mods|=8|16;
  int swallow=0;
  static const int fkeys[12]={122,120,99,118,96,97,98,100,101,109,103,111};
  /* protocol v10: arrows, Home / End, Page Up / Down (the numeric keypad and function flags are not modifiers) */
  const char *nav=NULL;
  switch(code) {
  case 126: nav="ArrowUp"; break; case 125: nav="ArrowDown"; break; case 123: nav="ArrowLeft"; break; case 124: nav="ArrowRight"; break;
  case 115: nav="Home"; break; case 119: nav="End"; break; case 116: nav="PageUp"; break; case 121: nav="PageDown"; break;
  }
  if(nav) {
    strcpy(name,nav);
    /* a focused container owns the navigation keys (AppKit would beep); an input keeps them for its caret */
    Node *f=focused_id ? find(focused_id) : NULL;
    swallow=f && (f->kind==1 || f->kind==2 || f->kind==4 || f->kind==6 || f->kind==10);
  }
  else if(code==48) { strcpy(name,"Tab"); swallow=1; }
  else if(code==36 || code==76) strcpy(name,"Enter");
  else if(code==53) strcpy(name,"Escape");
  else {
    int f=-1; for(int i=0;i<12;i++) if(fkeys[i]==code) f=i;
    if(f>=0) snprintf(name,sizeof name,"F%d",f+1);
    else if(flags & (0x40000|0x80000|0x100000)) {
      const char *chars=utf8(M0(event,"charactersIgnoringModifiers"));
      if(!chars || !*chars) return 0;
      size_t l=strlen(chars); if(l>=sizeof name) l=sizeof name-1;
      memcpy(name,chars,l); name[l]=0;
      if(l==1) name[0]=(char)tolower((unsigned char)name[0]);
    } else return 0;
  }
  enqueue(8,0,mods,0,name);
  return swallow;
}
static Win *next_resized_win(void) {
  for(Win *w=wins;w;w=w->next) if(w->resized) return w;
  return NULL;
}
/* ---- Event loop integration (moonbitlang/core/async ExternalEventLoop) ----
 *
 * The UI stays on the process main thread: `luna_macos_poll` is a single-step
 * version of NSApplication's run loop (nextEventMatchingMask / sendEvent /
 * updateWindows), so the async scheduler, which also runs on the main thread,
 * can interleave AppKit work with its own. Any other thread may call
 * `luna_macos_wakeup`: it sets a mutex-protected flag and posts an
 * application-defined NSEvent (NSApplication postEvent:atStart: is
 * thread-safe), which makes a blocked nextEventMatchingMask return; a wakeup
 * that lands while poll is not waiting leaves that event in the queue and the
 * flag set, so the next poll returns at once. It touches no MoonBit state. */
static int take_wake(void) {
  pthread_mutex_lock(&wake_lock);
  int w=wake_pending; wake_pending=0;
  pthread_mutex_unlock(&wake_lock);
  return w;
}
int luna_macos_loop_init(void) {
  if(!app) return 0; /* armed by luna_macos_open */
  pthread_mutex_lock(&wake_lock); wake_app=app; pthread_mutex_unlock(&wake_lock);
  return 0;
}
void luna_macos_loop_terminate(void) {
  pthread_mutex_lock(&wake_lock); wake_app=NULL; wake_pending=0; pthread_mutex_unlock(&wake_lock);
}
/* Callable from any thread. Must not touch MoonBit memory. */
void luna_macos_wakeup(void) {
  pthread_mutex_lock(&wake_lock);
  wake_pending=1;
  Id a=wake_app;
  pthread_mutex_unlock(&wake_lock);
  if(!a) return;
  Id wpool=M0(M0(get_class("NSAutoreleasePool"),"alloc"),"init");
  Point origin={0,0};
  Id ev=((Id (*)(Id,Sel,unsigned long,Point,unsigned long,double,long,Id,short,long,long))send_msg)(
    get_class("NSEvent"),
    selector("otherEventWithType:location:modifierFlags:timestamp:windowNumber:context:subtype:data1:data2:"),
    15UL /* NSEventTypeApplicationDefined */,origin,0UL,0.0,0L,NULL,(short)0,0L,0L);
  if(ev) ((void (*)(Id,Sel,Id,int))send_msg)(a,selector("postEvent:atStart:"),ev,0);
  MV0(wpool,"drain");
}
static int ready_now(void) { return closed || head || next_resized_win(); }
static void renew_pool(void) {
  if(pool) MV0(pool,"drain");
  pool=M0(M0(get_class("NSAutoreleasePool"),"alloc"),"init");
}
/* poll must keep working after luna_macos_close drained the pool: the async
 * scheduler still waits for cancelled tasks to wind up after the host closed. */
int luna_macos_poll(int timeout_ms) {
  if(!app || !appkit) return -1;
  Id *mode=(Id *)dlsym(appkit,"NSDefaultRunLoopMode");
  if(!mode || !*mode) return -1;
  int woken=take_wake();
  if(ready_now()) return 1;
  int own_pool=!pool;
  if(own_pool) pool=M0(M0(get_class("NSAutoreleasePool"),"alloc"),"init");
  Id date_cls=get_class("NSDate");
  Id date;
  if(timeout_ms==0 || woken) date=M0(date_cls,"distantPast");
  else if(timeout_ms<0) date=M0(date_cls,"distantFuture");
  else date=((Id (*)(Id,Sel,double))send_msg)(date_cls,selector("dateWithTimeIntervalSinceNow:"),(double)timeout_ms/1000.0);
  int handled=0;
  /* The first wait blocks until `date`; once something arrived keep draining
   * the queue without blocking, so one poll handles a whole burst. */
  while(!closed && handled<512) {
    Id event=((Id (*)(Id,Sel,unsigned long,Id,Id,int))send_msg)(app,selector("nextEventMatchingMask:untilDate:inMode:dequeue:"),~0UL,date,*mode,1);
    if(!event) break;
    handled++;
    if(ML0(event,"type")!=15) { /* 15: our own wakeup event */
      int swallow=0;
      if(ML0(event,"type")==10) swallow=key_event(event);
      if((ML0(event,"type")==3 || ML0(event,"type")==4) && getenv("LUNA_VISUAL_READBACK")) {
        Point lp=((Point (*)(Id,Sel))send_msg)(event,selector("locationInWindow"));
        fprintf(stderr,"luna-menu: right mouse event type=%ld window=%s at %.0f,%.0f\n",ML0(event,"type"),M0(event,"window") ? "yes" : "none",lp.x,lp.y);
      }
      if(!swallow) {
        /* a Cmd+key that a menu item claims as its key equivalent runs on_menu inside sendEvent: (see there) */
        in_key_equivalent = ML0(event,"type")==10 && (ML0(event,"modifierFlags") & 0x100000);
        MV1(app,"sendEvent:",event);
        in_key_equivalent=0;
      }
    }
    date=M0(date_cls,"distantPast");
  }
  if(handled) MV0(app,"updateWindows");
  poll_focus();
  if(own_pool) { MV0(pool,"drain"); pool=NULL; } else renew_pool();
  take_wake(); /* the flag of the wakeup that just woke us; its event was drained above */
  return ready_now() ? 1 : 0;
}
static int pop_event(void) {
  free(cur.text); memset(&cur,0,sizeof cur);
  if(closed) return 0;
  if(!head) {
    Win *w=next_resized_win();
    if(!w) return -1;
    w->resized=0; cur.kind=1; cur.id=w->id; return 1;
  }
  Event *e=head; head=e->next; if(!head) tail=NULL;
  cur=*e; cur.next=NULL; free(e); return cur.kind;
}
int luna_macos_try_next(void) { return ready_now() ? pop_event() : -1; }
int luna_macos_next(void) {
  while(!ready_now()) { if(luna_macos_poll(-1)<0) closed=1; }
  return pop_event();
}
int luna_macos_event_id(void) { return cur.id; }
int luna_macos_event_a(void) { return cur.a; }
int luna_macos_event_b(void) { return cur.b; }
int luna_macos_event_text_len(void) { return cur.text ? (int)strlen(cur.text) : 0; }
int luna_macos_event_text_byte(int index) { return (unsigned char)cur.text[index]; }
int luna_macos_metric(int win_id,int kind) {
  if(kind==3) return detect_dark_theme();
  if(kind==6 || kind==7) { Rect vf=primary_screen_rect("visibleFrame"); return (int)(kind==6 ? vf.size.width : vf.size.height); }
  Win *w=find_win(win_id);
  if(!w) return kind==2 ? 100 : 0;
  if(kind==0) return w->width;
  if(kind==1) return w->height;
  if(kind==2) {
    if(!w->window) return 100;
    double f=((double (*)(Id,Sel))send_msg)(w->window,selector("backingScaleFactor"));
    int p=(int)(f*100.0+0.5);
    return p>0?p:100;
  }
  if(kind==4 || kind==5) { int x,y; win_position(w,&x,&y); return kind==4 ? x : y; }
  return 0;
}
int luna_macos_scale(void) { return luna_macos_metric(0,2); }
static int ceil_px(double v) { int i=(int)v; return v>(double)i ? i+1 : i; }
/* The size of a control that is not sized by text (progress bar, slider): its intrinsic height, or the fitting
 * size when AppKit reports none (NSViewNoIntrinsicMetric is -1). */
static int probe_height(Id view,int fallback) {
  Size sz=((Size (*)(Id,Sel))send_msg)(view,selector("intrinsicContentSize"));
  if(sz.height<=0) sz=((Size (*)(Id,Sel))send_msg)(view,selector("fittingSize"));
  return sz.height>0 ? ceil_px(sz.height) : fallback;
}
int luna_macos_measure(int kind,const unsigned char *text,int len,int max_width) {
  if(!wins || kind<2 || kind>=PROBE_KINDS || kind==4 || kind==6 || kind==9 || kind==10) return -1;
  Id s=str(text,len); if(!s) return -1;
  Id *slot=&probe_view[kind];
  if(!*slot) {
    Id view=NULL; Rect f={{0,0},{1,1}};
    if(kind==2) view=((Id (*)(Id,Sel,Id))send_msg)(get_class("NSTextField"),selector("wrappingLabelWithString:"),s);
    else if(kind==3 || kind==8) {
      view=((Id (*)(Id,Sel,Id,Id,Sel))send_msg)(get_class("NSButton"),selector("buttonWithTitle:target:action:"),s,NULL,NULL);
      if(view && kind==8) MVL(view,"setButtonType:",1); /* a toggle is a push-on/push-off button, as a real one */
    }
    else if(kind==7) view=((Id (*)(Id,Sel,Id,Id,Sel))send_msg)(get_class("NSButton"),selector("checkboxWithTitle:target:action:"),s,NULL,NULL);
    else if(kind==5) { view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSTextField"),"alloc"),selector("initWithFrame:"),f); if(view) view=M0(view,"autorelease"); }
    else if(kind==11) { view=((Id (*)(Id,Sel,Rect,signed char))send_msg)(M0(get_class("NSPopUpButton"),"alloc"),selector("initWithFrame:pullsDown:"),f,0); if(view) view=M0(view,"autorelease"); }
    else if(kind==12) {
      view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSProgressIndicator"),"alloc"),selector("initWithFrame:"),f);
      if(view) { view=M0(view,"autorelease"); MVL(view,"setStyle:",0); MVL(view,"setIndeterminate:",0); }
    }
    else if(kind==13) { view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSSlider"),"alloc"),selector("initWithFrame:"),f); if(view) view=M0(view,"autorelease"); }
    if(!view) return -1;
    M0(view,"retain"); /* the probe outlives the autorelease pool of this call; released by luna_macos_close */
    *slot=view;
    if(kind!=12 && kind!=13) { probe_deffont[kind]=M0(view,"font"); if(probe_deffont[kind]) M0(probe_deffont[kind],"retain"); }
  }
  Id view=*slot;
  if(kind==12) { measured_height=probe_height(view,16); return 160; }
  if(kind==13) { measured_height=probe_height(view,24); return 160; }
  /* The font of the requested style (or the control's own): the cell's size follows it. */
  { Id f=make_font(probe_deffont[kind],mfont_size,mfont_weight,mfont_family);
    MV1(view,"setFont:",f ? f : probe_deffont[kind]); }
  if(kind==11) {
    /* the pop-up button is as wide as its longest item (the text asked for), plus the arrows */
    MV0(view,"removeAllItems");
    ((void (*)(Id,Sel,Id))send_msg)(view,selector("addItemWithTitle:"),s);
    MVL(view,"selectItemAtIndex:",0);
  } else {
    MV1(view,(kind==3 || kind==7 || kind==8)?"setTitle:":"setStringValue:",s);
  }
  Id cell=M0(view,"cell"); if(!cell) return -1;
  Size sz=((Size (*)(Id,Sel))send_msg)(cell,selector("cellSize"));
  if(kind==2 && max_width>0 && sz.width>(double)max_width) {
    Rect b={{0,0},{(double)max_width,100000.0}};
    sz=((Size (*)(Id,Sel,Rect))send_msg)(cell,selector("cellSizeForBounds:"),b);
  }
  measured_height=ceil_px(sz.height);
  return kind==5 ? 160 : ceil_px(sz.width);
}
int luna_macos_measure_height(void) { return measured_height; }
int luna_macos_width(void) { return luna_macos_metric(0,0); }
int luna_macos_height(void) { return luna_macos_metric(0,1); }
int luna_macos_frame(int id,int x,int y,int w,int h,int cw,int ch) {
  Node *n=find(id); if(!n || w<0 || h<0) return -1;
  n->has_frame=1; n->fx=x; n->fy=y; n->fw=w; n->fh=h;
  if(n->view) {
    if(n->deco) place_node(n); /* the decoration over the whole frame, the control inside it */
    else { Rect r={{x,y},{w,h}}; ((void (*)(Id,Sel,Rect))send_msg)(n->view,selector("setFrame:"),r); }
    if(n->kind==6) { Rect d={{0,0},{cw,ch}}; ((void (*)(Id,Sel,Rect))send_msg)(n->inner,selector("setFrame:"),d); }
    if(n->sides[0] || n->sides[1] || n->sides[2] || n->sides[3]) update_side_borders(n);
    if(n->kind==9 && n->inner) {
      /* The text view fills the visible area (so its background shows and a click anywhere in it lands in the text)
       * and still grows with its text: minSize is the visible size, sizeToFit applies it. */
      Size cs=((Size (*)(Id,Sel))send_msg)(n->view,selector("contentSize"));
      if(cs.width>0 && cs.height>0) {
        ((void (*)(Id,Sel,Size))send_msg)(n->inner,selector("setMinSize:"),cs);
        Rect d={{0,0},{cs.width,cs.height}}; ((void (*)(Id,Sel,Rect))send_msg)(n->inner,selector("setFrame:"),d);
        MV0(n->inner,"sizeToFit");
      }
    }
    if(n->cursor>0) {
      Win *win=find_win(n->win_id);
      if(win && win->window && n->host) MV1(win->window,"invalidateCursorRectsForView:",n->host);
    }
  } else if(n->deco) {
    Rect r={{x,y},{w,h}}; ((void (*)(Id,Sel,Rect))send_msg)(n->deco,selector("setFrame:"),r);
    if(n->sides[0] || n->sides[1] || n->sides[2] || n->sides[3]) update_side_borders(n);
    if(n->cursor>0) {
      Win *win=find_win(n->win_id);
      if(win && win->window && n->host) MV1(win->window,"invalidateCursorRectsForView:",n->host);
    }
  }
  return 0;
}
/* ---- Test hooks (tests/macos_hardening; not part of the shim ABI) ----
 * luna_macos_debug(id, what): what 0..3 = x,y,w,h of the node's whole frame (the decoration view when it has one),
 * 4..7 = x,y,w,h of its control, all in points * 100; 8 = has a decoration view; 9 = the control isBezeled;
 * 10 = the control drawsBackground; 11 = control index - decoration index among the host's subviews (1 = right behind);
 * 12/13 = alphaValue * 1000 of the decoration / of the control. Missing things give -999999. */
int luna_macos_debug(int id,int what) {
  Node *n=find(id);
  if(n && what>=14 && what<=16) return what==14 ? n->interact : what==15 ? n->hover : n->pressed; /* containers have no control view */
  if(!n || !n->view) return -999999;
  Id outer=OUTER_OF(n);
  if(what>=0 && what<=7) {
    Rect r=rect_of(what<4 ? outer : n->view,"frame");
    double a[4]={r.origin.x,r.origin.y,r.size.width,r.size.height}, d=a[what&3]*100.0;
    return (int)(d+(d<0 ? -0.5 : 0.5));
  }
  switch(what) {
  case 8: return n->deco ? 1 : 0;
  case 9: return (int)((signed char (*)(Id,Sel))send_msg)(n->view,selector("isBezeled"));
  case 10: return (int)((signed char (*)(Id,Sel))send_msg)(n->view,selector("drawsBackground"));
  case 11: {
    if(!n->deco || !n->host) return -999999;
    Id subs=M0(n->host,"subviews"); long cnt=ML0(subs,"count"), di=-1, vi=-1;
    for(long i=0;i<cnt;i++) {
      Id sv=((Id (*)(Id,Sel,unsigned long))send_msg)(subs,selector("objectAtIndex:"),(unsigned long)i);
      if(sv==n->deco) di=i;
      if(sv==n->view) vi=i;
    }
    return (di<0 || vi<0) ? -999999 : (int)(vi-di); }
  case 12: return n->deco ? (int)(((double (*)(Id,Sel))send_msg)(n->deco,selector("alphaValue"))*1000.0+0.5) : -999999;
  case 13: return (int)(((double (*)(Id,Sel))send_msg)(n->view,selector("alphaValue"))*1000.0+0.5);
  /* protocol v8: 14 the interactive bits, 15 hovered, 16 pressed, 17 an input shows bullets (its cell is a secure cell),
   * 18 placeholder length in bytes (-1 none), 19 the control's class is NSSecureTextField */
  case 17: if(n->kind!=5) return -999999;
    return (int)(unsigned char)((signed char (*)(Id,Sel,Id))send_msg)(M0(n->view,"cell"),selector("isKindOfClass:"),get_class("NSSecureTextFieldCell"));
  case 18: { if(n->kind!=5) return -999999;
    const char *t=utf8(M0(M0(n->view,"cell"),"placeholderString")); return t ? (int)strlen(t) : -1; }
  case 19: if(n->kind!=5) return -999999;
    return (int)(unsigned char)((signed char (*)(Id,Sel,Id))send_msg)(n->view,selector("isKindOfClass:"),get_class("NSSecureTextField"));
  }
  return -999999;
}
/* Pointer injection for tests (window points from the top left of the content view). kind: 0 the pointer moves there
 * (what the tracking area reports), 1 a left press, 2 a left release, 3 the pointer leaves the window, 4 the pointer
 * moves there with the left button held (a drag). A press and a
 * release are real NSEvents sent through NSWindow, so the hit test and the view's mouseDown: / mouseUp: run. `clicks` is
 * the event's clickCount. 0 on success. */
int luna_macos_debug_mouse(int win_id,int kind,int x,int y,int clicks) {
  Win *w=find_win(win_id); if(!w || !w->window || !w->content) return -1;
  Point cp={(double)x,(double)y};
  Point wp=((Point (*)(Id,Sel,Point,Id))send_msg)(w->content,selector("convertPoint:toView:"),cp,NULL);
  if(kind==0) { hover_update(win_id,wp,0); return 0; }
  if(kind==3) { Point none={-1e9,-1e9}; hover_update(win_id,none,1); return 0; }
  if(kind!=1 && kind!=2 && kind!=4) return -1;
  long num=ML0(w->window,"windowNumber");
  Id ev=((Id (*)(Id,Sel,unsigned long,Point,unsigned long,double,long,Id,long,long,float))send_msg)(get_class("NSEvent"),
    selector("mouseEventWithType:location:modifierFlags:timestamp:windowNumber:context:eventNumber:clickCount:pressure:"),
    kind==1 ? 1UL : kind==2 ? 2UL : 6UL,wp,0UL,0.0,num,NULL,0L,(long)(clicks>0 ? clicks : 1),kind==2 ? 0.0f : 1.0f);
  if(!ev) return -1;
  MV1(w->window,"sendEvent:",ev);
  return 0;
}
/* The node's rectangle in window coordinates (points * 100): what 0..3 = x, y, w, h; -999999 when it has none. */
int luna_macos_debug_rect(int id,int what) {
  Node *n=find(id); Rect r;
  if(!n || what<0 || what>3 || !node_window_rect(n,&r)) return -999999;
  double a[4]={r.origin.x,r.origin.y,r.size.width,r.size.height}, d=a[what]*100.0;
  return (int)(d+(d<0 ? -0.5 : 0.5));
}
/* The id of the node whose view receives a press at the content-view point (x, y) (what NSWindow's hit test finds), 0 when
 * it is a plain background view, -1 on failure. The core never sends a real press to a button from a test: NSButton
 * tracks the mouse in a modal loop until the real button goes up. */
int luna_macos_debug_hit(int win_id,int x,int y) {
  Win *w=find_win(win_id); if(!w || !w->content) return -1;
  Point cp={(double)x,(double)y};
  Id sup=M0(w->content,"superview");
  Point sp=sup ? ((Point (*)(Id,Sel,Point,Id))send_msg)(w->content,selector("convertPoint:toView:"),cp,sup) : cp;
  Id hit=((Id (*)(Id,Sel,Point))send_msg)(sup ? sup : w->content,selector("hitTest:"),sp);
  while(hit) {
    for(Node *n=nodes;n;n=n->next) if(!n->dead && (n->view==hit || n->deco==hit || n->inner==hit)) return n->id;
    if(hit==w->content) return 0;
    hit=M0(hit,"superview");
  }
  return 0;
}
/* Presses Return in an input through its field editor, as the keyboard does: the editor asks the field's delegate. */
int luna_macos_debug_return(int id) {
  Node *n=find(id); if(!n || n->kind!=5 || !n->view) return -1;
  Win *w=find_win(n->win_id); if(!w || !w->window) return -1;
  Id editor=M0(n->view,"currentEditor");
  if(!editor) { MV1(w->window,"makeFirstResponder:",n->view); editor=M0(n->view,"currentEditor"); }
  if(!editor) return -1;
  MV1(editor,"doCommandBySelector:",(Id)selector("insertNewline:"));
  return 0;
}
/* Drops the newline separated local paths on a window through a private pasteboard (what performDragOperation: reads).
 * Returns how many files were reported, -1 on failure. */
int luna_macos_debug_drop(int win_id,const unsigned char *text,int len) {
  Win *w=find_win(win_id); if(!w) return -1;
  char *buf=copy_cstr(text,len); if(!buf) return -1;
  Id pb=M0(get_class("NSPasteboard"),"pasteboardWithUniqueName");
  if(!pb) { free(buf); return -1; }
  MV0(pb,"clearContents");
  Id urls=M0(M0(get_class("NSMutableArray"),"alloc"),"init");
  char *save=NULL;
  for(char *line=strtok_r(buf,"\n",&save);line;line=strtok_r(NULL,"\n",&save)) {
    Id u=MV1R(get_class("NSURL"),"fileURLWithPath:",cstr(line));
    if(u) MV1(urls,"addObject:",u);
  }
  MV1R(pb,"writeObjects:",urls); MV0(urls,"release");
  free(buf);
  int n=deliver_drop(win_id,pb);
  MV0(pb,"releaseGlobally");
  return n;
}
/* 1 when the window's content view is registered for file drops. */
int luna_macos_debug_drop_registered(int win_id) {
  Win *w=find_win(win_id); if(!w || !w->content) return -1;
  Id types=M0(w->content,"registeredDraggedTypes");
  return types && (unsigned char)((signed char (*)(Id,Sel,Id))send_msg)(types,selector("containsObject:"),cstr("public.file-url")) ? 1 : 0;
}
int luna_macos_debug_external_ok(const unsigned char *text,int len) {
  char *t=copy_cstr(text,len); if(!t) return 0;
  int ok=external_target_ok(t); free(t); return ok;
}
int luna_macos_debug_last_external_is(const unsigned char *text,int len) {
  return (int)strlen(last_external)==len && memcmp(last_external,text,(size_t)len)==0;
}
/* Tray / notification probes. what: 0 shown (1/0), 1 selectable menu items, 2 choose menu item k (index), 3 left click,
 * 4 has an image, 5 notifications requested, 6 delivered to the notification centre, 7 clicks seen, 8 bundled (1/0). */
int luna_macos_debug_tray(int what,int k) {
  switch(what) {
  case 0: return tray_item ? 1 : 0;
  case 1: return tray_item ? tray_menu_items : -1;
  case 2: {
    if(!tray_menu || k<0 || k>=(int)ML0(tray_menu,"numberOfItems")) return -1;
    Id mi=((Id (*)(Id,Sel,long))send_msg)(tray_menu,selector("itemAtIndex:"),(long)k);
    if(!mi || ML0(mi,"tag")<=0) return -1;
    enqueue(13,(int)ML0(mi,"tag"),0,0,NULL);
    return 0; }
  case 3: if(!tray_item) return -1; tray_clicks++; enqueue(28,0,0,0,NULL); return 0;
  case 4: { if(!tray_item) return -1; Id b=M0(tray_item,"button"); return b && M0(b,"image") ? 1 : 0; }
  case 5: return notify_count;
  case 6: return notify_delivered;
  case 7: return tray_clicks;
  case 8: { Id bundle=M0(get_class("NSBundle"),"mainBundle"); return bundle && M0(bundle,"bundleIdentifier") ? 1 : 0; }
  }
  return -1;
}
int luna_macos_debug_tray_title_is(const unsigned char *text,int len) {
  return tray_item && (int)strlen(tray_text)==len && memcmp(tray_text,text,(size_t)len)==0;
}
int luna_macos_debug_last_notify_is(const unsigned char *text,int len) {
  return (int)strlen(last_notify)==len && memcmp(last_notify,text,(size_t)len)==0;
}
/* Renders window `win_id`'s content view (all its subviews, layers included) into a bitmap. what=0: counts the pixels of
 * [x0,x1) x [y0,y1) (points, from the top left) that differ from the colour 0xRRGGBB by more than 32 in any channel;
 * what=1: the colour 0xRRGGBB of the pixel at (x0,y0). -1 on failure. */
/* Protocol v10 probes. what: 0 the node is focusable, 1 its focus view accepts first responder, 2 it is the first
 * responder of its window. */
int luna_macos_debug_focus(int id,int what) {
  Node *n=find(id); if(!n) return -1;
  Id t=focus_target(n); if(!t) return -1;
  switch(what) {
  case 0: return n->focusable;
  case 1: return ((signed char (*)(Id,Sel))send_msg)(t,selector("acceptsFirstResponder")) ? 1 : 0;
  case 2: { Win *w=find_win(n->win_id); return (w && w->window && M0(w->window,"firstResponder")==t) ? 1 : 0; }
  }
  return -1;
}
/* Window probes. what: 0 / 1 content min width / height, 2 / 3 content max width / height (capped at 100000),
 * 4 window level, 5 visible. */
int luna_macos_debug_window(int win_id,int what) {
  Win *w=find_win(win_id); if(!w || !w->window) return -1;
  if(what>=0 && what<=3) {
    Size sz=((Size (*)(Id,Sel))send_msg)(w->window,selector(what<2 ? "contentMinSize" : "contentMaxSize"));
    double v=(what&1) ? sz.height : sz.width;
    return v>100000.0 ? 100000 : (int)v;
  }
  if(what==4) return (int)ML0(w->window,"level");
  if(what==5) return ((signed char (*)(Id,Sel))send_msg)(w->window,selector("isVisible")) ? 1 : 0;
  return -1;
}
/* Run key_event with a synthetic key-down (macOS virtual key `code`, NSEvent modifier `flags`) as if node `focused`
 * had keyboard focus; returns whether the key was swallowed (1) or left to AppKit (0), -1 when the event could not be made. */
int luna_macos_debug_key(int code,int flags,int focused) {
  Id ev=((Id (*)(Id,Sel,unsigned long,Point,unsigned long,double,long,Id,Id,Id,signed char,unsigned short))send_msg)(get_class("NSEvent"),
    selector("keyEventWithType:location:modifierFlags:timestamp:windowNumber:context:characters:charactersIgnoringModifiers:isARepeat:keyCode:"),
    10UL,(Point){0,0},(unsigned long)flags,0.0,0L,NULL,cstr(""),cstr(""),(signed char)0,(unsigned short)code);
  if(!ev) return -1;
  int saved=focused_id; focused_id=focused;
  int r=key_event(ev);
  focused_id=saved;
  return r;
}
int luna_macos_debug_pixels(int win_id,int what,int x0,int y0,int x1,int y1,int rgb) {
  Win *w=find_win(win_id); if(!w || !w->content) return -1;
  Id content=w->content;
  Rect b=rect_of(content,"bounds");
  if(b.size.width<=0 || b.size.height<=0) return -1;
  MV0(content,"layoutSubtreeIfNeeded");
  MV0(content,"displayIfNeeded");
  Id rep=((Id (*)(Id,Sel,Rect))send_msg)(content,selector("bitmapImageRepForCachingDisplayInRect:"),b);
  if(!rep) return -1;
  ((void (*)(Id,Sel,Rect,Id))send_msg)(content,selector("cacheDisplayInRect:toBitmapImageRep:"),b,rep);
  long pw=ML0(rep,"pixelsWide"), ph=ML0(rep,"pixelsHigh");
  if(pw<=0 || ph<=0) return -1;
  double sx=(double)pw/b.size.width, sy=(double)ph/b.size.height;
  Id srgb=M0(get_class("NSColorSpace"),"sRGBColorSpace");
  int count=0;
  if(what==1) { x1=x0+1; y1=y0+1; }
  for(int y=y0;y<y1;y++) for(int x=x0;x<x1;x++) {
    long px=(long)(((double)x+0.5)*sx), py=(long)(((double)y+0.5)*sy);
    if(px<0 || py<0 || px>=pw || py>=ph) continue;
    Id c=((Id (*)(Id,Sel,long,long))send_msg)(rep,selector("colorAtX:y:"),px,py);
    if(c) c=((Id (*)(Id,Sel,Id))send_msg)(c,selector("colorUsingColorSpace:"),srgb);
    if(!c) return -1;
    double r=0,g=0,bl=0,a=0;
    ((void (*)(Id,Sel,double *,double *,double *,double *))send_msg)(c,selector("getRed:green:blue:alpha:"),&r,&g,&bl,&a);
    int ri=(int)(r*255.0+0.5), gi=(int)(g*255.0+0.5), bi=(int)(bl*255.0+0.5);
    if(what==1) return (ri<<16)|(gi<<8)|bi;
    int dr=ri-((rgb>>16)&255), dg=gi-((rgb>>8)&255), db=bi-(rgb&255);
    if(dr<0) dr=-dr;
    if(dg<0) dg=-dg;
    if(db<0) db=-db;
    if(dr>32 || dg>32 || db>32) count++;
  }
  return count;
}
void luna_macos_close(void) {
  if(app) tray_destroy();
  while(nodes) { Node *n=nodes; nodes=n->next; if(n->kind==5 && n->view) MV1(n->view,"setDelegate:",NULL); if(n->kind==9 && n->inner) MV1(n->inner,"setDelegate:",NULL); free_node(n); }
  while(head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(cur.text); memset(&cur,0,sizeof cur);
  for(int i=0;i<PROBE_KINDS;i++) {
    if(probe_view[i]) MV0(probe_view[i],"release");
    if(probe_deffont[i]) MV0(probe_deffont[i],"release");
    probe_view[i]=NULL; probe_deffont[i]=NULL;
  }
  mfont_size=mfont_weight=0; mfont_family[0]=0;
  focused_id=0;
  if(appkit) MV0(get_class("NSEvent"),"stopPeriodicEvents");
  if(observing_theme && app && target) {
    ((void (*)(Id,Sel,Id,Id))send_msg)(app,selector("removeObserver:forKeyPath:"),target,cstr("effectiveAppearance"));
    observing_theme=0;
  }
  if(target) { Id nc=M0(get_class("NSNotificationCenter"),"defaultCenter"); MV1(nc,"removeObserver:",target); }
  while(wins) {
    Win *w=wins; wins=w->next;
    if(w->window) { MV1(w->window,"setDelegate:",NULL); MV0(w->window,"close"); MV0(w->window,"release"); }
    free(w);
  }
  if(target) { MV0(target,"release"); target=NULL; }
  if(pool) { MV0(pool,"drain"); pool=NULL; }
  /* Objective-C classes are process-global; retain loaded libraries. */
}
#else
int luna_macos_event_id(void) { return 0; }
int luna_macos_event_a(void) { return 0; }
int luna_macos_event_b(void) { return 0; }
int luna_macos_event_text_len(void) { return 0; }
int luna_macos_event_text_byte(int index) { (void)index; return 0; }
int luna_macos_open(void) { return -1; }
int luna_macos_create(int id,int parent,int index,int kind,const unsigned char *text,int len) { (void)id;(void)parent;(void)index;(void)kind;(void)text;(void)len;return -1; }
int luna_macos_text(int id,const unsigned char *text,int len) { (void)id;(void)text;(void)len;return -1; }
int luna_macos_set(int op,int id,int a,int b,const unsigned char *text,int len) { (void)op;(void)id;(void)a;(void)b;(void)text;(void)len;return -1; }
int luna_macos_remove(int id) { (void)id;return -1; }
int luna_macos_next(void) { return 0; }
int luna_macos_poll(int timeout_ms) { (void)timeout_ms; return -1; }
int luna_macos_try_next(void) { return -1; }
void luna_macos_wakeup(void) {}
int luna_macos_loop_init(void) { return -1; }
void luna_macos_loop_terminate(void) {}
void luna_macos_close(void) {}
int luna_macos_scale(void) { return 100; }
int luna_macos_metric(int win_id,int kind) { (void)win_id; return kind==2 ? 100 : 0; }
int luna_macos_measure(int kind,const unsigned char *text,int len,int max_width) { (void)kind;(void)text;(void)len;(void)max_width;return -1; }
int luna_macos_measure_height(void) { return 0; }
int luna_macos_width(void) { return 0; }
int luna_macos_height(void) { return 0; }
int luna_macos_frame(int id,int x,int y,int w,int h,int cw,int ch) { (void)id;(void)x;(void)y;(void)w;(void)h;(void)cw;(void)ch;return -1; }
int luna_macos_debug(int id,int what) { (void)id;(void)what;return -999999; }
int luna_macos_debug_pixels(int win_id,int what,int x0,int y0,int x1,int y1,int rgb) { (void)win_id;(void)what;(void)x0;(void)y0;(void)x1;(void)y1;(void)rgb;return -1; }
int luna_macos_debug_mouse(int win_id,int kind,int x,int y,int clicks) { (void)win_id;(void)kind;(void)x;(void)y;(void)clicks;return -1; }
int luna_macos_debug_rect(int id,int what) { (void)id;(void)what;return -999999; }
int luna_macos_debug_return(int id) { (void)id;return -1; }
int luna_macos_debug_hit(int win_id,int x,int y) { (void)win_id;(void)x;(void)y;return -1; }
int luna_macos_debug_drop(int win_id,const unsigned char *text,int len) { (void)win_id;(void)text;(void)len;return -1; }
int luna_macos_debug_drop_registered(int win_id) { (void)win_id;return -1; }
int luna_macos_debug_tray(int what,int k) { (void)what;(void)k;return -1; }
int luna_macos_debug_focus(int id,int what) { (void)id;(void)what;return -1; }
int luna_macos_debug_window(int win_id,int what) { (void)win_id;(void)what;return -1; }
int luna_macos_debug_key(int code,int flags,int focused) { (void)code;(void)flags;(void)focused;return -1; }
int luna_macos_debug_tray_title_is(const unsigned char *text,int len) { (void)text;(void)len;return 0; }
int luna_macos_debug_last_notify_is(const unsigned char *text,int len) { (void)text;(void)len;return 0; }
int luna_macos_debug_external_ok(const unsigned char *text,int len) { (void)text;(void)len;return 0; }
int luna_macos_debug_last_external_is(const unsigned char *text,int len) { (void)text;(void)len;return 0; }
#endif
