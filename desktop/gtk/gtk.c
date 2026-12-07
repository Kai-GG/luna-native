/* GTK 3 runtime binding: no GTK headers or development package needed. */
#include <dlfcn.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

typedef void Widget;
typedef struct { int x,y,width,height; } Allocation;
typedef struct Node { int id, parent, kind; Widget *widget; struct Node *next; } Node;
typedef struct Event { int id, kind; char *text; struct Event *next; } Event;
static void *lib;
static Widget *window, *surface;
static Node *nodes;
static Event *head, *tail;
static int closed, suppress_change, last_kind;
static char *last_text;
static int viewport_width=360, viewport_height=240, resized;

static int (*init_check)(int *, char ***);
static Widget *(*window_new)(int), *(*layout_new)(void *,void *), *(*label_new)(const char *), *(*button_new)(const char *), *(*entry_new)(void);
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
static void (*widget_show)(Widget *);
static void (*pref_width)(Widget *,int *,int *), (*pref_height_for_width)(Widget *,int,int *,int *);
static void (*label_wrap)(Widget *,int), (*label_wrap_mode)(Widget *,int), (*label_xalign)(Widget *,float);
static Widget *probe_label, *probe_button, *probe_entry;
static int measured_height, scale_changed;

#define LOAD(var, name) do { *(void **)(&var) = dlsym(lib, name); if (!(var)) goto fail; } while (0)
static Node *find(int id) { for (Node *n=nodes; n; n=n->next) if (n->id==id) return n; return NULL; }
static char *copy_text(const unsigned char *s, int len) {
  if (len < 0 || memchr(s, 0, (size_t)len)) return NULL;
  char *p=malloc((size_t)len+1); if (!p) return NULL;
  memcpy(p,s,(size_t)len); p[len]=0; return p;
}
static void enqueue(int id, int kind, const char *text) {
  Event *e=calloc(1,sizeof(*e));
  if (!e) { closed=1; return; }
  if (text) { e->text=strdup(text); if (!e->text) { free(e); closed=1; return; } }
  e->id=id; e->kind=kind;
  if (tail) tail->next=e; else head=e; tail=e;
}
static void on_click(Widget *w, void *data) {
  (void)w; enqueue((int)(intptr_t)data,1,NULL);
}
static void on_changed(Widget *w, void *data) {
  if (!suppress_change) enqueue((int)(intptr_t)data,2,entry_get(w));
}
static void on_destroy(Widget *w, void *data) { (void)w; (void)data; window=NULL; closed=1; }
static void on_scale(Widget *w, void *param, void *data) { (void)w; (void)param; (void)data; scale_changed=1; resized=1; }
static void on_size(Widget *w, Allocation *a, void *data) {
  (void)w; (void)data;
  if (a->width!=viewport_width || a->height!=viewport_height) {
    viewport_width=a->width; viewport_height=a->height; resized=1;
  }
  layout_size(w,(unsigned)a->width,(unsigned)a->height);
}

int luna_gtk_open(void) {
  if (window || lib) return -1;
  lib=dlopen("libgtk-3.so.0",RTLD_NOW|RTLD_LOCAL); if (!lib) return -1;
  LOAD(init_check,"gtk_init_check"); LOAD(window_new,"gtk_window_new"); LOAD(layout_new,"gtk_layout_new");
  LOAD(label_new,"gtk_label_new"); LOAD(button_new,"gtk_button_new_with_label");
  LOAD(entry_new,"gtk_entry_new"); LOAD(entry_set,"gtk_entry_set_text"); LOAD(entry_get,"gtk_entry_get_text");
  LOAD(container_add,"gtk_container_add"); LOAD(fixed_put,"gtk_layout_put"); LOAD(fixed_move,"gtk_layout_move"); LOAD(size_request,"gtk_widget_set_size_request");
  LOAD(layout_size,"gtk_layout_set_size");
  LOAD(show_all,"gtk_widget_show_all"); LOAD(destroy,"gtk_widget_destroy"); LOAD(label_set,"gtk_label_set_text");
  LOAD(button_set,"gtk_button_set_label"); LOAD(title_set,"gtk_window_set_title"); LOAD(window_size,"gtk_window_set_default_size");
  LOAD(iteration,"gtk_main_iteration_do"); LOAD(signal_connect,"g_signal_connect_data"); LOAD(button_clicked,"gtk_button_clicked");
  LOAD(label_get,"gtk_label_get_text"); LOAD(button_get,"gtk_button_get_label");
  LOAD(get_allocation,"gtk_widget_get_allocation");
  LOAD(scale_factor,"gtk_widget_get_scale_factor"); LOAD(widget_show,"gtk_widget_show"); LOAD(pref_width,"gtk_widget_get_preferred_width");
  LOAD(pref_height_for_width,"gtk_widget_get_preferred_height_for_width");
  LOAD(label_wrap,"gtk_label_set_line_wrap"); LOAD(label_wrap_mode,"gtk_label_set_line_wrap_mode");
  *(void **)(&label_xalign) = dlsym(lib,"gtk_label_set_xalign"); /* GTK 3.16; optional */
  if (!init_check(NULL,NULL)) goto fail;
  window=window_new(0); if (!window) goto fail;
  closed=0; title_set(window,"Luna Native"); window_size(window,360,240);
  surface=layout_new(NULL,NULL); if (!surface) { destroy(window); window=NULL; goto fail; }
  container_add(window,surface);
  signal_connect(surface,"size-allocate",(void (*)(void))on_size,NULL,NULL,0);
  signal_connect(window,"destroy",(void (*)(void))on_destroy,NULL,NULL,0);
  signal_connect(window,"notify::scale-factor",(void (*)(void))on_scale,NULL,NULL,0);
  return 0;
fail:
  dlclose(lib); lib=NULL; return -1;
}

/* Labels wrap at word boundaries (or anywhere for a long word) and align left. */
static void prepare_label(Widget *w) {
  label_wrap(w,1); label_wrap_mode(w,2);
  if (label_xalign) label_xalign(w,0.0f);
}

int luna_gtk_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
  if (!window || id<=0 || index<0 || find(id) || kind<1 || kind>5) return -1;
  Node *p=parent ? find(parent) : NULL;
  if ((parent && (!p || (p->kind!=1 && p->kind!=4))) || (!parent && nodes)) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  Node *n=calloc(1,sizeof(*n)); if (!n) { free(s); return -1; }
  Widget *w = (kind==1 || kind==4) ? NULL : kind==2 ? label_new(s) : kind==3 ? button_new(s) : entry_new();
  if (w && kind==5) entry_set(w,s);
  if (w && kind==2) prepare_label(w);
  free(s); if (!w && kind!=1 && kind!=4) { free(n); return -1; }
  n->id=id; n->parent=parent; n->kind=kind; n->widget=w; n->next=nodes; nodes=n;
  if (w) fixed_put(surface,w,0,0);
  if (kind==3) signal_connect(w,"clicked",(void (*)(void))on_click,(void *)(intptr_t)id,NULL,0);
  if (kind==5) signal_connect(w,"changed",(void (*)(void))on_changed,(void *)(intptr_t)id,NULL,0);
  show_all(window); return 0;
}
int luna_gtk_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if (!n || n->kind==1 || n->kind==4) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  if (n->kind==2) label_set(n->widget,s); else if (n->kind==3) button_set(n->widget,s); else { suppress_change=1; entry_set(n->widget,s); suppress_change=0; }
  free(s); return 0;
}
static int descendant(Node *n,int root) {
  while (n) { if (n->id==root) return 1; n=find(n->parent); } return 0;
}
int luna_gtk_remove(int id) {
  Node *root=find(id); if (!root) return -1;
  /* Mark before unlinking, so parent chains remain available. */
  for (Node *n=nodes; n; n=n->next) if (descendant(n,id)) n->kind=-n->kind;
  /* Discard queued clicks for destroyed widgets, including later ID reuse. */
  Event **event=&head; tail=NULL;
  while (*event) {
    Event *e=*event; Node *n=find(e->id);
    if (n && n->kind<0) { *event=e->next; free(e->text); free(e); }
    else { tail=e; event=&e->next; }
  }
  Node **p=&nodes; while (*p) { Node *n=*p; if (n->kind<0) { *p=n->next; if(n->widget) destroy(n->widget); free(n); } else p=&n->next; }
  return 0;
}
int luna_gtk_next(void) {
  while (!closed && !head && !resized) iteration(1);
  free(last_text); last_text=NULL; last_kind=0;
  if (closed) return 0;
  if (!head) { resized=0; return -1; }
  Event *e=head; int id=e->id; head=e->next; if (!head) tail=NULL;
  last_kind=e->kind; last_text=e->text; free(e); return id;
}
int luna_gtk_event_kind(void) { return last_kind; }
int luna_gtk_event_text_len(void) { return last_text ? (int)strlen(last_text) : 0; }
int luna_gtk_event_text_byte(int index) { return (unsigned char)last_text[index]; }
int luna_gtk_scale(void) { int f=window ? scale_factor(window) : 1; return (f>0 ? f : 1)*100; }
/* Preferred size of a control, from GTK itself (Pango underneath): label 2,
   button 3, input 5. Returns the width; luna_gtk_measure_height() the height. */
int luna_gtk_measure(int kind,const unsigned char *text,int len,int max_width) {
  if (!window || kind<2 || kind>5 || kind==4) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  Widget *w=NULL; int minw=0,natw=0,minh=0,nath=0;
  /* GTK reports size 0 for hidden widgets, so the probes are shown (never parented or mapped). */
  if (kind==2) { if (!probe_label) { probe_label=label_new(""); if (probe_label) { prepare_label(probe_label); widget_show(probe_label); } } w=probe_label; if (w) label_set(w,s); }
  else if (kind==3) { if (!probe_button) { probe_button=button_new(""); if (probe_button) widget_show(probe_button); } w=probe_button; if (w) button_set(w,s); }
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
int luna_gtk_frame(int id,int x,int y,int width,int height) {
  Node *n=find(id); if(!n || width<0 || height<0) return -1;
  if(n->widget) { fixed_move(surface,n->widget,x,y); size_request(n->widget,width,height); }
  return 0;
}
void luna_gtk_close(void) {
  if (window) destroy(window);
  while (nodes) { Node *n=nodes; nodes=n->next; free(n); }
  while (head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(last_text); last_text=NULL;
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
  Node *n=find(id); if (!n || n->kind==1 || n->kind==4) return 0;
  char *s=copy_text(text,len); if (!s) return 0;
  const char *actual=n->kind==2 ? label_get(n->widget) : n->kind==3 ? button_get(n->widget) : entry_get(n->widget);
  int ok=actual && strcmp(actual,s)==0; free(s); return ok;
}
int luna_gtk_test_edit(int id,const unsigned char *text,int len) {
  Node *n=find(id); if (!n || n->kind!=5) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  entry_set(n->widget,s); free(s); return 0;
}
