/* GTK 3 runtime binding: no GTK headers or development package needed.
 *
 * Exports the luna_gtk_* shim ABI described in docs/host-protocol.md. Element
 * kinds: 1 column, 2 label, 3 button, 4 row, 5 input, 6 scroll, 7 checkbox,
 * 8 toggle, 9 textarea. Event kinds: 0 closed, 1 resized, 2 pressed, 3 text,
 * 4 toggled, 5 focus, 6 selection, 7 scrolled, 8 key, 9 composition. */
#include <dlfcn.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

typedef void Widget;
typedef struct { int x,y,width,height; } Allocation;
typedef struct { int type; void *window; signed char send_event; unsigned int time; unsigned int state; unsigned int keyval; } KeyEvent;
typedef struct Node {
  int id, parent, kind;
  Widget *widget;   /* placed in a layout by luna_gtk_frame (scrolled window for scroll/textarea) */
  Widget *inner;    /* scroll: the GtkLayout that holds its children; textarea: the GtkTextView */
  Widget *host;     /* the layout this node's widget lives in */
  int sel_start, sel_end; /* last reported selection, UTF-16 units */
  struct Node *next;
} Node;
typedef struct Event { int kind, id, a, b; char *text; struct Event *next; } Event;

static void *lib, *gdk, *glib;
static Widget *window, *surface;
static Node *nodes;
static Event *head, *tail;
static int closed, suppress_change;
static Event cur; /* the event last returned by luna_gtk_next */
static int viewport_width=360, viewport_height=240, resized;

static int (*init_check)(int *, char ***);
static Widget *(*window_new)(int), *(*layout_new)(void *,void *), *(*label_new)(const char *), *(*button_new)(const char *), *(*entry_new)(void);
static Widget *(*check_new)(const char *), *(*toggle_new)(const char *), *(*textview_new)(void), *(*scrolled_new)(void *,void *);
static void (*entry_set)(Widget *,const char *);
static const char *(*entry_get)(Widget *);
static void (*container_add)(Widget *,Widget *), (*fixed_put)(Widget *,Widget *,int,int), (*fixed_move)(Widget *,Widget *,int,int), (*size_request)(Widget *,int,int);
static void (*layout_size)(Widget *,unsigned,unsigned);
static void (*show_all)(Widget *), (*destroy)(Widget *), (*label_set)(Widget *,const char *), (*button_set)(Widget *,const char *);
static void (*title_set)(Widget *,const char *), (*window_size)(Widget *,int,int);
static int (*iteration)(int);
static unsigned long (*signal_connect)(void *,const char *,void (*)(void),void *,void *,int);
static void (*button_clicked)(Widget *);
static void (*get_allocation)(Widget *,Allocation *);
static const char *(*label_get)(Widget *), *(*button_get)(Widget *);
static int (*scale_factor)(Widget *);
static void (*widget_show)(Widget *), (*widget_sensitive)(Widget *,int), (*grab_focus)(Widget *);
static void (*pref_width)(Widget *,int *,int *), (*pref_height_for_width)(Widget *,int,int *,int *);
static void (*label_wrap)(Widget *,int), (*label_wrap_mode)(Widget *,int), (*label_xalign)(Widget *,float);
static int (*toggle_get)(Widget *);
static void (*toggle_set)(Widget *,int);
static void (*editable_select)(Widget *,int,int), (*editable_position)(Widget *,int);
static int (*editable_bounds)(Widget *,int *,int *);
static Widget *(*tv_buffer)(Widget *);
static void (*tv_wrap)(Widget *,int);
static void (*buf_bounds)(Widget *,void *,void *);
static char *(*buf_get_text)(Widget *,void *,void *,int);
static void (*buf_set_text)(Widget *,const char *,int);
static void (*buf_iter_offset)(Widget *,void *,int);
static int (*buf_sel_bounds)(Widget *,void *,void *);
static void (*buf_select)(Widget *,void *,void *);
static int (*iter_offset)(void *);
static void (*sw_policy)(Widget *,int,int), (*sw_overlay)(Widget *,int), (*sw_shadow)(Widget *,int);
static Widget *(*sw_vadj)(Widget *), *(*sw_hadj)(Widget *);
static double (*adj_get)(Widget *);
static void (*adj_set)(Widget *,double);
static void (*g_free_fn)(void *);
static unsigned int (*keyval_unicode)(unsigned int), (*keyval_lower)(unsigned int);

static Widget *probe_label, *probe_button, *probe_entry, *probe_check, *probe_toggle;
static int measured_height;

#define LOAD(l, var, name) do { *(void **)(&var) = dlsym(l, name); if (!(var)) goto fail; } while (0)
static Node *find(int id) { for (Node *n=nodes; n; n=n->next) if (n->id==id) return n; return NULL; }
static char *copy_text(const unsigned char *s, int len) {
  if (len < 0 || memchr(s, 0, (size_t)len)) return NULL;
  char *p=malloc((size_t)len+1); if (!p) return NULL;
  memcpy(p,s,(size_t)len); p[len]=0; return p;
}
/* GTK counts characters (code points); the protocol counts UTF-16 units. */
static int cp_to_u16(const char *s, int cp) {
  int units=0;
  for (const unsigned char *p=(const unsigned char *)s; *p && cp>0; cp--) {
    int len = *p>=0xF0 ? 4 : *p>=0xE0 ? 3 : *p>=0xC0 ? 2 : 1;
    units += len==4 ? 2 : 1;
    for (int i=0; i<len && *p; i++) p++;
  }
  return units;
}
static int u16_to_cp(const char *s, int u16) {
  int cp=0;
  for (const unsigned char *p=(const unsigned char *)s; *p && u16>0; cp++) {
    int len = *p>=0xF0 ? 4 : *p>=0xE0 ? 3 : *p>=0xC0 ? 2 : 1;
    u16 -= len==4 ? 2 : 1;
    for (int i=0; i<len && *p; i++) p++;
  }
  return cp;
}
static void enqueue(int kind, int id, int a, int b, const char *text) {
  Event *e=calloc(1,sizeof(*e));
  if (!e) { closed=1; return; }
  if (text) { e->text=strdup(text); if (!e->text) { free(e); closed=1; return; } }
  e->kind=kind; e->id=id; e->a=a; e->b=b;
  if (tail) tail->next=e; else head=e; tail=e;
}
#define ID(data) ((int)(intptr_t)(data))
static void on_click(Widget *w, void *data) { (void)w; enqueue(2,ID(data),0,0,NULL); }
static void on_toggled(Widget *w, void *data) { if (!suppress_change) enqueue(4,ID(data),toggle_get(w),0,NULL); }
static void on_changed(Widget *w, void *data) { if (!suppress_change) enqueue(3,ID(data),0,0,entry_get(w)); }
static void on_buffer_changed(Widget *buffer, void *data) {
  if (suppress_change) return;
  char s[128] __attribute__((aligned(16))), e[128] __attribute__((aligned(16)));
  buf_bounds(buffer,s,e);
  char *text=buf_get_text(buffer,s,e,0);
  if (text) { enqueue(3,ID(data),0,0,text); g_free_fn(text); }
}
static void report_selection(Node *n, int s16, int e16) {
  if (n->sel_start==s16 && n->sel_end==e16) return;
  n->sel_start=s16; n->sel_end=e16;
  enqueue(6,n->id,s16,e16,NULL);
}
static void on_entry_selection(Widget *w, void *param, void *data) {
  (void)param; Node *n=find(ID(data)); if (!n) return;
  int s=0,e=0; editable_bounds(w,&s,&e);
  const char *text=entry_get(w);
  report_selection(n,cp_to_u16(text,s),cp_to_u16(text,e));
}
static void on_buffer_mark(Widget *buffer, void *iter, void *mark, void *data) {
  (void)iter; (void)mark; Node *n=find(ID(data)); if (!n) return;
  char s[128] __attribute__((aligned(16))), e[128] __attribute__((aligned(16)));
  buf_sel_bounds(buffer,s,e);
  int so=iter_offset(s), eo=iter_offset(e);
  char a[128] __attribute__((aligned(16))), b[128] __attribute__((aligned(16)));
  buf_bounds(buffer,a,b);
  char *text=buf_get_text(buffer,a,b,0); if (!text) return;
  report_selection(n,cp_to_u16(text,so),cp_to_u16(text,eo));
  g_free_fn(text);
}
static void on_preedit(Widget *w, const char *preedit, void *data) { (void)w; enqueue(9,ID(data),0,0,preedit); }
static int on_focus_in(Widget *w, void *event, void *data) { (void)w; (void)event; enqueue(5,ID(data),1,0,NULL); return 0; }
static int on_focus_out(Widget *w, void *event, void *data) { (void)w; (void)event; enqueue(5,ID(data),0,0,NULL); return 0; }
static void on_vscroll(Widget *adj, void *data) {
  (void)adj; Node *n=find(ID(data)); if (!n) return;
  enqueue(7,n->id,(int)adj_get(sw_hadj(n->widget)),(int)adj_get(sw_vadj(n->widget)),NULL);
}
static void on_destroy(Widget *w, void *data) { (void)w; (void)data; window=NULL; closed=1; }
static void on_scale(Widget *w, void *param, void *data) { (void)w; (void)param; (void)data; resized=1; }
static void on_size(Widget *w, Allocation *a, void *data) {
  (void)w; (void)data;
  if (a->width!=viewport_width || a->height!=viewport_height) {
    viewport_width=a->width; viewport_height=a->height; resized=1;
  }
  layout_size(w,(unsigned)a->width,(unsigned)a->height);
}
/* Shortcut keys: Tab, Escape, Enter, F1..F12 and anything with Ctrl/Alt/Super.
   Tab is swallowed: the core moves focus the same way on every host. */
static int on_key(Widget *w, KeyEvent *k, void *data) {
  (void)w; (void)data;
  unsigned int v=k->keyval, st=k->state;
  int mods=0; char name[16]={0};
  if (st & 1) mods|=1;
  if (st & 4) mods|=2|16;
  if (st & 8) mods|=4;
  if (st & (1u<<26)) mods|=8;
  int swallow=0;
  if (v==0xff09 || v==0xfe20) { strcpy(name,"Tab"); mods|=1*(v==0xfe20); swallow=1; }
  else if (v==0xff1b) strcpy(name,"Escape");
  else if (v==0xff0d || v==0xff8d) strcpy(name,"Enter");
  else if (v>=0xffbe && v<=0xffc9) snprintf(name,sizeof name,"F%u",v-0xffbeu+1u);
  else if (st & (4|8|(1u<<26))) {
    unsigned int u=keyval_unicode(keyval_lower(v));
    if (!u) return 0;
    if (u<0x80) { name[0]=(char)u; }
    else if (u<0x800) { name[0]=(char)(0xC0|(u>>6)); name[1]=(char)(0x80|(u&0x3F)); }
    else if (u<0x10000) { name[0]=(char)(0xE0|(u>>12)); name[1]=(char)(0x80|((u>>6)&0x3F)); name[2]=(char)(0x80|(u&0x3F)); }
    else { name[0]=(char)(0xF0|(u>>18)); name[1]=(char)(0x80|((u>>12)&0x3F)); name[2]=(char)(0x80|((u>>6)&0x3F)); name[3]=(char)(0x80|(u&0x3F)); }
  } else return 0;
  enqueue(8,0,mods,0,name);
  return swallow;
}

int luna_gtk_open(void) {
  if (window || lib) return -1;
  lib=dlopen("libgtk-3.so.0",RTLD_NOW|RTLD_LOCAL); if (!lib) return -1;
  gdk=dlopen("libgdk-3.so.0",RTLD_NOW|RTLD_LOCAL); glib=dlopen("libglib-2.0.so.0",RTLD_NOW|RTLD_LOCAL);
  if (!gdk || !glib) goto fail;
  LOAD(lib,init_check,"gtk_init_check"); LOAD(lib,window_new,"gtk_window_new"); LOAD(lib,layout_new,"gtk_layout_new");
  LOAD(lib,label_new,"gtk_label_new"); LOAD(lib,button_new,"gtk_button_new_with_label");
  LOAD(lib,check_new,"gtk_check_button_new_with_label"); LOAD(lib,toggle_new,"gtk_toggle_button_new_with_label");
  LOAD(lib,textview_new,"gtk_text_view_new"); LOAD(lib,scrolled_new,"gtk_scrolled_window_new");
  LOAD(lib,entry_new,"gtk_entry_new"); LOAD(lib,entry_set,"gtk_entry_set_text"); LOAD(lib,entry_get,"gtk_entry_get_text");
  LOAD(lib,container_add,"gtk_container_add"); LOAD(lib,fixed_put,"gtk_layout_put"); LOAD(lib,fixed_move,"gtk_layout_move"); LOAD(lib,size_request,"gtk_widget_set_size_request");
  LOAD(lib,layout_size,"gtk_layout_set_size");
  LOAD(lib,show_all,"gtk_widget_show_all"); LOAD(lib,destroy,"gtk_widget_destroy"); LOAD(lib,label_set,"gtk_label_set_text");
  LOAD(lib,button_set,"gtk_button_set_label"); LOAD(lib,title_set,"gtk_window_set_title"); LOAD(lib,window_size,"gtk_window_set_default_size");
  LOAD(lib,iteration,"gtk_main_iteration_do"); LOAD(lib,signal_connect,"g_signal_connect_data"); LOAD(lib,button_clicked,"gtk_button_clicked");
  LOAD(lib,label_get,"gtk_label_get_text"); LOAD(lib,button_get,"gtk_button_get_label");
  LOAD(lib,get_allocation,"gtk_widget_get_allocation");
  LOAD(lib,scale_factor,"gtk_widget_get_scale_factor"); LOAD(lib,widget_show,"gtk_widget_show");
  LOAD(lib,widget_sensitive,"gtk_widget_set_sensitive"); LOAD(lib,grab_focus,"gtk_widget_grab_focus");
  LOAD(lib,pref_width,"gtk_widget_get_preferred_width");
  LOAD(lib,pref_height_for_width,"gtk_widget_get_preferred_height_for_width");
  LOAD(lib,label_wrap,"gtk_label_set_line_wrap"); LOAD(lib,label_wrap_mode,"gtk_label_set_line_wrap_mode");
  *(void **)(&label_xalign) = dlsym(lib,"gtk_label_set_xalign"); /* GTK 3.16; optional */
  LOAD(lib,toggle_get,"gtk_toggle_button_get_active"); LOAD(lib,toggle_set,"gtk_toggle_button_set_active");
  LOAD(lib,editable_select,"gtk_editable_select_region"); LOAD(lib,editable_position,"gtk_editable_set_position"); LOAD(lib,editable_bounds,"gtk_editable_get_selection_bounds");
  LOAD(lib,tv_buffer,"gtk_text_view_get_buffer"); LOAD(lib,tv_wrap,"gtk_text_view_set_wrap_mode");
  LOAD(lib,buf_bounds,"gtk_text_buffer_get_bounds"); LOAD(lib,buf_get_text,"gtk_text_buffer_get_text");
  LOAD(lib,buf_set_text,"gtk_text_buffer_set_text"); LOAD(lib,buf_iter_offset,"gtk_text_buffer_get_iter_at_offset");
  LOAD(lib,buf_sel_bounds,"gtk_text_buffer_get_selection_bounds"); LOAD(lib,buf_select,"gtk_text_buffer_select_range");
  LOAD(lib,iter_offset,"gtk_text_iter_get_offset");
  LOAD(lib,sw_policy,"gtk_scrolled_window_set_policy"); LOAD(lib,sw_overlay,"gtk_scrolled_window_set_overlay_scrolling");
  LOAD(lib,sw_shadow,"gtk_scrolled_window_set_shadow_type");
  LOAD(lib,sw_vadj,"gtk_scrolled_window_get_vadjustment"); LOAD(lib,sw_hadj,"gtk_scrolled_window_get_hadjustment");
  LOAD(lib,adj_get,"gtk_adjustment_get_value"); LOAD(lib,adj_set,"gtk_adjustment_set_value");
  LOAD(glib,g_free_fn,"g_free");
  LOAD(gdk,keyval_unicode,"gdk_keyval_to_unicode"); LOAD(gdk,keyval_lower,"gdk_keyval_to_lower");
  if (!init_check(NULL,NULL)) goto fail;
  window=window_new(0); if (!window) goto fail;
  closed=0; title_set(window,"Luna Native"); window_size(window,360,240);
  surface=layout_new(NULL,NULL); if (!surface) { destroy(window); window=NULL; goto fail; }
  container_add(window,surface);
  signal_connect(surface,"size-allocate",(void (*)(void))on_size,NULL,NULL,0);
  signal_connect(window,"destroy",(void (*)(void))on_destroy,NULL,NULL,0);
  signal_connect(window,"notify::scale-factor",(void (*)(void))on_scale,NULL,NULL,0);
  signal_connect(window,"key-press-event",(void (*)(void))on_key,NULL,NULL,0);
  return 0;
fail:
  dlclose(lib); lib=NULL; return -1;
}

/* Labels wrap at word boundaries (or anywhere for a long word) and align left. */
static void prepare_label(Widget *w) {
  label_wrap(w,1); label_wrap_mode(w,2);
  if (label_xalign) label_xalign(w,0.0f);
}
static void on_focus(Widget *w, int id) {
  signal_connect(w,"focus-in-event",(void (*)(void))on_focus_in,(void *)(intptr_t)id,NULL,0);
  signal_connect(w,"focus-out-event",(void (*)(void))on_focus_out,(void *)(intptr_t)id,NULL,0);
}
/* The layout that hosts children of `p`: the nearest scroll container's, else the window's. */
static Widget *host_layout(Node *p) {
  while (p) { if (p->kind==6) return p->inner; p=find(p->parent); }
  return surface;
}

int luna_gtk_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
  if (!window || id<=0 || index<0 || find(id) || kind<1 || kind>9) return -1;
  Node *p=parent ? find(parent) : NULL;
  if ((parent && (!p || (p->kind!=1 && p->kind!=4 && p->kind!=6))) || (!parent && nodes)) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  Node *n=calloc(1,sizeof(*n)); if (!n) { free(s); return -1; }
  Widget *w=NULL, *inner=NULL;
  void *data=(void *)(intptr_t)id;
  switch (kind) {
  case 2: w=label_new(s); if (w) prepare_label(w); break;
  case 3: w=button_new(s); if (w) { signal_connect(w,"clicked",(void (*)(void))on_click,data,NULL,0); on_focus(w,id); } break;
  case 5:
    w=entry_new();
    if (w) {
      entry_set(w,s);
      signal_connect(w,"changed",(void (*)(void))on_changed,data,NULL,0);
      signal_connect(w,"notify::cursor-position",(void (*)(void))on_entry_selection,data,NULL,0);
      signal_connect(w,"notify::selection-bound",(void (*)(void))on_entry_selection,data,NULL,0);
      signal_connect(w,"preedit-changed",(void (*)(void))on_preedit,data,NULL,0);
      on_focus(w,id);
    }
    break;
  case 6:
    w=scrolled_new(NULL,NULL); inner=layout_new(NULL,NULL);
    if (w && inner) {
      sw_policy(w,2,0); sw_overlay(w,1); container_add(w,inner);
      signal_connect(sw_vadj(w),"value-changed",(void (*)(void))on_vscroll,data,NULL,0);
      signal_connect(sw_hadj(w),"value-changed",(void (*)(void))on_vscroll,data,NULL,0);
    }
    break;
  case 7: case 8:
    w=kind==7 ? check_new(s) : toggle_new(s);
    if (w) { signal_connect(w,"toggled",(void (*)(void))on_toggled,data,NULL,0); on_focus(w,id); }
    break;
  case 9:
    w=scrolled_new(NULL,NULL); inner=textview_new();
    if (w && inner) {
      sw_policy(w,2,0); sw_shadow(w,1); sw_overlay(w,1); tv_wrap(inner,3);
      container_add(w,inner);
      Widget *buf=tv_buffer(inner);
      buf_set_text(buf,s,-1);
      signal_connect(buf,"changed",(void (*)(void))on_buffer_changed,data,NULL,0);
      signal_connect(buf,"mark-set",(void (*)(void))on_buffer_mark,data,NULL,0);
      signal_connect(inner,"preedit-changed",(void (*)(void))on_preedit,data,NULL,0);
      on_focus(inner,id);
    }
    break;
  default: break; /* containers have no widget (scroll excepted, above) */
  }
  free(s);
  if (!w && kind!=1 && kind!=4) { free(n); return -1; }
  n->id=id; n->parent=parent; n->kind=kind; n->widget=w; n->inner=inner; n->host=host_layout(p); n->next=nodes; nodes=n;
  if (w) { fixed_put(n->host,w,0,0); widget_show(w); if (inner) show_all(w); }
  show_all(window); return 0;
}
int luna_gtk_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if (!n || n->kind==1 || n->kind==4 || n->kind==6) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  suppress_change=1;
  if (n->kind==2) label_set(n->widget,s);
  else if (n->kind==3 || n->kind==7 || n->kind==8) button_set(n->widget,s);
  else if (n->kind==5) entry_set(n->widget,s);
  else buf_set_text(tv_buffer(n->inner),s,-1);
  suppress_change=0;
  free(s); return 0;
}
/* op 1 checked, 2 enabled, 3 focus, 4 selection, 5 scroll-to */
int luna_gtk_set(int op,int id,int a,int b,const unsigned char *text,int len) {
  (void)text; (void)len;
  Node *n=find(id); if (!n) return -1;
  switch (op) {
  case 1:
    if (n->kind!=7 && n->kind!=8) return -1;
    suppress_change=1; toggle_set(n->widget,a!=0); suppress_change=0; return 0;
  case 2:
    if (!n->widget || n->kind==6) return -1;
    widget_sensitive(n->widget,a!=0); return 0;
  case 3:
    if (n->kind==2 || n->kind==1 || n->kind==4 || n->kind==6) return -1;
    grab_focus(n->kind==9 ? n->inner : n->widget); return 0;
  case 4:
    if (n->kind==5) {
      const char *t=entry_get(n->widget);
      int s=u16_to_cp(t,a), e=u16_to_cp(t,b);
      if (s==e) editable_position(n->widget,s); else editable_select(n->widget,s,e);
      return 0;
    }
    if (n->kind==9) {
      Widget *buf=tv_buffer(n->inner);
      char x[128] __attribute__((aligned(16))), y[128] __attribute__((aligned(16))), z[128] __attribute__((aligned(16)));
      buf_bounds(buf,x,z);
      char *t=buf_get_text(buf,x,z,0); if (!t) return -1;
      int s=u16_to_cp(t,a), e=u16_to_cp(t,b);
      g_free_fn(t);
      buf_iter_offset(buf,x,s); buf_iter_offset(buf,y,e);
      buf_select(buf,y,x); /* insert mark at the end, selection bound at the start */
      return 0;
    }
    return -1;
  case 5:
    if (n->kind!=6) return -1;
    adj_set(sw_hadj(n->widget),(double)a); adj_set(sw_vadj(n->widget),(double)b); return 0;
  }
  return -1;
}
static int descendant(Node *n,int root) {
  while (n) { if (n->id==root) return 1; n=find(n->parent); } return 0;
}
int luna_gtk_remove(int id) {
  Node *root=find(id); if (!root) return -1;
  /* Mark before unlinking, so parent chains remain available. */
  for (Node *n=nodes; n; n=n->next) if (descendant(n,id)) n->kind=-n->kind;
  /* Discard queued events for destroyed widgets, including later ID reuse. */
  Event **event=&head; tail=NULL;
  while (*event) {
    Event *e=*event; Node *n=e->id ? find(e->id) : NULL;
    if (n && n->kind<0) { *event=e->next; free(e->text); free(e); }
    else { tail=e; event=&e->next; }
  }
  /* Destroy widgets whose ancestors are not also going: children inside a
     scroll container or textarea are destroyed with it. Do this while the
     chains are still linked. */
  for (Node *n=nodes; n; n=n->next) {
    if (n->kind>=0 || !n->widget) continue;
    int covered=0;
    for (Node *a=find(n->parent); a; a=find(a->parent)) if (a->kind<0 && a->widget) { covered=1; break; }
    if (!covered) destroy(n->widget);
  }
  Node **p=&nodes;
  while (*p) {
    Node *n=*p;
    if (n->kind<0) { *p=n->next; free(n); } else p=&n->next;
  }
  return 0;
}
int luna_gtk_next(void) {
  while (!closed && !head && !resized) iteration(1);
  free(cur.text); memset(&cur,0,sizeof cur);
  if (closed) return 0;
  if (!head) { resized=0; cur.kind=1; return 1; }
  Event *e=head; head=e->next; if (!head) tail=NULL;
  cur=*e; cur.next=NULL; free(e); return cur.kind;
}
int luna_gtk_event_id(void) { return cur.id; }
int luna_gtk_event_a(void) { return cur.a; }
int luna_gtk_event_b(void) { return cur.b; }
int luna_gtk_event_text_len(void) { return cur.text ? (int)strlen(cur.text) : 0; }
int luna_gtk_event_text_byte(int index) { return (unsigned char)cur.text[index]; }
int luna_gtk_scale(void) { int f=window ? scale_factor(window) : 1; return (f>0 ? f : 1)*100; }
/* Preferred size of a control, from GTK itself (Pango underneath): label 2,
   button 3, input 5, checkbox 7, toggle 8. Returns the width (-1: no
   measurement, use the fallback); luna_gtk_measure_height() the height. */
int luna_gtk_measure(int kind,const unsigned char *text,int len,int max_width) {
  if (!window || (kind!=2 && kind!=3 && kind!=5 && kind!=7 && kind!=8)) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  Widget *w=NULL; int minw=0,natw=0,minh=0,nath=0;
  /* GTK reports size 0 for hidden widgets, so the probes are shown (never parented or mapped). */
  if (kind==2) { if (!probe_label) { probe_label=label_new(""); if (probe_label) { prepare_label(probe_label); widget_show(probe_label); } } w=probe_label; if (w) label_set(w,s); }
  else if (kind==3) { if (!probe_button) { probe_button=button_new(""); if (probe_button) widget_show(probe_button); } w=probe_button; if (w) button_set(w,s); }
  else if (kind==7) { if (!probe_check) { probe_check=check_new(""); if (probe_check) widget_show(probe_check); } w=probe_check; if (w) button_set(w,s); }
  else if (kind==8) { if (!probe_toggle) { probe_toggle=toggle_new(""); if (probe_toggle) widget_show(probe_toggle); } w=probe_toggle; if (w) button_set(w,s); }
  else { if (!probe_entry) { probe_entry=entry_new(); if (probe_entry) widget_show(probe_entry); } w=probe_entry; if (w) entry_set(w,s); }
  free(s); if (!w) return -1;
  pref_width(w,&minw,&natw);
  int width=natw;
  if (kind==2 && max_width>0 && natw>max_width) width = max_width<minw ? minw : max_width;
  pref_height_for_width(w,width,&minh,&nath);
  measured_height=nath; return width;
}
int luna_gtk_measure_height(void) { return measured_height; }
int luna_gtk_width(void) { return viewport_width; }
int luna_gtk_height(void) { return viewport_height; }
/* Frames are logical pixels; a scroll container also gets the extent of its content. */
int luna_gtk_frame(int id,int x,int y,int width,int height,int content_width,int content_height) {
  Node *n=find(id); if(!n || width<0 || height<0) return -1;
  if(n->widget) {
    fixed_move(n->host,n->widget,x,y); size_request(n->widget,width,height);
    if (n->kind==6) layout_size(n->inner,(unsigned)content_width,(unsigned)content_height);
  }
  return 0;
}
void luna_gtk_close(void) {
  if (window) destroy(window);
  while (nodes) { Node *n=nodes; nodes=n->next; free(n); }
  while (head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(cur.text); memset(&cur,0,sizeof cur);
  probe_label=probe_button=probe_entry=probe_check=probe_toggle=NULL;
  /* GTK retains global callbacks and types; keep its library loaded for process life. */
}
int luna_gtk_test_click(int id) { Node *n=find(id); if (!n || n->kind!=3) return -1; button_clicked(n->widget); return 0; }
void luna_gtk_test_close_window(void) { if(window) destroy(window); }
int luna_gtk_test_pending(void) { int count=0; for (Event *e=head; e; e=e->next) count++; return count; }
int luna_gtk_test_frame(int id,int x,int y,int width,int height) {
  Node *n=find(id); if(!n || !n->widget) return 0;
  Allocation a; get_allocation(n->widget,&a);
  if(a.x!=x || a.y!=y || a.width!=width || a.height!=height) {
    fprintf(stderr,"frame %d: got %d,%d %dx%d expected %d,%d %dx%d\n",id,a.x,a.y,a.width,a.height,x,y,width,height);
    return 0;
  }
  return 1;
}
int luna_gtk_test_text_is(int id,const unsigned char *text,int len) {
  Node *n=find(id); if (!n || n->kind==1 || n->kind==4 || n->kind==6) return 0;
  char *s=copy_text(text,len); if (!s) return 0;
  const char *actual=n->kind==2 ? label_get(n->widget) : (n->kind==3 || n->kind==7 || n->kind==8) ? button_get(n->widget) : entry_get(n->widget);
  int ok=actual && strcmp(actual,s)==0; free(s); return ok;
}
int luna_gtk_test_edit(int id,const unsigned char *text,int len) {
  Node *n=find(id); if (!n || n->kind!=5) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  entry_set(n->widget,s); free(s); return 0;
}
/* Flip a checkbox or toggle as a click would (emits "toggled"). */
int luna_gtk_test_toggle(int id) { Node *n=find(id); if (!n || (n->kind!=7 && n->kind!=8)) return -1; toggle_set(n->widget,!toggle_get(n->widget)); return 0; }
int luna_gtk_test_checked(int id) { Node *n=find(id); if (!n || (n->kind!=7 && n->kind!=8)) return -1; return toggle_get(n->widget); }
