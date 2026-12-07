/* AppKit binding through the Objective-C runtime (no headers or SDK needed at
 * build time beyond libc).
 *
 * Exports the luna_macos_* shim ABI described in docs/host-protocol.md. Element
 * kinds: 1 column, 2 label, 3 button, 4 row, 5 input, 6 scroll, 7 checkbox,
 * 8 toggle, 9 textarea. Event kinds: 0 closed, 1 resized, 2 pressed, 3 text,
 * 4 toggled, 5 focus, 6 selection, 7 scrolled, 8 key, 9 composition. */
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
typedef struct Node {
  int id,parent,kind,dead;
  Id view;   /* placed with setFrame: (the scroll view for scroll and textarea) */
  Id inner;  /* scroll: the flipped document view; textarea: the NSTextView */
  Id host;   /* the view this node was added to */
  int composing, sel_start, sel_end;
  struct Node *next;
} Node;
typedef struct Event { int kind,id,a,b; char *text; struct Event *next; } Event;
static void *appkit,*objc;
static Id app,window,content,target,pool;
static Node *nodes;
static Event *head,*tail;
static int closed, suppress_change, focused_id;
static Event cur;
static int class_registered;
static Id probe_label,probe_button,probe_entry,probe_check,probe_toggle;
static int measured_height;
static int viewport_width=360, viewport_height=240, resized;
static void *send_msg;
#if defined(__x86_64__)
static void *send_stret;
#endif
static Id (*get_class)(const char *);
static Sel (*selector)(const char *);
static Id (*allocate_class)(Id,const char *,size_t);
static void (*register_class)(Id);
static int (*add_method)(Id,Sel,void *,const char *);
static Id *key_mode_ptr;

#define M0(obj,name) ((Id (*)(Id,Sel))send_msg)(obj,selector(name))
#define MV0(obj,name) ((void (*)(Id,Sel))send_msg)(obj,selector(name))
#define MV1(obj,name,arg) ((void (*)(Id,Sel,Id))send_msg)(obj,selector(name),arg)
#define MVL(obj,name,arg) ((void (*)(Id,Sel,long))send_msg)(obj,selector(name),(long)(arg))
#define ML0(obj,name) ((long (*)(Id,Sel))send_msg)(obj,selector(name))
static Node *find(int id) { for(Node *n=nodes;n;n=n->next) if(!n->dead && n->id==id) return n; return NULL; }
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
static void enqueue(int kind,int id,int a,int b,const char *text) {
  Event *e=calloc(1,sizeof(*e)); if(!e) { closed=1; return; }
  if(text) { e->text=strdup(text); if(!e->text) { free(e); closed=1; return; } }
  e->kind=kind; e->id=id; e->a=a; e->b=b; if(tail) tail->next=e; else head=e; tail=e;
}
static Node *node_for_view(Id v) {
  for(Node *n=nodes;n;n=n->next) if(!n->dead && (n->view==v || n->inner==v)) return n;
  return NULL;
}
/* The node a responder belongs to: a control, a textarea's NSTextView, or the
   field editor that edits a text field (its delegate is the field). */
static Node *node_for_responder(Id r) {
  if(!r) return NULL;
  Node *n=node_for_view(r);
  if(n) return n;
  Id d=M0(r,"delegate");
  return d ? node_for_view(d) : NULL;
}
static void poll_focus(void) {
  if(!window) return;
  Node *n=node_for_responder(M0(window,"firstResponder"));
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
static void report_text(Node *n,Id view_or_editor_text) {
  const char *text=utf8(view_or_editor_text);
  if(!text) { closed=1; return; }
  enqueue(3,n->id,0,0,text);
}
/* Text fields: controlTextDidChange:. While an input method holds marked text
   the composition is reported instead, and the text only once it is committed. */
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
/* Text areas: the NSTextView delegate's textDidChange:. */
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
  Id clip=M0(note,"object");
  for(Node *n=nodes;n;n=n->next) if(!n->dead && n->kind==6 && M0(n->view,"contentView")==clip) {
    Rect b=rect_of(clip,"bounds");
    enqueue(7,n->id,(int)b.origin.x,(int)b.origin.y,NULL);
    return;
  }
}
static void on_close(Id self,Sel sel,Id note) { (void)self;(void)sel;(void)note; closed=1; }
static void on_resize(Id self,Sel sel,Id note) {
  (void)self;(void)sel;(void)note; if(!content) return;
  Rect r=rect_of(content,"bounds");
  int w=(int)r.size.width, h=(int)r.size.height;
  if(w!=viewport_width || h!=viewport_height) { viewport_width=w; viewport_height=h; resized=1; }
}
static void on_backing(Id self,Sel sel,Id note) { (void)self;(void)sel;(void)note; resized=1; }
static signed char on_flipped(Id self,Sel sel) { (void)self;(void)sel; return 1; }
#define LOAD(dst,lib,name) do { *(void **)(&(dst))=dlsym(lib,name); if(!(dst)) goto fail; } while(0)
int luna_macos_open(void) {
  if(!pthread_main_np() || window || appkit) return -1;
  objc=dlopen("/usr/lib/libobjc.A.dylib",RTLD_NOW|RTLD_LOCAL);
  appkit=dlopen("/System/Library/Frameworks/AppKit.framework/AppKit",RTLD_NOW|RTLD_LOCAL);
  if(!objc || !appkit) goto fail;
  LOAD(send_msg,objc,"objc_msgSend"); LOAD(get_class,objc,"objc_getClass"); LOAD(selector,objc,"sel_registerName");
#if defined(__x86_64__)
  LOAD(send_stret,objc,"objc_msgSend_stret");
#endif
  LOAD(allocate_class,objc,"objc_allocateClassPair"); LOAD(register_class,objc,"objc_registerClassPair"); LOAD(add_method,objc,"class_addMethod");
  pool=M0(M0(get_class("NSAutoreleasePool"),"alloc"),"init");
  Id cls=allocate_class(get_class("NSObject"),"LunaNativeTarget",0); if(!cls) goto fail;
  if(!add_method(cls,selector("lunaClick:"),(void *)on_click,"v@:@") || !add_method(cls,selector("lunaToggle:"),(void *)on_toggle,"v@:@") ||
     !add_method(cls,selector("controlTextDidChange:"),(void *)on_change,"v@:@") || !add_method(cls,selector("textDidChange:"),(void *)on_text_did_change,"v@:@") ||
     !add_method(cls,selector("lunaSelection:"),(void *)on_selection,"v@:@") || !add_method(cls,selector("lunaScrolled:"),(void *)on_scrolled,"v@:@") ||
     !add_method(cls,selector("windowWillClose:"),(void *)on_close,"v@:@") || !add_method(cls,selector("windowDidResize:"),(void *)on_resize,"v@:@") ||
     !add_method(cls,selector("windowDidChangeBackingProperties:"),(void *)on_backing,"v@:@")) goto fail;
  register_class(cls); class_registered=1; target=M0(M0(cls,"alloc"),"init");
  Id flipped_cls=allocate_class(get_class("NSView"),"LunaFlippedView",0); if(!flipped_cls) goto fail;
  if(!add_method(flipped_cls,selector("isFlipped"),(void *)on_flipped,"c@:")) goto fail;
  register_class(flipped_cls);
  app=M0(get_class("NSApplication"),"sharedApplication");
  ((int (*)(Id,Sel,long))send_msg)(app,selector("setActivationPolicy:"),0);
  MV0(app,"finishLaunching");
  /* Focus can move without an input event (Accessibility, programmatic): a
     periodic event wakes the loop so the host notices and reports it. */
  ((void (*)(Id,Sel,double,double))send_msg)(get_class("NSEvent"),selector("startPeriodicEventsAfterDelay:withPeriod:"),0.1,0.1);
  Rect r={{100,100},{360,240}};
  window=((Id (*)(Id,Sel,Rect,unsigned long,unsigned long,int))send_msg)(M0(get_class("NSWindow"),"alloc"),selector("initWithContentRect:styleMask:backing:defer:"),r,15UL,2UL,0);
  if(!window) goto fail;
  ((void (*)(Id,Sel,int))send_msg)(window,selector("setReleasedWhenClosed:"),0);
  MV1(window,"setDelegate:",target);
  /* A flipped content view puts the origin at the top left, like every other host. */
  Rect cr={{0,0},{360,240}};
  Id flipped=((Id (*)(Id,Sel,Rect))send_msg)(M0(flipped_cls,"alloc"),selector("initWithFrame:"),cr);
  if(!flipped) goto fail;
  MV1(window,"setContentView:",flipped); MV0(flipped,"release");
  content=M0(window,"contentView");
  Id title=cstr("Luna Native"); MV1(window,"setTitle:",title);
  { Id nc=M0(get_class("NSNotificationCenter"),"defaultCenter");
    Id *sel_name=(Id *)dlsym(appkit,"NSTextViewDidChangeSelectionNotification");
    if(sel_name && *sel_name) ((void (*)(Id,Sel,Id,Sel,Id,Id))send_msg)(nc,selector("addObserver:selector:name:object:"),target,selector("lunaSelection:"),*sel_name,NULL); }
  MV1(window,"makeKeyAndOrderFront:",NULL);
  ((void (*)(Id,Sel,int))send_msg)(app,selector("activateIgnoringOtherApps:"),1);
  closed=0; return 0;
fail:
  if(window) { MV0(window,"release"); window=NULL; }
  if(target) { MV0(target,"release"); target=NULL; }
  if(pool) { MV0(pool,"drain"); pool=NULL; }
  if(!class_registered) {
    if(appkit) dlclose(appkit);
    if(objc) dlclose(objc);
    appkit=NULL; objc=NULL;
  }
  return -1;
}
/* The view children of `p` are added to: the nearest scroll container's document view, else the window's. */
static Id host_view(Node *p) {
  while(p) { if(p->kind==6) return p->inner; p=find(p->parent); }
  return content;
}
int luna_macos_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
  if(!window || id<=0 || index<0 || find(id) || kind<1 || kind>9) return -1;
  Node *p=parent?find(parent):NULL;
  if((parent && (!p || (p->kind!=1 && p->kind!=4 && p->kind!=6))) || (!parent && nodes)) return -1;
  int count=0; for(Node *n=nodes;n;n=n->next) if(!n->dead && n->parent==parent) count++;
  if(parent && index!=count) return -1;
  Id s=str(text,len); if(!s) return -1;
  Node *n=calloc(1,sizeof(*n)); if(!n) return -1;
  Id view=NULL, inner=NULL; int owned=0;
  Rect tiny={{0,0},{1,1}};
  if(kind==2) {
    view=((Id (*)(Id,Sel,Id))send_msg)(get_class("NSTextField"),selector("wrappingLabelWithString:"),s);
    if(view) ((void (*)(Id,Sel,int))send_msg)(view,selector("setSelectable:"),0);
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
    Id flipped_cls=get_class("LunaFlippedView");
    inner=((Id (*)(Id,Sel,Rect))send_msg)(M0(flipped_cls,"alloc"),selector("initWithFrame:"),tiny);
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
  if((kind!=1 && kind!=4) && !view) { free(n); return -1; }
  n->id=id;n->parent=parent;n->kind=kind;n->view=view;n->inner=inner;n->host=host_view(p);n->next=nodes;nodes=n;
  if(view) { MV1(n->host,"addSubview:",view); if(owned) MV0(view,"release"); }
  return 0;
}
int luna_macos_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if(!n || !n->view || n->kind==6) return -1;
  Id s=str(text,len); if(!s) return -1;
  suppress_change=1;
  if(n->kind==9) MV1(n->inner,"setString:",s);
  else MV1(n->view,(n->kind==3 || n->kind==7 || n->kind==8) ? "setTitle:" : "setStringValue:",s);
  suppress_change=0; return 0;
}
/* op 1 checked, 2 enabled, 3 focus, 4 selection, 5 scroll-to */
int luna_macos_set(int op,int id,int a,int b,const unsigned char *text,int len) {
  (void)text;(void)len;
  Node *n=find(id); if(!n || !n->view) return -1;
  switch(op) {
  case 1:
    if(n->kind!=7 && n->kind!=8) return -1;
    suppress_change=1; MVL(n->view,"setState:",a?1:0); suppress_change=0; return 0;
  case 2:
    if(n->kind==6) return -1;
    if(n->kind==9) { MVL(n->inner,"setEditable:",a?1:0); MVL(n->inner,"setSelectable:",a?1:0); }
    else MVL(n->view,"setEnabled:",a?1:0);
    return 0;
  case 3:
    if(n->kind==2 || n->kind==6) return -1;
    MV1(window,"makeFirstResponder:",n->kind==9 ? n->inner : n->view);
    poll_focus(); return 0;
  case 4: {
    Range r; r.location=(unsigned long)(a<b?a:b); r.length=(unsigned long)(a<b?b-a:a-b);
    if(n->kind==9) { ((void (*)(Id,Sel,Range))send_msg)(n->inner,selector("setSelectedRange:"),r); return 0; }
    if(n->kind==5) {
      Id editor=M0(n->view,"currentEditor");
      if(!editor) { MV1(window,"makeFirstResponder:",n->view); poll_focus(); editor=M0(n->view,"currentEditor"); }
      if(!editor) return -1;
      ((void (*)(Id,Sel,Range))send_msg)(editor,selector("setSelectedRange:"),r); return 0;
    }
    return -1; }
  case 5: {
    if(n->kind!=6) return -1;
    Id clip=M0(n->view,"contentView");
    Point pt={(double)a,(double)b};
    ((void (*)(Id,Sel,Point))send_msg)(clip,selector("scrollToPoint:"),pt);
    MV1(n->view,"reflectScrolledClipView:",clip); return 0; }
  }
  return -1;
}
static int has_removed_ancestor(Node *n) {
  for(Node *a=find(n->parent);a;a=find(a->parent)) if(a->dead && a->view) return 1;
  return 0;
}
static int descendant(Node *n,int id) { while(n) { if(n->id==id) return 1; n=find(n->parent); } return 0; }
int luna_macos_remove(int id) {
  if(!find(id)) return -1;
  for(Node *n=nodes;n;n=n->next) if(!n->dead && descendant(n,id)) n->dead=1;
  Event **e=&head; tail=NULL;
  while(*e) { Event *v=*e; Node *n=NULL; if(v->id) for(Node *x=nodes;x;x=x->next) if(x->id==v->id && x->dead) { n=x; break; }
    if(n) { *e=v->next; free(v->text); free(v); } else { tail=v; e=&v->next; } }
  /* Views inside a removed scroll container go with it; detach the rest first. */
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
    if(!n->dead || !n->view || has_removed_ancestor(n)) continue;
    MV0(n->view,"removeFromSuperview");
  }
  Node **p=&nodes; while(*p) { Node *n=*p; if(n->dead) { *p=n->next; free(n); } else p=&n->next; }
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
  if(code==48) { strcpy(name,"Tab"); swallow=1; }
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
int luna_macos_next(void) {
  Id *mode=(Id *)dlsym(appkit,"NSDefaultRunLoopMode");
  if(!mode || !*mode) return 0;
  while(!closed && !head && !resized) {
    Id date=M0(get_class("NSDate"),"distantFuture");
    Id event=((Id (*)(Id,Sel,unsigned long,Id,Id,int))send_msg)(app,selector("nextEventMatchingMask:untilDate:inMode:dequeue:"),~0UL,date,*mode,1);
    if(event) {
      int swallow=0;
      if(ML0(event,"type")==10) swallow=key_event(event); /* NSEventTypeKeyDown */
      if(!swallow) MV1(app,"sendEvent:",event);
    }
    poll_focus();
    MV0(pool,"drain");
    pool=M0(M0(get_class("NSAutoreleasePool"),"alloc"),"init");
  }
  free(cur.text); memset(&cur,0,sizeof cur);
  if(closed) return 0;
  if(!head) { resized=0; cur.kind=1; return 1; }
  Event *e=head; head=e->next; if(!head) tail=NULL;
  cur=*e; cur.next=NULL; free(e); return cur.kind;
}
int luna_macos_event_id(void) { return cur.id; }
int luna_macos_event_a(void) { return cur.a; }
int luna_macos_event_b(void) { return cur.b; }
int luna_macos_event_text_len(void) { return cur.text ? (int)strlen(cur.text) : 0; }
int luna_macos_event_text_byte(int index) { return (unsigned char)cur.text[index]; }
int luna_macos_scale(void) {
  if(!window) return 100;
  double f=((double (*)(Id,Sel))send_msg)(window,selector("backingScaleFactor"));
  int p=(int)(f*100.0+0.5);
  return p>0?p:100;
}
static int ceil_px(double v) { int i=(int)v; return v>(double)i ? i+1 : i; }
/* Preferred size from AppKit's own cell metrics (CoreText underneath): label 2,
   button 3, input 5, checkbox 7, toggle 8. Returns the width (-1: use the
   fallback); luna_macos_measure_height() the height. */
int luna_macos_measure(int kind,const unsigned char *text,int len,int max_width) {
  if(!window || (kind!=2 && kind!=3 && kind!=5 && kind!=7 && kind!=8)) return -1;
  Id s=str(text,len); if(!s) return -1;
  Id *slot=kind==2?&probe_label:kind==3?&probe_button:kind==7?&probe_check:kind==8?&probe_toggle:&probe_entry;
  if(!*slot) {
    Id view=NULL;
    if(kind==2) view=((Id (*)(Id,Sel,Id))send_msg)(get_class("NSTextField"),selector("wrappingLabelWithString:"),s);
    else if(kind==3 || kind==8) view=((Id (*)(Id,Sel,Id,Id,Sel))send_msg)(get_class("NSButton"),selector("buttonWithTitle:target:action:"),s,NULL,NULL);
    else if(kind==7) view=((Id (*)(Id,Sel,Id,Id,Sel))send_msg)(get_class("NSButton"),selector("checkboxWithTitle:target:action:"),s,NULL,NULL);
    else { Rect f={{0,0},{1,1}}; view=((Id (*)(Id,Sel,Rect))send_msg)(M0(get_class("NSTextField"),"alloc"),selector("initWithFrame:"),f); }
    if(!view) return -1;
    if(kind!=5) M0(view,"retain");
    *slot=view;
  }
  Id view=*slot;
  MV1(view,(kind==3 || kind==7 || kind==8)?"setTitle:":"setStringValue:",s);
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
int luna_macos_width(void) { return viewport_width; }
int luna_macos_height(void) { return viewport_height; }
int luna_macos_frame(int id,int x,int y,int w,int h,int cw,int ch) {
  Node *n=find(id); if(!n || w<0 || h<0) return -1;
  if(n->view) {
    Rect r={{x,y},{w,h}}; ((void (*)(Id,Sel,Rect))send_msg)(n->view,selector("setFrame:"),r);
    if(n->kind==6) { Rect d={{0,0},{cw,ch}}; ((void (*)(Id,Sel,Rect))send_msg)(n->inner,selector("setFrame:"),d); }
  }
  return 0;
}
void luna_macos_close(void) {
  while(nodes) { Node *n=nodes; nodes=n->next; if(n->kind==5 && n->view) MV1(n->view,"setDelegate:",NULL); if(n->kind==9 && n->inner) MV1(n->inner,"setDelegate:",NULL); free(n); }
  while(head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(cur.text); memset(&cur,0,sizeof cur);
  probe_label=probe_button=probe_entry=probe_check=probe_toggle=NULL;
  if(appkit) MV0(get_class("NSEvent"),"stopPeriodicEvents");
  if(target) { Id nc=M0(get_class("NSNotificationCenter"),"defaultCenter"); MV1(nc,"removeObserver:",target); }
  if(window) { MV1(window,"setDelegate:",NULL); MV0(window,"close"); MV0(window,"release"); window=NULL; }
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
void luna_macos_close(void) {}
int luna_macos_scale(void) { return 100; }
int luna_macos_measure(int kind,const unsigned char *text,int len,int max_width) { (void)kind;(void)text;(void)len;(void)max_width;return -1; }
int luna_macos_measure_height(void) { return 0; }
int luna_macos_width(void) { return 0; }
int luna_macos_height(void) { return 0; }
int luna_macos_frame(int id,int x,int y,int w,int h,int cw,int ch) { (void)id;(void)x;(void)y;(void)w;(void)h;(void)cw;(void)ch;return -1; }
#endif
