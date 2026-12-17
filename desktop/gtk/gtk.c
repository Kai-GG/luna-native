/* GTK 3 runtime binding: no GTK headers or development package needed.
 *
 * Exports the luna_gtk_* shim ABI (protocol v5) described in docs/host-protocol.md.
 * Element kinds: 1 column, 2 label, 3 button, 4 row, 5 input, 6 scroll,
 * 7 checkbox, 8 toggle, 9 textarea.
 * Event kinds: 0 closed, 1 resized (id=win), 2 pressed, 3 text, 4 toggled,
 * 5 focus, 6 selection, 7 scrolled, 8 key, 9 composition, 10 close-requested,
 * 11 activated, 12 theme-changed, 13 menu-selected, 14 clipboard-read,
 * 15 dialog-result. */
#include <dlfcn.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <ctype.h>
#include <pthread.h>
#include <unistd.h>
#include <time.h>

typedef void Widget;
typedef struct { int x,y,width,height; } Allocation;
typedef struct { int type; void *window; signed char send_event; unsigned int time; unsigned int state; unsigned int keyval; } KeyEvent;
typedef struct Win {
  int id;
  Widget *window;
  Widget *box;
  Widget *menubar;
  Widget *surface;
  int width, height, resized;
  struct Win *next;
} Win;
typedef struct Node {
  int id, parent, kind, win_id, cursor;
  Widget *widget;   /* placed in a layout by luna_gtk_frame (scrolled window for scroll/textarea) */
  Widget *inner;    /* scroll: the GtkLayout that holds its children; textarea: the GtkTextView */
  Widget *host;     /* the layout this node's widget lives in */
  Widget *deco;     /* column/row: an empty box that paints the container's background and border */
  void *provider;   /* this node's own GtkCssProvider (visual style), created on first use */
  int sel_start, sel_end; /* last reported selection, UTF-16 units */
  struct Node *next;
} Node;
typedef struct Event { int kind, id, a, b; char *text; struct Event *next; } Event;

static void *lib, *gdk, *glib, *gobj, *pixbuf_lib, *pango_lib;
static Win *wins;
static Node *nodes;
static Event *head, *tail;
static int closed, suppress_change, last_dark;
static unsigned long theme_sig1, theme_sig2;
static Event cur; /* the event last returned by luna_gtk_next */

static int (*init_check)(int *, char ***);
static Widget *(*window_new)(int), *(*box_new)(int,int), *(*layout_new)(void *,void *);
static Widget *(*label_new)(const char *), *(*button_new)(const char *), *(*entry_new)(void);
static Widget *(*check_new)(const char *), *(*toggle_new)(const char *), *(*textview_new)(void), *(*scrolled_new)(void *,void *);
static void (*box_pack_start)(Widget *,Widget *,int,int,unsigned), (*box_pack_end)(Widget *,Widget *,int,int,unsigned);
static void (*entry_set)(Widget *,const char *);
static const char *(*entry_get)(Widget *);
static void (*container_add)(Widget *,Widget *), (*fixed_put)(Widget *,Widget *,int,int), (*fixed_move)(Widget *,Widget *,int,int), (*size_request)(Widget *,int,int);
static void (*layout_size)(Widget *,unsigned,unsigned);
static void (*show_all)(Widget *), (*destroy)(Widget *), (*label_set)(Widget *,const char *), (*button_set)(Widget *,const char *);
static void (*title_set)(Widget *,const char *), (*window_size)(Widget *,int,int), (*window_resize)(Widget *,int,int);
static const char *(*title_get)(Widget *);
static int (*window_is_active)(Widget *);
static void (*window_set_icon)(Widget *,void *);
static void *(*window_get_icon)(Widget *);
static unsigned long (*signal_connect)(void *,const char *,void (*)(void),void *,void *,int);
static void (*signal_disconnect)(void *,unsigned long);
static void (*button_clicked)(Widget *);
static void (*get_allocation)(Widget *,Allocation *);
static const char *(*label_get)(Widget *), *(*button_get)(Widget *);
static int (*scale_factor)(Widget *);
static void (*widget_show)(Widget *), (*widget_sensitive)(Widget *,int), (*grab_focus)(Widget *);
static void *(*widget_get_window)(Widget *);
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
static void (*g_object_get_fn)(void *,const char *,...);
static void (*g_object_set_fn)(void *,const char *,...);
static void (*g_object_unref_fn)(void *);
static unsigned int (*keyval_unicode)(unsigned int), (*keyval_lower)(unsigned int);
static void *(*gdk_atom_intern_fn)(const char *,int);
static void *(*gdk_display_default)(void);
static void *(*gdk_cursor_from_name)(void *,const char *);
static void (*gdk_window_set_cursor_fn)(void *,void *);
static void *(*clipboard_get)(void *);
static void (*clipboard_set_text)(void *,const char *,int);
static char *(*clipboard_wait_text)(void *);
static Widget *(*menubar_new)(void), *(*menu_new)(void), *(*menuitem_new)(const char *), *(*sep_menuitem_new)(void);
static void (*menuitem_submenu)(Widget *,Widget *), (*menushell_append)(Widget *,Widget *);
static Widget *(*msg_dialog_new)(Widget *,int,int,int,const char *,...);
static Widget *(*file_dialog_new)(const char *,Widget *,int,const char *,...);
static void (*file_chooser_set_name)(Widget *,const char *);
static char *(*file_chooser_filename)(Widget *);
static int (*dialog_run)(Widget *);
static void *(*settings_default)(void);
static void *(*pixbuf_new)(int,int,int,int,int);
static unsigned char *(*pixbuf_pixels)(void *);
static int (*pixbuf_rowstride)(void *);

static void *(*css_provider_new)(void);
static int (*css_provider_load)(void *,const char *,long,void **);
static void *(*widget_style_context)(Widget *);
static void (*style_add_provider)(void *,void *,unsigned), (*style_add_class)(void *,const char *), (*style_remove_class)(void *,const char *);
static void (*widget_opacity)(Widget *,double);
static double (*widget_get_opacity)(Widget *);
static void (*label_justify)(Widget *,int), (*entry_alignment)(Widget *,float), (*tv_justify)(Widget *,int);
static Widget *(*bin_child)(Widget *);
static void (*style_get_color)(void *,int,void *);
static void (*style_get_font)(void *,int,void *,...);
static int (*pango_size_fn)(void *), (*pango_abs_fn)(void *);
static void (*pango_fd_free)(void *);
static Widget *probe_label, *probe_button, *probe_entry, *probe_check, *probe_toggle;
/* The font set by shim op 19 for the next luna_gtk_measure calls (size*100, weight, family). */
static int mfont_size, mfont_weight;
static char mfont_family[128];
static void *(*widget_pango_layout)(Widget *,const char *);
static void *(*pfd_new)(void), (*pfd_set_family)(void *,const char *), (*pfd_set_weight)(void *,int), (*pfd_set_abs_size)(void *,double);
static void (*playout_set_font)(void *,void *), (*playout_set_width)(void *,int), (*playout_set_wrap)(void *,int), (*playout_pixel_size)(void *,int *,int *);
static int measured_height;

static const char *cursor_names[8] = {
  "default", "pointer", "text", "wait",
  "crosshair", "not-allowed", "ew-resize", "ns-resize"
};

#define LOAD(l, var, name) do { *(void **)(&var) = dlsym(l, name); if (!(var)) goto fail; } while (0)
static Win *find_win(int id) { for (Win *w=wins; w; w=w->next) if (w->id==id) return w; return NULL; }
static Node *find(int id) { for (Node *n=nodes; n; n=n->next) if (n->id==id) return n; return NULL; }
static char *copy_text(const unsigned char *s, int len) {
  if (len < 0 || memchr(s, 0, (size_t)len)) return NULL;
  char *p=malloc((size_t)len+1); if (!p) return NULL;
  if (len > 0) memcpy(p,s,(size_t)len);
  p[len]=0; return p;
}
static int has_dark_word(const char *s) {
  if (!s) return 0;
  for (const char *p=s; *p; p++) {
    if (tolower((unsigned char)p[0])=='d' && tolower((unsigned char)p[1])=='a' &&
        tolower((unsigned char)p[2])=='r' && tolower((unsigned char)p[3])=='k') return 1;
  }
  return 0;
}
static int detect_dark_theme(void) {
  const char *env=getenv("GTK_THEME");
  if (env && *env) return has_dark_word(env);
  if (!settings_default || !g_object_get_fn) return 0;
  void *st=settings_default(); if (!st) return 0;
  int prefer=0; char *name=NULL;
  g_object_get_fn(st,"gtk-application-prefer-dark-theme",&prefer,"gtk-theme-name",&name,NULL);
  int dark = prefer ? 1 : has_dark_word(name);
  if (name) g_free_fn(name);
  return dark;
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
static void on_menu_activate(Widget *w, void *data) { (void)w; enqueue(13,ID(data),0,0,NULL); }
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
static int on_delete_event(Widget *w, void *event, void *data) {
  (void)w; (void)event;
  enqueue(10,ID(data),0,0,NULL);
  return 1; /* defer destruction to core */
}
static void on_destroy(Widget *w, void *data) {
  (void)w;
  int wid=ID(data);
  Win *win=find_win(wid);
  if (win) win->window=NULL;
  if (wid==0) closed=1;
}
static void on_scale(Widget *w, void *param, void *data) {
  (void)w; (void)param;
  Win *win=find_win(ID(data));
  if (win) win->resized=1;
}
static void on_active(Widget *w, void *param, void *data) {
  (void)param;
  enqueue(11,ID(data),window_is_active(w) ? 1 : 0,0,NULL);
}
static void on_theme_notify(void *st, void *param, void *data) {
  (void)st; (void)param; (void)data;
  int d=detect_dark_theme();
  if (d!=last_dark) { last_dark=d; enqueue(12,0,d,0,NULL); }
}
static void on_size(Widget *w, Allocation *a, void *data) {
  Win *win=find_win(ID(data)); if (!win) return;
  if (a->width!=win->width || a->height!=win->height) {
    win->width=a->width; win->height=a->height; win->resized=1;
  }
  layout_size(w,(unsigned)a->width,(unsigned)a->height);
}
static void apply_cursor_node(Node *n) {
  Widget *w = n->kind==9 ? n->inner : n->widget;
  if (!w) {
    if (n->parent<=0) { Win *win=find_win(n->win_id); w=win ? win->surface : NULL; }
    else return;
  }
  if (!w) return;
  void *gw=widget_get_window(w);
  if (!gw) return;
  if (n->cursor<=0 || n->cursor>7) {
    gdk_window_set_cursor_fn(gw,NULL);
  } else {
    void *disp=gdk_display_default();
    void *c=disp ? gdk_cursor_from_name(disp,cursor_names[n->cursor]) : NULL;
    gdk_window_set_cursor_fn(gw,c);
    if (c) g_object_unref_fn(c);
  }
}
static void on_realize_cursor(Widget *w, void *data) {
  (void)w; Node *n=find(ID(data)); if (n && n->cursor>0) apply_cursor_node(n);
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

static Win *open_win(int id, const char *title, int w, int h) {
  if (find_win(id)) return NULL;
  int ww = w>0 ? w : 360, wh = h>0 ? h : 240;
  Widget *win=window_new(0); if (!win) return NULL;
  Widget *box=box_new(1,0);
  Widget *surf=layout_new(NULL,NULL);
  if (!box || !surf) { destroy(win); return NULL; }
  Win *entry=calloc(1,sizeof(*entry));
  if (!entry) { destroy(win); return NULL; }
  entry->id=id; entry->window=win; entry->box=box; entry->surface=surf;
  entry->width=ww; entry->height=wh; entry->next=wins; wins=entry;
  title_set(win,title);
  window_size(win,ww,wh);
  box_pack_end(box,surf,1,1,0);
  container_add(win,box);
  void *data=(void *)(intptr_t)id;
  signal_connect(surf,"size-allocate",(void (*)(void))on_size,data,NULL,0);
  signal_connect(win,"delete-event",(void (*)(void))on_delete_event,data,NULL,0);
  signal_connect(win,"destroy",(void (*)(void))on_destroy,data,NULL,0);
  signal_connect(win,"notify::scale-factor",(void (*)(void))on_scale,data,NULL,0);
  signal_connect(win,"notify::is-active",(void (*)(void))on_active,data,NULL,0);
  signal_connect(win,"key-press-event",(void (*)(void))on_key,data,NULL,0);
  return entry;
}

int luna_gtk_open(void) {
  if (wins) return -1;
  if (!lib) {
    lib=dlopen("libgtk-3.so.0",RTLD_NOW|RTLD_LOCAL); if (!lib) return -1;
    gdk=dlopen("libgdk-3.so.0",RTLD_NOW|RTLD_LOCAL);
    glib=dlopen("libglib-2.0.so.0",RTLD_NOW|RTLD_LOCAL);
    gobj=dlopen("libgobject-2.0.so.0",RTLD_NOW|RTLD_LOCAL);
    pixbuf_lib=dlopen("libgdk_pixbuf-2.0.so.0",RTLD_NOW|RTLD_LOCAL);
    if (!gdk || !glib || !gobj || !pixbuf_lib) goto fail;
    LOAD(lib,init_check,"gtk_init_check"); LOAD(lib,window_new,"gtk_window_new");
    LOAD(lib,box_new,"gtk_box_new"); LOAD(lib,box_pack_start,"gtk_box_pack_start"); LOAD(lib,box_pack_end,"gtk_box_pack_end");
    LOAD(lib,layout_new,"gtk_layout_new");
    LOAD(lib,label_new,"gtk_label_new"); LOAD(lib,button_new,"gtk_button_new_with_label");
    LOAD(lib,check_new,"gtk_check_button_new_with_label"); LOAD(lib,toggle_new,"gtk_toggle_button_new_with_label");
    LOAD(lib,textview_new,"gtk_text_view_new"); LOAD(lib,scrolled_new,"gtk_scrolled_window_new");
    LOAD(lib,entry_new,"gtk_entry_new"); LOAD(lib,entry_set,"gtk_entry_set_text"); LOAD(lib,entry_get,"gtk_entry_get_text");
    LOAD(lib,container_add,"gtk_container_add"); LOAD(lib,fixed_put,"gtk_layout_put"); LOAD(lib,fixed_move,"gtk_layout_move"); LOAD(lib,size_request,"gtk_widget_set_size_request");
    LOAD(lib,layout_size,"gtk_layout_set_size");
    LOAD(lib,show_all,"gtk_widget_show_all"); LOAD(lib,destroy,"gtk_widget_destroy"); LOAD(lib,label_set,"gtk_label_set_text");
    LOAD(lib,button_set,"gtk_button_set_label"); LOAD(lib,title_set,"gtk_window_set_title"); LOAD(lib,title_get,"gtk_window_get_title");
    LOAD(lib,window_size,"gtk_window_set_default_size"); LOAD(lib,window_resize,"gtk_window_resize"); LOAD(lib,window_is_active,"gtk_window_is_active");
    LOAD(lib,window_set_icon,"gtk_window_set_icon"); LOAD(lib,window_get_icon,"gtk_window_get_icon");
    LOAD(gobj,signal_connect,"g_signal_connect_data"); LOAD(gobj,signal_disconnect,"g_signal_handler_disconnect");
    LOAD(lib,button_clicked,"gtk_button_clicked");
    LOAD(lib,label_get,"gtk_label_get_text"); LOAD(lib,button_get,"gtk_button_get_label");
    LOAD(lib,get_allocation,"gtk_widget_get_allocation");
    LOAD(lib,scale_factor,"gtk_widget_get_scale_factor"); LOAD(lib,widget_show,"gtk_widget_show");
    LOAD(lib,widget_sensitive,"gtk_widget_set_sensitive"); LOAD(lib,grab_focus,"gtk_widget_grab_focus");
    LOAD(lib,widget_get_window,"gtk_widget_get_window");
    LOAD(lib,pref_width,"gtk_widget_get_preferred_width");
    LOAD(lib,pref_height_for_width,"gtk_widget_get_preferred_height_for_width");
    LOAD(lib,label_wrap,"gtk_label_set_line_wrap"); LOAD(lib,label_wrap_mode,"gtk_label_set_line_wrap_mode");
    *(void **)(&label_xalign) = dlsym(lib,"gtk_label_set_xalign");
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
    LOAD(gobj,g_object_get_fn,"g_object_get"); LOAD(gobj,g_object_set_fn,"g_object_set"); LOAD(gobj,g_object_unref_fn,"g_object_unref");
    LOAD(gdk,keyval_unicode,"gdk_keyval_to_unicode"); LOAD(gdk,keyval_lower,"gdk_keyval_to_lower");
    LOAD(gdk,gdk_atom_intern_fn,"gdk_atom_intern"); LOAD(gdk,gdk_display_default,"gdk_display_get_default");
    LOAD(gdk,gdk_cursor_from_name,"gdk_cursor_new_from_name"); LOAD(gdk,gdk_window_set_cursor_fn,"gdk_window_set_cursor");
    LOAD(lib,clipboard_get,"gtk_clipboard_get"); LOAD(lib,clipboard_set_text,"gtk_clipboard_set_text"); LOAD(lib,clipboard_wait_text,"gtk_clipboard_wait_for_text");
    LOAD(lib,menubar_new,"gtk_menu_bar_new"); LOAD(lib,menu_new,"gtk_menu_new");
    LOAD(lib,menuitem_new,"gtk_menu_item_new_with_label"); LOAD(lib,sep_menuitem_new,"gtk_separator_menu_item_new");
    LOAD(lib,menuitem_submenu,"gtk_menu_item_set_submenu"); LOAD(lib,menushell_append,"gtk_menu_shell_append");
    LOAD(lib,msg_dialog_new,"gtk_message_dialog_new"); LOAD(lib,file_dialog_new,"gtk_file_chooser_dialog_new");
    LOAD(lib,file_chooser_set_name,"gtk_file_chooser_set_current_name"); LOAD(lib,file_chooser_filename,"gtk_file_chooser_get_filename");
    LOAD(lib,dialog_run,"gtk_dialog_run"); LOAD(lib,settings_default,"gtk_settings_get_default");
    LOAD(pixbuf_lib,pixbuf_new,"gdk_pixbuf_new"); LOAD(pixbuf_lib,pixbuf_pixels,"gdk_pixbuf_get_pixels"); LOAD(pixbuf_lib,pixbuf_rowstride,"gdk_pixbuf_get_rowstride");
    LOAD(lib,css_provider_new,"gtk_css_provider_new"); LOAD(lib,css_provider_load,"gtk_css_provider_load_from_data");
    LOAD(lib,widget_style_context,"gtk_widget_get_style_context"); LOAD(lib,style_add_provider,"gtk_style_context_add_provider");
    LOAD(lib,style_add_class,"gtk_style_context_add_class"); LOAD(lib,style_remove_class,"gtk_style_context_remove_class");
    LOAD(lib,widget_opacity,"gtk_widget_set_opacity"); LOAD(lib,widget_get_opacity,"gtk_widget_get_opacity");
    LOAD(lib,label_justify,"gtk_label_set_justify"); LOAD(lib,entry_alignment,"gtk_entry_set_alignment");
    LOAD(lib,tv_justify,"gtk_text_view_set_justification"); LOAD(lib,bin_child,"gtk_bin_get_child");
    LOAD(lib,style_get_color,"gtk_style_context_get_color"); LOAD(lib,style_get_font,"gtk_style_context_get");
    pango_lib=dlopen("libpango-1.0.so.0",RTLD_NOW|RTLD_LOCAL);
    if (pango_lib) {
      *(void **)(&pango_size_fn)=dlsym(pango_lib,"pango_font_description_get_size");
      *(void **)(&pango_abs_fn)=dlsym(pango_lib,"pango_font_description_get_size_is_absolute");
      *(void **)(&pango_fd_free)=dlsym(pango_lib,"pango_font_description_free");
      *(void **)(&pfd_new)=dlsym(pango_lib,"pango_font_description_new");
      *(void **)(&pfd_set_family)=dlsym(pango_lib,"pango_font_description_set_family");
      *(void **)(&pfd_set_weight)=dlsym(pango_lib,"pango_font_description_set_weight");
      *(void **)(&pfd_set_abs_size)=dlsym(pango_lib,"pango_font_description_set_absolute_size");
      *(void **)(&playout_set_font)=dlsym(pango_lib,"pango_layout_set_font_description");
      *(void **)(&playout_set_width)=dlsym(pango_lib,"pango_layout_set_width");
      *(void **)(&playout_set_wrap)=dlsym(pango_lib,"pango_layout_set_wrap");
      *(void **)(&playout_pixel_size)=dlsym(pango_lib,"pango_layout_get_pixel_size");
    }
    *(void **)(&widget_pango_layout)=dlsym(lib,"gtk_widget_create_pango_layout");
    if (!init_check(NULL,NULL)) goto fail;
  }
  closed=0;
  if (!open_win(0,"Luna Native",360,240)) return -1;
  last_dark=detect_dark_theme();
  void *st=settings_default();
  if (st) {
    theme_sig1=signal_connect(st,"notify::gtk-application-prefer-dark-theme",(void (*)(void))on_theme_notify,NULL,NULL,0);
    theme_sig2=signal_connect(st,"notify::gtk-theme-name",(void (*)(void))on_theme_notify,NULL,NULL,0);
  }
  return 0;
fail:
  if (lib) { dlclose(lib); lib=NULL; }
  return -1;
}


/* ---- Visual style (protocol v5, set op 18) ----
 *
 * Every node gets its own GtkCssProvider (created on first use, attached to
 * the node's GtkStyleContext once, reloaded in place on every update, so an
 * update replaces the old rules and a later "plain" style empties it; the
 * provider is unreferenced when the node is freed and the widget's context
 * releases its own reference when the widget is destroyed). Rules select a
 * per-node class, .luna-s<id>, so nothing leaks to other widgets or to the
 * application's own CSS. Containers have no native widget of their own in this
 * backend, so each column/row owns an empty GtkBox (n->deco), created before
 * its children and moved/resized by luna_gtk_frame, that paints the
 * container's background, border and radius underneath the children. */
typedef struct {
  int has_color, has_bg, has_bc;
  unsigned color, bg, bc; /* 0xrrggbbaa */
  int size100, weight, align, radius100, opacity1000, bw100;
  char family[128];
} Vis;
#define PROVIDER_PRIORITY_APPLICATION 600

static int parse_color(const char *f, int *has, unsigned *out) {
  if (f[0]=='-' && (f[1]==0)) { *has=0; *out=0; return 0; }
  if (strlen(f)!=8) return -1;
  unsigned v=0;
  for (int i=0; i<8; i++) {
    int c=f[i], d;
    if (c>='0' && c<='9') d=c-'0'; else if (c>='a' && c<='f') d=c-'a'+10; else if (c>='A' && c<='F') d=c-'A'+10; else return -1;
    v=(v<<4)|(unsigned)d;
  }
  *has=1; *out=v; return 0;
}
/* Split `line` in place on tabs into at most `max` fields. */
static int split_tabs(char *line, char **fields, int max) {
  int n=0; char *p=line;
  while (n<max) {
    fields[n++]=p;
    char *t=strchr(p,'\t');
    if (!t) break;
    *t=0; p=t+1;
  }
  return n;
}
static int parse_visual(const unsigned char *text, int len, int bw100, Vis *v) {
  char *buf=copy_text(text,len); if (!buf) return -1;
  char *f[10]; int n=split_tabs(buf,f,10);
  int ok = n==10 && strcmp(f[0],"v1")==0
    && parse_color(f[1],&v->has_color,&v->color)==0
    && parse_color(f[2],&v->has_bg,&v->bg)==0
    && parse_color(f[3],&v->has_bc,&v->bc)==0;
  if (ok) {
    v->size100=atoi(f[4]); v->weight=atoi(f[5]); v->align=atoi(f[6]);
    v->radius100=atoi(f[7]); v->opacity1000=atoi(f[8]); v->bw100=bw100;
    size_t k=0;
    for (const char *c=f[9]; *c && k<sizeof v->family-1; c++) {
      /* the family goes between CSS quotes: drop anything that could end them */
      if (*c=='"' || *c=='\\' || *c=='{' || *c=='}' || *c==';' || *c=='\n') continue;
      v->family[k++]=*c;
    }
    v->family[k]=0;
  }
  free(buf);
  return ok ? 0 : -1;
}
static int css_color(char *out, size_t cap, unsigned c) {
  return snprintf(out,cap,"rgba(%u,%u,%u,%.3f)",(c>>24)&255,(c>>16)&255,(c>>8)&255,(double)(c&255)/255.0);
}
/* The font-* declarations for a size/weight/family; returns bytes written. */
static int css_font(char *out, size_t cap, int size100, int weight, const char *family) {
  int n=0;
  if (cap) out[0]=0;
  if (size100>0) n+=snprintf(out+n,cap-(size_t)n,"font-size:%.2fpx;",size100/100.0);
  if (weight>0) n+=snprintf(out+n,cap-(size_t)n,"font-weight:%d;",weight);
  if (family[0] && strcmp(family,"system")!=0) {
    if (strcmp(family,"monospace")==0 || strcmp(family,"sans-serif")==0 || strcmp(family,"serif")==0)
      n+=snprintf(out+n,cap-(size_t)n,"font-family:%s;",family);
    else n+=snprintf(out+n,cap-(size_t)n,"font-family:\"%s\";",family);
  }
  return n;
}
static void *style_provider_for(Widget *w, Widget *also, void **slot) {
  if (*slot) return *slot;
  void *p=css_provider_new(); if (!p) return NULL;
  style_add_provider(widget_style_context(w),p,PROVIDER_PRIORITY_APPLICATION);
  /* a provider only styles the widget it is added to: a composite control's inner widget needs it too */
  if (also) style_add_provider(widget_style_context(also),p,PROVIDER_PRIORITY_APPLICATION);
  *slot=p; return p;
}
static void set_text_align(Node *n, int align) {
  /* unset (-1) restores each control's own default alignment */
  float x = align==1 ? 0.5f : align==2 ? 1.0f : align==0 ? 0.0f : -1.0f;
  int just = align==1 ? 2 : align==2 ? 1 : 0;
  Widget *label=NULL;
  if (n->kind==2) { label=n->widget; if (x<0) x=0.0f; }
  else if (n->kind==3 || n->kind==8) { label=bin_child(n->widget); if (x<0) x=0.5f; }
  else if (n->kind==7) { label=bin_child(n->widget); if (x<0) x=0.0f; }
  else if (n->kind==5) { entry_alignment(n->widget,x<0 ? 0.0f : x); return; }
  else if (n->kind==9) { tv_justify(n->inner,just); return; }
  if (label && label_xalign) { label_xalign(label,x); label_justify(label,just); }
}
/* Build the CSS of one node and load it into its provider. */
static int apply_visual(Node *n, const Vis *v) {
  Widget *outer = n->widget ? n->widget : n->deco;
  if (!outer) return 0; /* nothing native to paint (not created yet) */
  void *prov=style_provider_for(outer,n->kind==9 ? n->inner : NULL,&n->provider);
  if (!prov) return -1;
  char css[4096]; int k=0; size_t cap=sizeof css;
  char col[48], bg[48], bc[48], fnt[512];
  int is_text = n->kind==2 || n->kind==3 || n->kind==5 || n->kind==7 || n->kind==8 || n->kind==9;
  css_font(fnt,sizeof fnt,v->size100,v->weight,v->family); fnt[sizeof fnt-1]=0;
  /* the node's box */
  const char *nn = n->kind==2 ? "label" : n->kind==3 || n->kind==8 ? "button" : n->kind==5 ? "entry" : n->kind==7 ? "checkbutton" : n->kind==6 || n->kind==9 ? "scrolledwindow" : "box";
  /* The theme restyles controls per state (:backdrop in an inactive window,
   * :hover, :active ...) with more specific selectors than a bare class, so the
   * same declarations are given for each state. */
  char sel[640];
  snprintf(sel,sizeof sel,"%s.luna-s%d,%s.luna-s%d:backdrop,%s.luna-s%d:hover,%s.luna-s%d:active,%s.luna-s%d:checked,%s.luna-s%d:focus",nn,n->id,nn,n->id,nn,n->id,nn,n->id,nn,n->id,nn,n->id);
  /* no theme transition: a style patch takes effect at once, like on the other backends */
  k+=snprintf(css+k,cap-(size_t)k,"%s{transition:none;",sel);
  if (v->has_bg && n->kind!=9) { css_color(bg,sizeof bg,v->bg); k+=snprintf(css+k,cap-(size_t)k,"background-color:%s;background-image:none;",bg); }
  if (v->has_bc && v->bw100>0) {
    css_color(bc,sizeof bc,v->bc);
    k+=snprintf(css+k,cap-(size_t)k,"border-style:solid;border-width:%.2fpx;border-color:%s;",v->bw100/100.0,bc);
  }
  if (v->radius100>0) k+=snprintf(css+k,cap-(size_t)k,"border-radius:%.2fpx;",v->radius100/100.0);
  if (is_text && n->kind!=9) {
    if (v->has_color) { css_color(col,sizeof col,v->color); k+=snprintf(css+k,cap-(size_t)k,"color:%s;",col); }
    k+=snprintf(css+k,cap-(size_t)k,"%s",fnt);
  }
  k+=snprintf(css+k,cap-(size_t)k,"}");
  if (n->kind==9) {
    /* a text view paints its text area in a "text" sub-node */
    k+=snprintf(css+k,cap-(size_t)k,"textview.luna-s%d-in{%s}textview.luna-s%d-in text,textview.luna-s%d-in:backdrop text{",n->id,fnt,n->id,n->id);
    if (v->has_color) { css_color(col,sizeof col,v->color); k+=snprintf(css+k,cap-(size_t)k,"color:%s;",col); }
    if (v->has_bg) { css_color(bg,sizeof bg,v->bg); k+=snprintf(css+k,cap-(size_t)k,"background-color:%s;",bg); }
    k+=snprintf(css+k,cap-(size_t)k,"}");
    if (v->has_bg) { css_color(bg,sizeof bg,v->bg); k+=snprintf(css+k,cap-(size_t)k,".luna-s%d{background-color:%s;}",n->id,bg); }
  }
  if (k>=(int)cap-1) return -1;
  css_provider_load(prov,css,-1,NULL);
  set_text_align(n,v->align);
  double op=v->opacity1000/1000.0;
  widget_opacity(outer,op<0 ? 0 : op>1 ? 1 : op);
  return 0;
}
static void tag_node_classes(Node *n) {
  Widget *outer = n->widget ? n->widget : n->deco;
  if (!outer) return;
  char cls[32];
  snprintf(cls,sizeof cls,"luna-s%d",n->id);
  style_add_class(widget_style_context(outer),cls);
  if (n->kind==9 && n->inner) {
    snprintf(cls,sizeof cls,"luna-s%d-in",n->id);
    style_add_class(widget_style_context(n->inner),cls);
  }
}
static void free_node(Node *n) {
  if (n->provider) g_object_unref_fn(n->provider);
  free(n);
}

static void prepare_label(Widget *w) {
  label_wrap(w,1); label_wrap_mode(w,2);
  if (label_xalign) label_xalign(w,0.0f);
}
static void on_focus(Widget *w, int id) {
  signal_connect(w,"focus-in-event",(void (*)(void))on_focus_in,(void *)(intptr_t)id,NULL,0);
  signal_connect(w,"focus-out-event",(void (*)(void))on_focus_out,(void *)(intptr_t)id,NULL,0);
}
static Widget *host_layout(Node *p, int win_id) {
  while (p) { if (p->kind==6) return p->inner; p=find(p->parent); }
  Win *win=find_win(win_id);
  return win ? win->surface : NULL;
}

int luna_gtk_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
  if (!wins || id<=0 || index<0 || find(id) || kind<1 || kind>9) return -1;
  Node *p=NULL; int win_id=0;
  if (parent<=0) {
    win_id=-parent;
    if (!find_win(win_id)) return -1;
    for (Node *x=nodes; x; x=x->next) if (x->parent==parent) return -1;
  } else {
    p=find(parent);
    if (!p || (p->kind!=1 && p->kind!=4 && p->kind!=6)) return -1;
    win_id=p->win_id;
  }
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
  default: break;
  }
  free(s);
  if (!w && kind!=1 && kind!=4) { free(n); return -1; }
  n->id=id; n->parent=parent; n->kind=kind; n->win_id=win_id; n->widget=w; n->inner=inner;
  n->host=host_layout(p,win_id); n->next=nodes; nodes=n;
  if (!w && (kind==1 || kind==4)) {
    n->deco=box_new(1,0);
    if (n->deco) { fixed_put(n->host,n->deco,0,0); widget_show(n->deco); }
  }
  tag_node_classes(n);
  if (w) {
    Widget *cw = kind==9 ? inner : w;
    signal_connect(cw,"realize",(void (*)(void))on_realize_cursor,data,NULL,0);
    fixed_put(n->host,w,0,0); widget_show(w); if (inner) show_all(w);
  }
  Win *win=find_win(win_id);
  if (win && win->window) show_all(win->window);
  return 0;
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

static int apply_menu(Win *w, const unsigned char *data, int len) {
  if (w->menubar) { destroy(w->menubar); w->menubar=NULL; }
  if (len==0) return 0;
  char *buf=copy_text(data,len); if (!buf) return -1;
  Widget *bar=menubar_new();
  if (!bar) { free(buf); return -1; }
  Widget *cur_sub=NULL;
  char *p=buf;
  while (*p) {
    char *nl=strchr(p,'\n');
    if (nl) *nl=0;
    if (p[0]=='M' && p[1]=='\t') {
      Widget *top=menuitem_new(p+2);
      cur_sub=menu_new();
      menuitem_submenu(top,cur_sub);
      menushell_append(bar,top);
    } else if (p[0]=='S' && cur_sub) {
      menushell_append(cur_sub,sep_menuitem_new());
    } else if (p[0]=='I' && p[1]=='\t' && cur_sub) {
      char *t1=strchr(p+2,'\t');
      char *t2=t1 ? strchr(t1+1,'\t') : NULL;
      char *t3=t2 ? strchr(t2+1,'\t') : NULL;
      if (t1 && t2 && t3) {
        int item_id=atoi(p+2);
        int en=atoi(t1+1);
        const char *lbl=t3+1;
        Widget *mi=menuitem_new(lbl);
        widget_sensitive(mi,en!=0);
        signal_connect(mi,"activate",(void (*)(void))on_menu_activate,(void *)(intptr_t)item_id,NULL,0);
        menushell_append(cur_sub,mi);
      }
    }
    if (!nl) break;
    p=nl+1;
  }
  free(buf);
  w->menubar=bar;
  box_pack_start(w->box,bar,0,0,0);
  show_all(bar);
  return 0;
}

static void remove_nodes_for_window(int win_id) {
  for (Node *n=nodes; n; n=n->next) if (n->win_id==win_id) n->kind=-n->kind;
  Event **event=&head; tail=NULL;
  while (*event) {
    Event *e=*event;
    int drop=0;
    if ((e->kind==1 || e->kind==10 || e->kind==11) && e->id==win_id) drop=1;
    else if (e->kind>=2 && e->kind<=9 && e->id) {
      Node *n=find(e->id);
      if (n && n->kind<0) drop=1;
    }
    if (drop) { *event=e->next; free(e->text); free(e); }
    else { tail=e; event=&e->next; }
  }
  Node **p=&nodes;
  while (*p) { Node *n=*p; if (n->kind<0) { *p=n->next; free_node(n); } else p=&n->next; }
}

/* op: 1 checked, 2 enabled, 3 focus, 4 selection, 5 scroll-to, 6 cursor,
 * 7 open-window, 8 close-window, 9 set-title, 10 set-icon, 11 set-menu,
 * 12 set-clipboard, 13 read-clipboard, 14 open-file, 15 save-file, 16 message,
 * 17 set-window-size, 18 set-visual-style, 19 set-measure-font */
int luna_gtk_set(int op,int id,int a,int b,const unsigned char *text,int len) {
  if (op>=1 && op<=6) {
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
        buf_select(buf,y,x);
        return 0;
      }
      return -1;
    case 5:
      if (n->kind!=6) return -1;
      adj_set(sw_hadj(n->widget),(double)a); adj_set(sw_vadj(n->widget),(double)b); return 0;
    case 6:
      if (a<0 || a>7) return -1;
      n->cursor=a; apply_cursor_node(n); return 0;
    }
  }
  switch (op) {
  case 18: { /* set-visual-style: a=border width*100, payload = encode_visual line */
    Node *n=find(id); if (!n) return -1;
    Vis v; memset(&v,0,sizeof v);
    if (parse_visual(text,len,a,&v)!=0) return -1;
    return apply_visual(n,&v); }
  case 19: { /* set-measure-font: a=size*100 (0 = default), b=weight, payload = family */
    char *f=copy_text(text,len); if (!f) return -1;
    mfont_size=a; mfont_weight=b;
    size_t k=0;
    for (const char *c=f; *c && k<sizeof mfont_family-1; c++) {
      if (*c=='"' || *c=='\\' || *c=='{' || *c=='}' || *c==';' || *c=='\n') continue;
      mfont_family[k++]=*c;
    }
    mfont_family[k]=0; free(f); return 0; }
  case 7: { /* open-window */
    if (id<=0) return -1;
    char *t=copy_text(text,len); if (!t) return -1;
    Win *w=open_win(id,t,a,b); free(t);
    if (!w) return -1;
    show_all(w->window);
    return 0; }
  case 8: { /* close-window */
    if (id<=0) return -1;
    Win **pp=&wins;
    while (*pp && (*pp)->id!=id) pp=&(*pp)->next;
    if (!*pp) return -1;
    Win *w=*pp; *pp=w->next;
    remove_nodes_for_window(id);
    if (w->window) destroy(w->window);
    free(w);
    return 0; }
  case 9: { /* set-title */
    Win *w=find_win(id); if (!w || !w->window) return -1;
    char *t=copy_text(text,len); if (!t) return -1;
    title_set(w->window,t); free(t); return 0; }
  case 17: { /* set-window-size: a=width, b=height (logical px) */
    Win *w=find_win(id); if (!w || !w->window || a<=0 || b<=0) return -1;
    window_size(w->window,a,b);   /* before the window is shown */
    window_resize(w->window,a,b); /* once it is shown */
    w->width=a; w->height=b;      /* the viewport the core lays out against */
    return 0; }
  case 10: { /* set-icon (raw RGBA) */
    Win *w=find_win(id); if (!w || !w->window || a<=0 || b<=0 || len!=a*b*4) return -1;
    void *pb=pixbuf_new(0,1,8,a,b); if (!pb) return -1;
    unsigned char *dst=pixbuf_pixels(pb); int stride=pixbuf_rowstride(pb);
    for (int y=0; y<b; y++) memcpy(dst+y*stride,text+y*a*4,(size_t)a*4);
    window_set_icon(w->window,pb);
    g_object_unref_fn(pb);
    return 0; }
  case 11: { /* set-menu */
    Win *w=find_win(id); if (!w || !w->window) return -1;
    return apply_menu(w,text,len); }
  case 12: { /* set-clipboard */
    char *s=copy_text(text,len); if (!s) return -1;
    void *cb=clipboard_get(gdk_atom_intern_fn("CLIPBOARD",0));
    if (cb) clipboard_set_text(cb,s,-1);
    free(s); return cb ? 0 : -1; }
  case 13: { /* read-clipboard */
    void *cb=clipboard_get(gdk_atom_intern_fn("CLIPBOARD",0));
    char *s=cb ? clipboard_wait_text(cb) : NULL;
    enqueue(14,id,0,0,s ? s : "");
    if (s) g_free_fn(s);
    return 0; }
  case 14: { /* open-file-dialog */
    char *t=copy_text(text,len); if (!t) return -1;
    Win *w=find_win(0);
    Widget *dlg=file_dialog_new(t,w?w->window:NULL,0,"_Cancel",-6,"_Open",-3,NULL);
    free(t); if (!dlg) return -1;
    int r=dialog_run(dlg);
    char *fn=(r==-3) ? file_chooser_filename(dlg) : NULL;
    enqueue(15,id,fn!=NULL,0,fn ? fn : "");
    if (fn) g_free_fn(fn);
    destroy(dlg);
    return 0; }
  case 15: { /* save-file-dialog: a=title_len */
    if (a<0 || a>len) return -1;
    char *t=copy_text(text,a); char *nm=copy_text(text+a,len-a);
    if (!t || !nm) { free(t); free(nm); return -1; }
    Win *w=find_win(0);
    Widget *dlg=file_dialog_new(t,w?w->window:NULL,1,"_Cancel",-6,"_Save",-3,NULL);
    free(t);
    if (!dlg) { free(nm); return -1; }
    if (nm[0]) file_chooser_set_name(dlg,nm);
    free(nm);
    int r=dialog_run(dlg);
    char *fn=(r==-3) ? file_chooser_filename(dlg) : NULL;
    enqueue(15,id,fn!=NULL,0,fn ? fn : "");
    if (fn) g_free_fn(fn);
    destroy(dlg);
    return 0; }
  case 16: { /* message-dialog: a=confirm, b=title_len */
    if (b<0 || b>len) return -1;
    char *t=copy_text(text,b); char *m=copy_text(text+b,len-b);
    if (!t || !m) { free(t); free(m); return -1; }
    Win *w=find_win(0);
    Widget *dlg=msg_dialog_new(w?w->window:NULL,3,a?2:0,a?5:1,"%s",m);
    free(m);
    if (!dlg) { free(t); return -1; }
    title_set(dlg,t); free(t);
    int r=dialog_run(dlg);
    destroy(dlg);
    enqueue(15,id,r==-5 ? 1 : 0,0,"");
    return 0; }
  }
  return -1;
}

static int descendant(Node *n,int root) {
  while (n) { if (n->id==root) return 1; n=find(n->parent); } return 0;
}
int luna_gtk_remove(int id) {
  Node *root=find(id); if (!root) return -1;
  for (Node *n=nodes; n; n=n->next) if (descendant(n,id)) n->kind=-n->kind;
  Event **event=&head; tail=NULL;
  while (*event) {
    Event *e=*event;
    Node *n=(e->kind>=2 && e->kind<=9 && e->id) ? find(e->id) : NULL;
    if (n && n->kind<0) { *event=e->next; free(e->text); free(e); }
    else { tail=e; event=&e->next; }
  }
  for (Node *n=nodes; n; n=n->next) {
    Widget *outer = n->widget ? n->widget : n->deco;
    if (n->kind>=0 || !outer) continue;
    int covered=0;
    for (Node *a=find(n->parent); a; a=find(a->parent)) if (a->kind<0 && a->widget) { covered=1; break; }
    if (!covered) destroy(outer);
  }
  Node **p=&nodes;
  while (*p) {
    Node *n=*p;
    if (n->kind<0) { *p=n->next; free_node(n); } else p=&n->next;
  }
  return 0;
}
static Win *next_resized_win(void) {
  for (Win *w=wins; w; w=w->next) if (w->resized) return w;
  return NULL;
}
/* ---- Event loop integration (moonbitlang/core/async ExternalEventLoop) ----
 *
 * The UI stays on the OS main thread: `luna_gtk_poll` runs single passes of
 * GLib's default main context, which is where GDK/GTK sources live, so the
 * async scheduler (also on the main thread) can interleave them with its
 * own work. Any other thread may call `luna_gtk_wakeup`; it touches no
 * MoonBit state, only the mutex-protected flag below and
 * g_main_context_wakeup (thread-safe), so a wakeup that lands while poll is
 * not waiting is remembered and the next poll returns immediately. */
static void *(*main_ctx_default)(void);
static int (*main_ctx_iteration)(void *, int);
static void (*main_ctx_wakeup)(void *);
static unsigned (*timeout_add)(unsigned, int (*)(void *), void *);
static int (*source_remove)(unsigned);
static pthread_mutex_t wake_lock = PTHREAD_MUTEX_INITIALIZER;
static int wake_pending;
static void *wake_ctx;
static int timeout_fired;
static int load_loop_symbols(void) {
  if (main_ctx_default && main_ctx_iteration && main_ctx_wakeup && timeout_add && source_remove) return 0;
  if (!glib) glib=dlopen("libglib-2.0.so.0",RTLD_NOW|RTLD_LOCAL);
  if (!glib) return -1;
  *(void **)(&main_ctx_default)=dlsym(glib,"g_main_context_default");
  *(void **)(&main_ctx_iteration)=dlsym(glib,"g_main_context_iteration");
  *(void **)(&main_ctx_wakeup)=dlsym(glib,"g_main_context_wakeup");
  *(void **)(&timeout_add)=dlsym(glib,"g_timeout_add");
  *(void **)(&source_remove)=dlsym(glib,"g_source_remove");
  if (!main_ctx_default || !main_ctx_iteration || !main_ctx_wakeup || !timeout_add || !source_remove) return -1;
  return 0;
}
static int take_wake(void) {
  pthread_mutex_lock(&wake_lock);
  int w=wake_pending; wake_pending=0;
  pthread_mutex_unlock(&wake_lock);
  return w;
}
int luna_gtk_loop_init(void) {
  if (load_loop_symbols()!=0) return -1;
  void *ctx=main_ctx_default();
  pthread_mutex_lock(&wake_lock);
  wake_ctx=ctx;
  pthread_mutex_unlock(&wake_lock);
  return 0;
}
void luna_gtk_loop_terminate(void) {
  pthread_mutex_lock(&wake_lock);
  wake_ctx=NULL; wake_pending=0;
  pthread_mutex_unlock(&wake_lock);
}
/* Callable from any thread. Must not touch MoonBit memory. */
void luna_gtk_wakeup(void) {
  pthread_mutex_lock(&wake_lock);
  wake_pending=1;
  void *ctx=wake_ctx;
  pthread_mutex_unlock(&wake_lock);
  if (ctx && main_ctx_wakeup) main_ctx_wakeup(ctx);
}
static int ready_now(void) { return closed || head || next_resized_win(); }
static int on_poll_timeout(void *data) { (void)data; timeout_fired=1; return 0; }
static void drain_context(void *ctx) {
  for (int i=0; i<256 && !closed && main_ctx_iteration(ctx,0); i++) {}
}
int luna_gtk_poll(int timeout_ms) {
  if (load_loop_symbols()!=0) return -1;
  void *ctx=main_ctx_default();
  pthread_mutex_lock(&wake_lock);
  if (!wake_ctx) wake_ctx=ctx; /* arm foreign wakeups even if loop_init was skipped */
  pthread_mutex_unlock(&wake_lock);
  int woken=take_wake();
  if (ready_now()) return 1;
  if (timeout_ms==0 || woken) { drain_context(ctx); return ready_now() ? 1 : 0; }
  unsigned id=0; timeout_fired=0;
  if (timeout_ms>0) id=timeout_add((unsigned)timeout_ms,on_poll_timeout,NULL);
  main_ctx_iteration(ctx,1); /* one blocking pass: returns on any source or wakeup */
  drain_context(ctx);
  if (id && !timeout_fired) source_remove(id);
  /* Forget the flag of the wakeup that just woke us. One that races with this
   * line is not lost: g_main_context_wakeup keeps its own pending state until
   * the next iteration, which then returns immediately. */
  take_wake();
  return ready_now() ? 1 : 0;
}
static int pop_event(void) {
  free(cur.text); memset(&cur,0,sizeof cur);
  if (closed) return 0;
  if (!head) {
    Win *w=next_resized_win();
    if (!w) return -1;
    w->resized=0; cur.kind=1; cur.id=w->id; return 1;
  }
  Event *e=head; head=e->next; if (!head) tail=NULL;
  cur=*e; cur.next=NULL; free(e); return cur.kind;
}
int luna_gtk_try_next(void) { return ready_now() ? pop_event() : -1; }
int luna_gtk_next(void) {
  while (!ready_now()) { if (luna_gtk_poll(-1)<0) closed=1; }
  return pop_event();
}
/* Test support: wake the loop from a foreign thread after `delay_ms`. */
static void *wake_later(void *arg) {
  struct timespec ts; long ms=(long)(intptr_t)arg;
  ts.tv_sec=ms/1000; ts.tv_nsec=(ms%1000)*1000000L; nanosleep(&ts,NULL);
  luna_gtk_wakeup(); return NULL;
}
int luna_gtk_test_wake_later(int delay_ms) {
  pthread_t t; if (pthread_create(&t,NULL,wake_later,(void *)(intptr_t)delay_ms)!=0) return -1;
  pthread_detach(t); return 0;
}
int luna_gtk_event_id(void) { return cur.id; }
int luna_gtk_event_a(void) { return cur.a; }
int luna_gtk_event_b(void) { return cur.b; }
int luna_gtk_event_text_len(void) { return cur.text ? (int)strlen(cur.text) : 0; }
int luna_gtk_event_text_byte(int index) { return (unsigned char)cur.text[index]; }
int luna_gtk_metric(int win_id, int kind) {
  if (kind==3) return detect_dark_theme();
  Win *w=find_win(win_id);
  if (!w) return kind==2 ? 100 : 0;
  if (kind==0) return w->width;
  if (kind==1) return w->height;
  if (kind==2) { int f=w->window ? scale_factor(w->window) : 1; return (f>0 ? f : 1)*100; }
  return 0;
}
int luna_gtk_scale(void) { return luna_gtk_metric(0,2); }
int luna_gtk_measure(int kind,const unsigned char *text,int len,int max_width) {
  if (!wins || (kind!=2 && kind!=3 && kind!=5 && kind!=7 && kind!=8)) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  Widget *w=NULL; int minw=0,natw=0,minh=0,nath=0;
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
  measured_height=nath;
  if ((mfont_size>0 || mfont_weight>0 || (mfont_family[0] && strcmp(mfont_family,"system")!=0))
      && widget_pango_layout && pfd_new && playout_set_font && playout_pixel_size) {
    /* A non-default font: the native chrome (padding, border, indicator) is
     * what the default-font measurement has beyond its text; the text itself
     * is measured with Pango in the requested font and added back. */
    char *txt=copy_text(text,len);
    if (txt) {
      void *base=widget_pango_layout(w,txt);
      void *styled=widget_pango_layout(w,txt);
      void *fd=pfd_new();
      if (base && styled && fd) {
        if (mfont_family[0] && strcmp(mfont_family,"system")!=0) pfd_set_family(fd,mfont_family);
        if (mfont_weight>0) pfd_set_weight(fd,mfont_weight);
        if (mfont_size>0) pfd_set_abs_size(fd,mfont_size*1024.0/100.0);
        int bw=0,bh=0,sw=0,sh=0,nh_nat=0,dummy=0;
        playout_pixel_size(base,&bw,&bh);
        pref_height_for_width(w,natw,&dummy,&nh_nat);
        int chrome_w=natw-bw, chrome_h=nh_nat-bh;
        if (chrome_w<0) chrome_w=0;
        if (chrome_h<0) chrome_h=0;
        playout_set_font(styled,fd);
        playout_pixel_size(styled,&sw,&sh);
        if (kind==2 && max_width>0 && sw>max_width-chrome_w && playout_set_width && playout_set_wrap) {
          playout_set_width(styled,(max_width-chrome_w>1 ? max_width-chrome_w : 1)*1024);
          playout_set_wrap(styled,2);
          playout_pixel_size(styled,&sw,&sh);
        }
        width=chrome_w+sw;
        measured_height=chrome_h+sh;
        if (kind==2 && max_width>0 && width>max_width) width=max_width;
      }
      if (fd && pango_fd_free) pango_fd_free(fd);
      if (base) g_object_unref_fn(base);
      if (styled) g_object_unref_fn(styled);
      free(txt);
    }
  }
  return width;
}
int luna_gtk_measure_height(void) { return measured_height; }
int luna_gtk_width(void) { return luna_gtk_metric(0,0); }
int luna_gtk_height(void) { return luna_gtk_metric(0,1); }
int luna_gtk_frame(int id,int x,int y,int width,int height,int content_width,int content_height) {
  Node *n=find(id); if(!n || width<0 || height<0) return -1;
  if(n->widget) {
    fixed_move(n->host,n->widget,x,y); size_request(n->widget,width,height);
    if (n->kind==6) layout_size(n->inner,(unsigned)content_width,(unsigned)content_height);
  } else if (n->deco) {
    fixed_move(n->host,n->deco,x,y); size_request(n->deco,width,height);
  }
  return 0;
}
void luna_gtk_close(void) {
  if (settings_default && signal_disconnect) {
    void *st=settings_default();
    if (st && theme_sig1) { signal_disconnect(st,theme_sig1); theme_sig1=0; }
    if (st && theme_sig2) { signal_disconnect(st,theme_sig2); theme_sig2=0; }
  }
  while (wins) {
    Win *w=wins; wins=w->next;
    if (w->window) destroy(w->window);
    free(w);
  }
  while (nodes) { Node *n=nodes; nodes=n->next; free_node(n); }
  while (head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(cur.text); memset(&cur,0,sizeof cur);
  closed=0; /* a later open() (or a loop-only caller) starts from a clean state */
  probe_label=probe_button=probe_entry=probe_check=probe_toggle=NULL;
  mfont_size=mfont_weight=0; mfont_family[0]=0;
  /* GTK retains global callbacks and types; keep its library loaded for process life. */
}
int luna_gtk_test_click(int id) { Node *n=find(id); if (!n || n->kind!=3) return -1; button_clicked(n->widget); return 0; }
void luna_gtk_test_close_window(void) { Win *w=find_win(0); if(w && w->window) destroy(w->window); }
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
int luna_gtk_test_toggle(int id) { Node *n=find(id); if (!n || (n->kind!=7 && n->kind!=8)) return -1; toggle_set(n->widget,!toggle_get(n->widget)); return 0; }
int luna_gtk_test_checked(int id) { Node *n=find(id); if (!n || (n->kind!=7 && n->kind!=8)) return -1; return toggle_get(n->widget); }
int luna_gtk_test_title_is(int win_id,const unsigned char *text,int len) {
  Win *w=find_win(win_id); if (!w || !w->window) return 0;
  char *s=copy_text(text,len); if (!s) return 0;
  const char *actual=title_get(w->window);
  int ok=actual && strcmp(actual,s)==0; free(s); return ok;
}
int luna_gtk_test_has_icon(int win_id) {
  Win *w=find_win(win_id); return (w && w->window && window_get_icon(w->window)!=NULL) ? 1 : 0;
}
int luna_gtk_test_set_prefer_dark(int dark) {
  void *st=settings_default ? settings_default() : NULL;
  if (!st || !g_object_set_fn) return -1;
  g_object_set_fn(st,"gtk-application-prefer-dark-theme",dark?1:0,NULL);
  return 0;
}

/* Test support for the visual style: read back what GTK's style engine computed
 * for a node (so a test proves the CSS really applies), `what`:
 * 0..3 text colour r,g,b,a (0..255), 4..7 background colour r,g,b,a,
 * 8 border colour r,g,b,a at 8..11, 12 opacity*1000, 13 font px*100,
 * 14 font weight, 15 label x-alignment*1000. */
int luna_gtk_test_style(int id,int what) {
  Node *n=find(id); if (!n) return -1;
  Widget *outer = n->widget ? n->widget : n->deco;
  if (!outer) return -1;
  void *ctx=widget_style_context(outer);
  double rgba[4]={0,0,0,0};
  if (what>=100) { /* the colour of the text child of a button (what-100 = channel) */
    Widget *lbl = (n->kind==3 || n->kind==7 || n->kind==8) ? bin_child(n->widget) : n->widget;
    style_get_color(widget_style_context(lbl),0,rgba); return (int)(rgba[what-100]*255.0+0.5); }
  if (what>=0 && what<=3) { style_get_color(ctx,0,rgba); return (int)(rgba[what]*255.0+0.5); }
  if (what>=4 && what<=7) {
    void (*bgf)(void *,int,void *)=(void (*)(void *,int,void *))dlsym(lib,"gtk_style_context_get_background_color");
    if (!bgf) return -1; bgf(ctx,0,rgba); return (int)(rgba[what-4]*255.0+0.5); }
  if (what>=8 && what<=11) {
    void (*bcf)(void *,int,void *)=(void (*)(void *,int,void *))dlsym(lib,"gtk_style_context_get_border_color");
    if (!bcf) return -1; bcf(ctx,0,rgba); return (int)(rgba[what-8]*255.0+0.5); }
  if (what==12) return (int)(widget_get_opacity(outer)*1000.0+0.5);
  if (what==13 || what==14) {
    void *fd=NULL;
    /* a textarea's font is set on its inner text view, not on the scrolled window around it */
    style_get_font(n->kind==9 && n->inner ? widget_style_context(n->inner) : ctx,0,"font",&fd,NULL);
    if (!fd) return -1;
    int r=-1;
    if (what==13 && pango_size_fn) {
      double px=pango_size_fn(fd)/1024.0;
      if (!(pango_abs_fn && pango_abs_fn(fd))) px=px*96.0/72.0;
      r=(int)(px*100.0+0.5);
    } else if (what==14) {
      int (*wf)(void *)=(int (*)(void *))dlsym(pango_lib,"pango_font_description_get_weight");
      r=wf ? wf(fd) : -1;
    }
    if (pango_fd_free) pango_fd_free(fd);
    return r;
  }
  if (what==15) {
    Widget *label = n->kind==2 ? n->widget : (n->kind==3 || n->kind==7 || n->kind==8) ? bin_child(n->widget) : NULL;
    float (*gx)(Widget *)=(float (*)(Widget *))dlsym(lib,"gtk_label_get_xalign");
    if (!label || !gx) return -1;
    return (int)(gx(label)*1000.0f+0.5f);
  }
  return -1;
}
