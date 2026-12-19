/* GTK 3 runtime binding: no GTK headers or development package needed.
 *
 * Exports the luna_gtk_* shim ABI (protocol v8) described in docs/host-protocol.md.
 * Element kinds: 1 column, 2 label, 3 button, 4 row, 5 input, 6 scroll,
 * 7 checkbox, 8 toggle, 9 textarea, 10 image, 11 select, 12 progress,
 * 13 slider.
 * Event kinds: 0 closed, 1 resized (id=win), 2 pressed, 3 text, 4 toggled,
 * 5 focus, 6 selection, 7 scrolled, 8 key, 9 composition, 10 close-requested,
 * 11 activated, 12 theme-changed, 13 menu-selected, 14 clipboard-read,
 * 15 dialog-result, 16 option-selected, 17 value-changed, 18 image-decoded,
 * 19 clicked, 20 double-clicked, 21 pointer-entered, 22 pointer-exited,
 * 23 pointer-down, 24 pointer-up, 25 submitted, 26 files-dropped (id=window,
 * text = the paths joined by newlines), 27 pointer-dragged (a, b = the offset in
 * logical pixels from the press position, window space). */
#include <dlfcn.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <ctype.h>
#include <strings.h>
#include <pthread.h>
#include <unistd.h>
#include <time.h>
#include <fcntl.h>

typedef void Widget;
typedef struct { int x,y,width,height; } Allocation;
typedef struct { int type; void *window; signed char send_event; unsigned int time; unsigned int state; unsigned int keyval; } KeyEvent;
/* GdkEventButton / GdkEventCrossing, field for field */
typedef struct { int type; void *window; signed char send_event; unsigned int time; double x, y; double *axes; unsigned int state; unsigned int button; void *device; double x_root, y_root; } ButtonEvent;
/* GdkEventMotion, field for field */
typedef struct { int type; void *window; signed char send_event; unsigned int time; double x, y; double *axes; unsigned int state; short is_hint; void *device; double x_root, y_root; } MotionEvent;
typedef struct { int type; void *window; signed char send_event; void *subwindow; unsigned int time; double x, y, x_root, y_root; int mode; int detail; int focus; unsigned int state; } CrossEvent;
typedef struct { const char *target; unsigned flags; unsigned info; } TargetEntry;
typedef struct Win {
  int id;
  Widget *window;
  Widget *box;
  Widget *menubar;
  Widget *surface;
  void *gesture;    /* capture-phase right-button gesture that shows context menus */
  int width, height, resized, shown;
  int px, py, pos_known;      /* the last position reported (logical screen px) */
  int minw, minh, maxw, maxh; /* content size limits (0 = none), protocol v10 */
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
  void *pixbuf;     /* image: the decoded original (a reference) */
  void *shown;      /* image: the scaled / cropped pixbuf currently displayed */
  int fit, fw, fh;  /* image: fit mode (0 contain, 1 cover, 2 fill, 3 original), last frame size */
  int sc;           /* image: the scale factor the displayed pixbuf was rendered for */
  int align, has_align; /* text alignment last set by a visual style (re-applied after SetText) */
  int bt, br, bb, bl; /* border widths (logical px * 100) last set by a visual style (an image fits inside them) */
  int radius100;    /* corner radius (logical px * 100): an image clips its pixels to it */
  int ticks, indeterminate; /* slider: highest position; progress: pulsing */
  unsigned pulse;   /* progress: GLib timer id while indeterminate */
  Widget *menu;     /* context menu (a GtkMenu kept for the node's life) */
  int menu_items;   /* its selectable items */
  int interact;     /* pointer events asked for (1 click, 2 double click, 4 hover, 8 press, 16 drag); 0 tracks nothing */
  double prx, pry;  /* where the primary button went down (root coordinates): a drag is reported relative to it */
  int ldx, ldy;     /* the last drag offset reported */
  int wired;        /* the node's event window has its button / crossing handlers */
  int xconn;        /* the node's widgets report crossings to the hover ancestors above it */
  int passes;       /* protocol v10: the container's deco lets the pointer through to what is below */
  int focusable, fwired; /* protocol v10: takes keyboard focus / its focus handlers are connected */
  int pressed, dbl, hover; /* the primary button is down on it / that press was the second of a double click / the pointer is on it */
  Widget *ev;       /* label, image: an input-only event box laid over the node, created when it is made interactive */
  int fx, fy, fwid, fhei; /* the last frame placed (logical px) */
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
static void accept_file_drops(Win *win);

static int (*init_check)(int *, char ***);
static Widget *(*window_new)(int), *(*box_new)(int,int), *(*layout_new)(void *,void *);
static Widget *(*label_new)(const char *), *(*button_new)(const char *), *(*entry_new)(void);
static Widget *(*check_new)(const char *), *(*toggle_new)(const char *), *(*textview_new)(void), *(*scrolled_new)(void *,void *);
static void (*box_pack_start)(Widget *,Widget *,int,int,unsigned), (*box_pack_end)(Widget *,Widget *,int,int,unsigned);
static void (*entry_set)(Widget *,const char *);
static const char *(*entry_get)(Widget *);
static void (*container_add)(Widget *,Widget *), (*fixed_put)(Widget *,Widget *,int,int), (*fixed_move)(Widget *,Widget *,int,int), (*size_request)(Widget *,int,int);
static void (*layout_size)(Widget *,unsigned,unsigned);
static void (*widget_hide)(Widget *), (*entry_width_chars)(Widget *,int), (*pref_height)(Widget *,int *,int *);
static int (*widget_is_visible)(Widget *);
static Widget *(*event_box_new)(void);
static void (*event_box_visible_window)(Widget *,int), (*event_box_above_child)(Widget *,int), (*widget_add_events)(Widget *,int);
static void (*entry_placeholder)(Widget *,const char *), (*entry_visibility)(Widget *,int);
static int (*show_uri_on_window)(Widget *,const char *,unsigned,void **);
static void (*drag_dest_set)(Widget *,int,const TargetEntry *,int,int);
static void *(*drag_dest_target_list)(Widget *);
static int (*target_list_find)(void *,void *,unsigned *);
static const unsigned char *(*sel_get_data)(void *);
static int (*sel_get_length)(void *);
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
static void *(*gesture_new)(Widget *);
static void (*gesture_button)(void *,unsigned), (*controller_phase)(void *,int);
static int (*gesture_state)(void *,int);
static void *(*pbloader_new)(void);
static int (*pbloader_write)(void *,const unsigned char *,unsigned long,void **);
static int (*pbloader_close)(void *,void **);
static void *(*pbloader_get)(void *);
static int (*pixbuf_width)(void *), (*pixbuf_height)(void *), (*pixbuf_channels)(void *);
static void *(*pixbuf_scale)(void *,int,int,int), *(*pixbuf_sub)(void *,int,int,int,int);
static void (*g_error_free_fn)(void *);
static void *(*g_object_ref_fn)(void *), *(*g_object_ref_sink_fn)(void *);
static void (*g_weak_pointer_fn)(void *,void *);
static Widget *(*image_new)(void), *(*combo_new)(void), *(*progress_new)(void), *(*scale_new)(int,double,double,double), *(*menuitem_plain_new)(void), *(*accel_label_new)(const char *);
static void (*image_clear)(Widget *), (*image_set_pixbuf)(Widget *,void *), (*image_set_surface)(Widget *,void *);
static void *(*surface_from_pixbuf)(void *,int,void *);
static void (*surface_destroy)(void *);
static void (*combo_append)(Widget *,const char *), (*combo_remove_all)(Widget *), (*combo_set_active)(Widget *,int);
static int (*combo_get_active)(Widget *);
static void (*progress_fraction)(Widget *,double), (*progress_pulse)(Widget *);
static double (*progress_get_fraction)(Widget *);
static void (*scale_draw_value)(Widget *,int), (*range_set_range)(Widget *,double,double), (*range_set_value)(Widget *,double), (*range_increments)(Widget *,double,double), (*range_round)(Widget *,int);
static double (*range_get_value)(Widget *);
static void (*accel_label_set_accel)(Widget *,unsigned,unsigned), (*accel_label_widget)(Widget *,Widget *), (*menuitem_activate)(Widget *), (*label_set_xalign_fn)(Widget *,float);
static void (*menu_popup_at_pointer)(Widget *,void *), (*menu_popup_legacy)(Widget *,void *,void *,void *,void *,unsigned,unsigned);
/* GtkStatusIcon (protocol v9 tray), all optional */
static void *(*status_icon_new)(void);
static void (*status_icon_pixbuf)(void *,void *), (*status_icon_icon_name)(void *,const char *), (*status_icon_tooltip)(void *,const char *), (*status_icon_title)(void *,const char *), (*status_icon_visible)(void *,int);
static void *status_icon_position_menu;
static int (*translate_coords)(Widget *,Widget *,int,int,int *,int *);
static void (*gdk_window_origin)(void *,int *,int *);
static unsigned (*unicode_to_keyval)(unsigned);
static void *(*container_children)(Widget *);
static unsigned (*glist_length)(void *);
static void *(*glist_nth)(void *,unsigned);
static void (*glist_free)(void *);
static unsigned (*timeout_add_fn)(unsigned,int (*)(void *),void *);
static int (*source_remove_fn)(unsigned);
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
static Widget *probe_label, *probe_button, *probe_entry, *probe_check, *probe_toggle, *probe_combo, *probe_progress, *probe_scale;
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
/* Events whose `id` is a node (the others carry a window, menu item or tag). */
static int is_node_event(int kind) { return (kind>=2 && kind<=9) || kind==16 || kind==17 || kind==18 || (kind>=19 && kind<=25); }
static void enqueue(int kind, int id, int a, int b, const char *text) {
  Event *e=calloc(1,sizeof(*e));
  if (!e) { closed=1; return; }
  if (text) { e->text=strdup(text); if (!e->text) { free(e); closed=1; return; } }
  e->kind=kind; e->id=id; e->a=a; e->b=b;
  if (tail) tail->next=e; else head=e; tail=e;
}
#define ID(data) ((int)(intptr_t)(data))
static void on_click(Widget *w, void *data) { (void)w; enqueue(2,ID(data),0,0,NULL); }
static void on_activate(Widget *w, void *data) { (void)w; enqueue(25,ID(data),0,0,NULL); }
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
/* The node that has keyboard focus (0: none); a focused container, label or
 * image owns the navigation keys, an input keeps them for its caret. */
static int focused_node;
static int on_focus_in(Widget *w, void *event, void *data) { (void)w; (void)event; focused_node=ID(data); enqueue(5,ID(data),1,0,NULL); return 0; }
static int on_focus_out(Widget *w, void *event, void *data) { (void)w; (void)event; if (focused_node==ID(data)) focused_node=0; enqueue(5,ID(data),0,0,NULL); return 0; }
static void on_vscroll(Widget *adj, void *data) {
  (void)adj; if (suppress_change) return; /* a programmatic ScrollTo is not echoed */
  Node *n=find(ID(data)); if (!n) return;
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
static void refresh_image_if_scale_changed(Node *n);
static void on_scale(Widget *w, void *param, void *data) {
  (void)w; (void)param;
  Win *win=find_win(ID(data));
  if (win) win->resized=1;
  for (Node *n=nodes; n; n=n->next) if (n->kind==10 && n->win_id==ID(data) && n->widget) refresh_image_if_scale_changed(n);
}
static void (*window_get_pos)(Widget *,int *,int *);
/* Protocol v10: a window moved. The first configure only records where it is,
 * so opening a window is not reported as a move. */
static int on_configure(Widget *w, void *event, void *data) {
  (void)event;
  Win *win=find_win(ID(data)); if (!win || !window_get_pos) return 0;
  int x=0,y=0; window_get_pos(w,&x,&y);
  if (win->pos_known && (x!=win->px || y!=win->py)) enqueue(29,win->id,x,y,NULL);
  win->px=x; win->py=y; win->pos_known=1;
  return 0;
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
  if (n->ev) w=n->ev; /* a clickable label or image: its event window is what the pointer is over */
  if (!w) {
    if (n->parent<=0) { Win *win=find_win(n->win_id); w=win ? win->surface : NULL; }
    else w=n->deco; /* a nested column/row: its own event window under its children */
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
/* A container's transparent deco takes the pointer only when the container
 * has something to do with it (a click / hover handler, a cursor, keyboard
 * focus); every other deco lets the pointer reach what is under it, so the
 * full-size layer of an overlay does not block the window below. */
static void (*gdk_pass_through)(void *,int);
static void refresh_pass(Node *n) {
  if (!gdk_pass_through || !n->deco) return;
  void *gw=widget_get_window(n->deco); if (!gw) return;
  n->passes = n->interact==0 && !n->focusable && n->cursor<=0;
  gdk_pass_through(gw,n->passes);
}
static void on_realize_cursor(Widget *w, void *data) {
  (void)w; Node *n=find(ID(data)); if (!n) return;
  if (n->cursor>0) apply_cursor_node(n);
  refresh_pass(n);
}
/* The navigation keys v10 reports by name (keypad variants included). */
static int nav_key_name(unsigned int v, char *name) {
  const char *s=NULL;
  switch (v) {
  case 0xff52: case 0xff97: s="ArrowUp"; break;
  case 0xff54: case 0xff99: s="ArrowDown"; break;
  case 0xff51: case 0xff96: s="ArrowLeft"; break;
  case 0xff53: case 0xff98: s="ArrowRight"; break;
  case 0xff50: case 0xff95: s="Home"; break;
  case 0xff57: case 0xff9c: s="End"; break;
  case 0xff55: case 0xff9a: s="PageUp"; break;
  case 0xff56: case 0xff9b: s="PageDown"; break;
  default: return 0;
  }
  strcpy(name,s); return 1;
}
/* Shortcut keys: Tab, Escape, Enter, F1..F12, the navigation keys and anything with Ctrl/Alt/Super.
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
  else if (nav_key_name(v,name)) {
    /* a focused container owns the arrows (GTK would move focus with them);
     * an input keeps them for its caret and the core still sees the key */
    Node *f=focused_node ? find(focused_node) : NULL;
    swallow = f && (f->kind==1 || f->kind==2 || f->kind==4 || f->kind==6 || f->kind==10);
  }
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


/* ---- Widgets of protocol v6: image, select, progress, slider; context menus ---- */
static void on_combo_changed(Widget *w, void *data) {
  if (suppress_change) return;
  int i=combo_get_active(w);
  enqueue(16,ID(data),i,0,NULL);
}
static void on_range_changed(Widget *w, void *data) {
  if (suppress_change) return;
  double v=range_get_value(w);
  enqueue(17,ID(data),(int)(v+0.5),0,NULL);
}
static int on_pulse(void *data) {
  Node *n=find(ID(data));
  if (!n || n->kind!=12 || !n->indeterminate || !n->widget) { if (n) n->pulse=0; return 0; }
  progress_pulse(n->widget);
  return 1;
}
/* Decode a complete PNG / JPEG file with GdkPixbuf. NULL when the data is
 * empty, truncated or not an image: the caller shows nothing. */
static void *decode_image(const unsigned char *data, int len) {
  if (len<=0) return NULL;
  void *ld=pbloader_new(); if (!ld) return NULL;
  void *err=NULL;
  int ok=pbloader_write(ld,data,(unsigned long)len,&err);
  if (err) { g_error_free_fn(err); err=NULL; }
  int closed_ok=pbloader_close(ld,&err); /* completes the decode; fails on truncated data */
  if (err) { g_error_free_fn(err); err=NULL; }
  void *pb=(ok && closed_ok) ? pbloader_get(ld) : NULL;
  if (pb) g_object_ref_fn(pb);
  g_object_unref_fn(ld);
  return pb;
}
static int min_int(int a,int b) { return a<b ? a : b; }
static int round_div(double v) { int i=(int)(v+0.5); return i<1 ? 1 : i; }
/* sqrt without libm (the shim links nothing beyond libc and dl). */
static double dsqrt(double v) {
  if (v<=0.0) return 0.0;
  double x=v>1.0 ? v : 1.0;
  for (int i=0; i<40; i++) x=0.5*(x+v/x);
  return x;
}
/* A copy of `src` on a transparent canvas of `cw` x `ch` device pixels (the
 * image centred on it) whose corners are cut to a rounded rectangle of
 * `radius` device pixels, anti-aliased: what `border-radius` does to an
 * <Image>, which a GtkImage does not do to its pixbuf by itself. */
static void *round_pixbuf(void *src, int cw, int ch, double radius) {
  void *dst=pixbuf_new(0,1,8,cw,ch); if (!dst) return NULL;
  unsigned char *dp=pixbuf_pixels(dst); int dstride=pixbuf_rowstride(dst);
  for (int y=0; y<ch; y++) memset(dp+(size_t)y*(size_t)dstride,0,(size_t)cw*4);
  int sw=pixbuf_width(src), sh=pixbuf_height(src), sch=pixbuf_channels(src), sstride=pixbuf_rowstride(src);
  const unsigned char *sp=pixbuf_pixels(src);
  int ox=(cw-sw)/2, oy=(ch-sh)/2;
  for (int y=0; y<sh; y++) {
    int ty=y+oy; if (ty<0 || ty>=ch) continue;
    for (int x=0; x<sw; x++) {
      int tx=x+ox; if (tx<0 || tx>=cw) continue;
      const unsigned char *s=sp+(size_t)y*(size_t)sstride+(size_t)x*(size_t)sch;
      unsigned char *d=dp+(size_t)ty*(size_t)dstride+(size_t)tx*4;
      d[0]=s[0]; d[1]=s[1]; d[2]=s[2]; d[3]= sch==4 ? s[3] : 255;
    }
  }
  double r=radius;
  if (r>cw/2.0) r=cw/2.0;
  if (r>ch/2.0) r=ch/2.0;
  if (r>0.0) {
    int span=(int)r+1;
    for (int cy=0; cy<span && cy<ch; cy++) for (int cx=0; cx<span && cx<cw; cx++) {
      /* pixel (cx, cy) of the top-left corner; the other corners mirror it */
      double dx=r-(cx+0.5), dy=r-(cy+0.5);
      if (dx<=0.0 || dy<=0.0) continue; /* beyond the arc's centre: fully inside */
      double cov=r-dsqrt(dx*dx+dy*dy)+0.5;
      if (cov>=1.0) continue;
      if (cov<0.0) cov=0.0;
      int xs[2]={cx,cw-1-cx}, ys[2]={cy,ch-1-cy};
      for (int i=0; i<2; i++) for (int j=0; j<2; j++) {
        unsigned char *a=dp+(size_t)ys[j]*(size_t)dstride+(size_t)xs[i]*4+3;
        *a=(unsigned char)((double)*a*cov+0.5);
      }
    }
  }
  return dst;
}
/* Fit the original pixbuf into the node's last frame (`fw` x `fh` logical
 * pixels, `scale` device pixels each) inside its border, and hand the result
 * to the GtkImage; a corner radius clips the pixels to the rounded frame. */
static void refresh_image(Node *n) {
  if (!n->widget || n->kind!=10) return;
  if (n->shown) { g_object_unref_fn(n->shown); n->shown=NULL; }
  int sc=scale_factor(n->widget); if (sc<1) sc=1;
  /* the border is drawn by the widget; the picture lives in what is left */
  int bl=(n->bl+50)/100, br=(n->br+50)/100, bt=(n->bt+50)/100, bb=(n->bb+50)/100;
  int cwl=n->fw-bl-br, chl=n->fh-bt-bb;
  if (!n->pixbuf || cwl<=0 || chl<=0) { image_clear(n->widget); return; }
  n->sc=sc;
  int iw=pixbuf_width(n->pixbuf), ih=pixbuf_height(n->pixbuf);
  int dw=cwl*sc, dh=chl*sc;
  void *out=NULL;
  if (n->fit==2) {
    out=pixbuf_scale(n->pixbuf,dw,dh,2);
  } else if (n->fit==0 || n->fit==1) {
    double rx=(double)dw/iw, ry=(double)dh/ih;
    double r = n->fit==0 ? (rx<ry ? rx : ry) : (rx>ry ? rx : ry);
    int sw=round_div(iw*r), sh=round_div(ih*r);
    void *scaled=pixbuf_scale(n->pixbuf,sw,sh,2);
    if (scaled && (sw>dw || sh>dh)) {
      int cw=min_int(sw,dw), ch=min_int(sh,dh);
      void *crop=pixbuf_sub(scaled,(sw-cw)/2,(sh-ch)/2,cw,ch);
      if (crop) { g_object_unref_fn(scaled); scaled=crop; } /* the subpixbuf is already owned (it keeps `scaled` alive itself) */
    }
    out=scaled;
  } else {
    void *scaled = sc>1 ? pixbuf_scale(n->pixbuf,iw*sc,ih*sc,2) : g_object_ref_fn(n->pixbuf);
    if (scaled) {
      int sw=iw*sc, sh=ih*sc;
      if (sw>dw || sh>dh) {
        int cw=min_int(sw,dw), ch=min_int(sh,dh);
        void *crop=pixbuf_sub(scaled,(sw-cw)/2,(sh-ch)/2,cw,ch);
        if (crop) { g_object_unref_fn(scaled); scaled=crop; } /* the subpixbuf is already owned (it keeps `scaled` alive itself) */
      }
    }
    out=scaled;
  }
  if (out && n->radius100>0) {
    /* the inner radius: the corner radius less the widest border */
    int bmax=bl>br ? bl : br; if (bt>bmax) bmax=bt; if (bb>bmax) bmax=bb;
    double r=(n->radius100/100.0-bmax)*sc;
    void *round=round_pixbuf(out,dw,dh,r);
    if (round) { g_object_unref_fn(out); out=round; }
  }
  if (!out) { image_clear(n->widget); return; }
  n->shown=out;
  if (sc>1 && image_set_surface && surface_from_pixbuf && surface_destroy) {
    void *surf=surface_from_pixbuf(out,sc,NULL);
    if (surf) { image_set_surface(n->widget,surf); surface_destroy(surf); return; }
  }
  image_set_pixbuf(n->widget,out);
}
/* The device scale of the window changed (or the node moved to another monitor):
 * the displayed pixbuf was made for the old one. */
static void refresh_image_if_scale_changed(Node *n) {
  if (!n->widget || n->kind!=10 || !n->shown) return;
  int sc=scale_factor(n->widget); if (sc<1) sc=1;
  if (sc!=n->sc) refresh_image(n);
}
static int set_image(Node *n,int a,int b,const unsigned char *data,int len) {
  void *pb=NULL;
  if (a==-1) {
    /* cleared */
  } else if (a>0 && b>0) {
    if (a>65535 || b>65535 || (long long)a*b*4!=(long long)len) return -1;
    pb=pixbuf_new(0,1,8,a,b); if (!pb) return -1;
    unsigned char *dst=pixbuf_pixels(pb); int stride=pixbuf_rowstride(pb);
    for (int y=0; y<b; y++) memcpy(dst+(size_t)y*(size_t)stride,data+(size_t)y*(size_t)a*4,(size_t)a*4);
  } else {
    pb=decode_image(data,len);
  }
  if (n->pixbuf) g_object_unref_fn(n->pixbuf);
  n->pixbuf=pb;
  refresh_image(n);
  if (a!=-1) enqueue(18,n->id,pb ? pixbuf_width(pb) : 0,pb ? pixbuf_height(pb) : 0,NULL);
  return 0;
}
static int utf8_first(const char *s) {
  const unsigned char *p=(const unsigned char *)s;
  if (!p[0]) return 0;
  if (p[0]<0x80) return p[0];
  if (p[0]<0xE0 && p[1]) return ((p[0]&0x1F)<<6)|(p[1]&0x3F);
  if (p[0]<0xF0 && p[1] && p[2]) return ((p[0]&0x0F)<<12)|((p[1]&0x3F)<<6)|(p[2]&0x3F);
  if (p[1] && p[2] && p[3]) return ((p[0]&0x07)<<18)|((p[1]&0x3F)<<12)|((p[2]&0x3F)<<6)|(p[3]&0x3F);
  return 0;
}
/* One menu line, `S` or `I<TAB>id<TAB>enabled<TAB>shortcut<TAB>label`, appended
 * to a menu shell; returns 1 for a selectable item. The shortcut (a key that
 * goes with Ctrl) is shown by an accelerator label; the core handles the key. */
static int append_menu_line(Widget *shell, char *p) {
  if (p[0]=='S' && p[1]==0) { menushell_append(shell,sep_menuitem_new()); return 0; }
  if (!(p[0]=='I' && p[1]=='\t')) return 0;
  char *t1=strchr(p+2,'\t');
  char *t2=t1 ? strchr(t1+1,'\t') : NULL;
  char *t3=t2 ? strchr(t2+1,'\t') : NULL;
  if (!t1 || !t2 || !t3) return 0;
  int item_id=atoi(p+2), en=atoi(t1+1);
  const char *lbl=t3+1; *t3=0;
  const char *sc=t2+1;
  Widget *mi=menuitem_plain_new(); if (!mi) return 0;
  Widget *al=accel_label_new(lbl);
  if (al) {
    if (label_xalign) label_xalign(al,0.0f);
    container_add(mi,al);
    accel_label_widget(al,mi);
    unsigned cp=(unsigned)utf8_first(sc);
    if (cp) { unsigned kv=unicode_to_keyval(cp); if (kv) accel_label_set_accel(al,kv,4); }
  }
  widget_sensitive(mi,en!=0);
  signal_connect(mi,"activate",(void (*)(void))on_menu_activate,(void *)(intptr_t)item_id,NULL,0);
  menushell_append(shell,mi);
  return 1;
}
static int set_context_menu(Node *n,const unsigned char *data,int len) {
  if (n->menu) { destroy(n->menu); n->menu=NULL; n->menu_items=0; }
  if (len==0) return 0;
  char *buf=copy_text(data,len); if (!buf) return -1;
  Widget *m=menu_new(); if (!m) { free(buf); return -1; }
  char *p=buf;
  while (*p) {
    char *nl=strchr(p,'\n'); if (nl) *nl=0;
    n->menu_items+=append_menu_line(m,p);
    if (!nl) break;
    p=nl+1;
  }
  free(buf);
  show_all(m);
  n->menu=m;
  return 0;
}
/* The smallest node with a context menu under window point (x, y). */
static Node *menu_node_at(int win_id,double x,double y) {
  Win *win=find_win(win_id); if (!win || !win->window) return NULL;
  Node *best=NULL; long best_area=0;
  for (Node *n=nodes; n; n=n->next) {
    if (n->kind<=0 || n->win_id!=win_id || !n->menu) continue;
    Widget *w=n->widget ? n->widget : n->deco; if (!w) continue;
    if (widget_is_visible && !widget_is_visible(w)) continue; /* display: none */
    int tx=0,ty=0;
    if (!translate_coords(w,win->window,0,0,&tx,&ty)) continue;
    Allocation a; get_allocation(w,&a);
    /* clip to every scroll viewport above it: what is scrolled out of view is not there */
    int x0=tx, y0=ty, x1=tx+a.width, y1=ty+a.height, clipped=0;
    for (Node *s=find(n->parent); s && !clipped; s=find(s->parent)) {
      if (s->kind!=6 || !s->widget) continue;
      int sx=0,sy=0;
      if (!translate_coords(s->widget,win->window,0,0,&sx,&sy)) { clipped=1; break; }
      Allocation sa; get_allocation(s->widget,&sa);
      if (sx>x0) x0=sx;
      if (sy>y0) y0=sy;
      if (sx+sa.width<x1) x1=sx+sa.width;
      if (sy+sa.height<y1) y1=sy+sa.height;
    }
    if (clipped) continue;
    if (x>=x0 && x<x1 && y>=y0 && y<y1) {
      long area=(long)a.width*a.height;
      if (!best || area<best_area) { best=n; best_area=area; }
    }
  }
  return best;
}
static void popup_context_menu(Node *n) {
  if (menu_popup_at_pointer) menu_popup_at_pointer(n->menu,NULL);
  else if (menu_popup_legacy) menu_popup_legacy(n->menu,NULL,NULL,NULL,NULL,3,0);
}
/* A capture-phase gesture on the top level sees the right button before any
 * control does (a button or an entry would otherwise swallow it). */
static void on_right_press(void *gesture,int n_press,double x,double y,void *data) {
  (void)n_press;
  Node *n=menu_node_at(ID(data),x,y);
  if (!n) { gesture_state(gesture,2); return; }
  gesture_state(gesture,1);
  popup_context_menu(n);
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
  signal_connect(win,"configure-event",(void (*)(void))on_configure,data,NULL,0);
  accept_file_drops(entry);
  if (gesture_new && gesture_button && controller_phase && gesture_state) {
    void *g=gesture_new(win);
    if (g) {
      gesture_button(g,3);
      controller_phase(g,1); /* GTK_PHASE_CAPTURE */
      signal_connect(g,"pressed",(void (*)(void))on_right_press,data,NULL,0);
      entry->gesture=g;
    }
  }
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
    *(void **)(&window_get_pos) = dlsym(lib,"gtk_window_get_position");
    *(void **)(&gdk_pass_through) = dlsym(gdk,"gdk_window_set_pass_through");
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
    LOAD(pixbuf_lib,pbloader_new,"gdk_pixbuf_loader_new"); LOAD(pixbuf_lib,pbloader_write,"gdk_pixbuf_loader_write");
    LOAD(pixbuf_lib,pbloader_close,"gdk_pixbuf_loader_close"); LOAD(pixbuf_lib,pbloader_get,"gdk_pixbuf_loader_get_pixbuf");
    LOAD(pixbuf_lib,pixbuf_width,"gdk_pixbuf_get_width"); LOAD(pixbuf_lib,pixbuf_height,"gdk_pixbuf_get_height"); LOAD(pixbuf_lib,pixbuf_channels,"gdk_pixbuf_get_n_channels");
    LOAD(pixbuf_lib,pixbuf_scale,"gdk_pixbuf_scale_simple"); LOAD(pixbuf_lib,pixbuf_sub,"gdk_pixbuf_new_subpixbuf");
    LOAD(glib,g_error_free_fn,"g_error_free"); LOAD(gobj,g_object_ref_fn,"g_object_ref"); LOAD(gobj,g_object_ref_sink_fn,"g_object_ref_sink");
    LOAD(gobj,g_weak_pointer_fn,"g_object_add_weak_pointer");
    LOAD(lib,widget_hide,"gtk_widget_hide"); LOAD(lib,entry_width_chars,"gtk_entry_set_width_chars"); LOAD(lib,pref_height,"gtk_widget_get_preferred_height");
    LOAD(lib,event_box_new,"gtk_event_box_new");
    /* protocol v8: each is optional, so an older GTK 3 only loses its feature */
    *(void **)(&event_box_visible_window)=dlsym(lib,"gtk_event_box_set_visible_window");
    *(void **)(&event_box_above_child)=dlsym(lib,"gtk_event_box_set_above_child");
    *(void **)(&widget_add_events)=dlsym(lib,"gtk_widget_add_events");
    *(void **)(&entry_placeholder)=dlsym(lib,"gtk_entry_set_placeholder_text");
    *(void **)(&entry_visibility)=dlsym(lib,"gtk_entry_set_visibility");
    *(void **)(&show_uri_on_window)=dlsym(lib,"gtk_show_uri_on_window");
    *(void **)(&drag_dest_set)=dlsym(lib,"gtk_drag_dest_set");
    *(void **)(&drag_dest_target_list)=dlsym(lib,"gtk_drag_dest_get_target_list");
    *(void **)(&target_list_find)=dlsym(lib,"gtk_target_list_find");
    *(void **)(&sel_get_data)=dlsym(lib,"gtk_selection_data_get_data");
    *(void **)(&sel_get_length)=dlsym(lib,"gtk_selection_data_get_length");
    *(void **)(&widget_is_visible)=dlsym(lib,"gtk_widget_is_visible");
    LOAD(glib,glist_length,"g_list_length"); LOAD(glib,glist_nth,"g_list_nth_data"); LOAD(glib,glist_free,"g_list_free");
    LOAD(glib,timeout_add_fn,"g_timeout_add"); LOAD(glib,source_remove_fn,"g_source_remove");
    LOAD(lib,image_new,"gtk_image_new"); LOAD(lib,image_clear,"gtk_image_clear"); LOAD(lib,image_set_pixbuf,"gtk_image_set_from_pixbuf");
    *(void **)(&image_set_surface)=dlsym(lib,"gtk_image_set_from_surface");
    *(void **)(&surface_from_pixbuf)=dlsym(gdk,"gdk_cairo_surface_create_from_pixbuf");
    { void *cairo=dlopen("libcairo.so.2",RTLD_NOW|RTLD_LOCAL); if (cairo) *(void **)(&surface_destroy)=dlsym(cairo,"cairo_surface_destroy"); }
    LOAD(lib,combo_new,"gtk_combo_box_text_new"); LOAD(lib,combo_append,"gtk_combo_box_text_append_text");
    LOAD(lib,combo_remove_all,"gtk_combo_box_text_remove_all"); LOAD(lib,combo_set_active,"gtk_combo_box_set_active"); LOAD(lib,combo_get_active,"gtk_combo_box_get_active");
    LOAD(lib,progress_new,"gtk_progress_bar_new"); LOAD(lib,progress_fraction,"gtk_progress_bar_set_fraction"); LOAD(lib,progress_pulse,"gtk_progress_bar_pulse");
    LOAD(lib,progress_get_fraction,"gtk_progress_bar_get_fraction");
    LOAD(lib,scale_new,"gtk_scale_new_with_range"); LOAD(lib,scale_draw_value,"gtk_scale_set_draw_value");
    LOAD(lib,range_set_range,"gtk_range_set_range"); LOAD(lib,range_set_value,"gtk_range_set_value"); LOAD(lib,range_get_value,"gtk_range_get_value");
    LOAD(lib,range_increments,"gtk_range_set_increments"); LOAD(lib,range_round,"gtk_range_set_round_digits");
    LOAD(lib,menuitem_plain_new,"gtk_menu_item_new"); LOAD(lib,accel_label_new,"gtk_accel_label_new");
    LOAD(lib,accel_label_set_accel,"gtk_accel_label_set_accel"); LOAD(lib,accel_label_widget,"gtk_accel_label_set_accel_widget");
    LOAD(lib,menuitem_activate,"gtk_menu_item_activate");
    *(void **)(&menu_popup_at_pointer)=dlsym(lib,"gtk_menu_popup_at_pointer");
    *(void **)(&menu_popup_legacy)=dlsym(lib,"gtk_menu_popup");
    /* GtkStatusIcon (deprecated, optional): without it SetTray is a quiet no-op */
    *(void **)(&status_icon_new)=dlsym(lib,"gtk_status_icon_new");
    *(void **)(&status_icon_pixbuf)=dlsym(lib,"gtk_status_icon_set_from_pixbuf");
    *(void **)(&status_icon_icon_name)=dlsym(lib,"gtk_status_icon_set_from_icon_name");
    *(void **)(&status_icon_tooltip)=dlsym(lib,"gtk_status_icon_set_tooltip_text");
    *(void **)(&status_icon_title)=dlsym(lib,"gtk_status_icon_set_title");
    *(void **)(&status_icon_visible)=dlsym(lib,"gtk_status_icon_set_visible");
    status_icon_position_menu=dlsym(lib,"gtk_status_icon_position_menu");
    LOAD(lib,translate_coords,"gtk_widget_translate_coordinates"); LOAD(lib,container_children,"gtk_container_get_children");
    LOAD(gdk,gdk_window_origin,"gdk_window_get_origin"); LOAD(gdk,unicode_to_keyval,"gdk_unicode_to_keyval");
    /* gestures (GTK 3.14+): optional, context menus are simply unavailable without them */
    *(void **)(&gesture_new)=dlsym(lib,"gtk_gesture_multi_press_new");
    *(void **)(&gesture_button)=dlsym(lib,"gtk_gesture_single_set_button");
    *(void **)(&controller_phase)=dlsym(lib,"gtk_event_controller_set_propagation_phase");
    *(void **)(&gesture_state)=dlsym(lib,"gtk_gesture_set_state");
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
  int bt, br, bb, bl, pt, pr, pb, pl; /* per-side border widths and leaf text padding, logical px * 100 */
  int clip, scroll_x;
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
  char *f[20]; int n=split_tabs(buf,f,20);
  int ok = n==20 && strcmp(f[0],"v2")==0
    && parse_color(f[1],&v->has_color,&v->color)==0
    && parse_color(f[2],&v->has_bg,&v->bg)==0
    && parse_color(f[3],&v->has_bc,&v->bc)==0;
  if (ok) {
    v->size100=atoi(f[4]); v->weight=atoi(f[5]); v->align=atoi(f[6]);
    v->radius100=atoi(f[7]); v->opacity1000=atoi(f[8]); v->bw100=bw100;
    v->bt=atoi(f[9]); v->br=atoi(f[10]); v->bb=atoi(f[11]); v->bl=atoi(f[12]);
    v->pt=atoi(f[13]); v->pr=atoi(f[14]); v->pb=atoi(f[15]); v->pl=atoi(f[16]);
    v->clip=atoi(f[17])!=0; v->scroll_x=atoi(f[18])!=0;
    if (v->bt<0) v->bt=0; if (v->br<0) v->br=0; if (v->bb<0) v->bb=0; if (v->bl<0) v->bl=0;
    if (v->pt<0) v->pt=0; if (v->pr<0) v->pr=0; if (v->pb<0) v->pb=0; if (v->pl<0) v->pl=0;
    size_t k=0;
    for (const char *c=f[19]; *c && k<sizeof v->family-1; c++) {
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
  n->align=align; n->has_align=1;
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
  void *prov=style_provider_for(outer,n->kind==9 || n->kind==6 ? n->inner : NULL,&n->provider);
  if (!prov) return -1;
  char css[4096]; int k=0; size_t cap=sizeof css;
  char col[48], bg[48], bc[48], fnt[512];
  int is_text = n->kind==2 || n->kind==3 || n->kind==5 || n->kind==7 || n->kind==8 || n->kind==9 || n->kind==11;
  css_font(fnt,sizeof fnt,v->size100,v->weight,v->family); fnt[sizeof fnt-1]=0;
  /* the node's box */
  const char *nn = n->kind==2 ? "label" : n->kind==3 || n->kind==8 ? "button" : n->kind==5 ? "entry" : n->kind==7 ? "checkbutton" : n->kind==6 || n->kind==9 ? "scrolledwindow" : n->kind==10 ? "image" : n->kind==11 ? "combobox" : n->kind==12 ? "progressbar" : n->kind==13 ? "scale" : ""; /* a container's event box: by class only */
  /* The theme restyles controls per state (:backdrop in an inactive window,
   * :hover, :active ...) with more specific selectors than a bare class, so the
   * same declarations are given for each state. */
  char sel[640];
  snprintf(sel,sizeof sel,"%s.luna-s%d,%s.luna-s%d:backdrop,%s.luna-s%d:hover,%s.luna-s%d:active,%s.luna-s%d:checked,%s.luna-s%d:focus",nn,n->id,nn,n->id,nn,n->id,nn,n->id,nn,n->id,nn,n->id);
  /* no theme transition: a style patch takes effect at once, like on the other backends */
  k+=snprintf(css+k,cap-(size_t)k,"%s{transition:none;",sel);
  if (v->has_bg && n->kind!=9) { css_color(bg,sizeof bg,v->bg); k+=snprintf(css+k,cap-(size_t)k,"background-color:%s;background-image:none;",bg); }
  int bt=0,br=0,bb=0,bl=0;
  if (v->has_bc && (v->bt|v->br|v->bb|v->bl)>0) {
    /* each side has its own width: borderBottomWidth alone paints only the bottom edge */
    bt=v->bt; br=v->br; bb=v->bb; bl=v->bl;
    css_color(bc,sizeof bc,v->bc);
    k+=snprintf(css+k,cap-(size_t)k,"border-style:solid;border-width:%.2fpx %.2fpx %.2fpx %.2fpx;border-color:%s;",bt/100.0,br/100.0,bb/100.0,bl/100.0,bc);
  }
  n->bt=bt; n->br=br; n->bb=bb; n->bl=bl; n->radius100=v->radius100;
  if (v->radius100>0) k+=snprintf(css+k,cap-(size_t)k,"border-radius:%.2fpx;",v->radius100/100.0);
  /* Leaf text padding: Taffy added it to the label's outer frame, so the CSS
   * box (background, border, radius) fills the frame and the text is inset by
   * the padding. The default-font measurement of a label has no CSS padding in
   * it (its probe is an unstyled GtkLabel), so nothing is counted twice. */
  if (n->kind==2) k+=snprintf(css+k,cap-(size_t)k,"padding:%.2fpx %.2fpx %.2fpx %.2fpx;",v->pt/100.0,v->pr/100.0,v->pb/100.0,v->pl/100.0);
  if (is_text && n->kind!=9) {
    if (v->has_color) { css_color(col,sizeof col,v->color); k+=snprintf(css+k,cap-(size_t)k,"color:%s;",col); }
    k+=snprintf(css+k,cap-(size_t)k,"%s",fnt);
  }
  k+=snprintf(css+k,cap-(size_t)k,"}");
  if (is_text && n->kind!=9 && v->has_color) {
    /* the base rule above also covers :disabled; keep a disabled control looking
     * disabled by dimming its text (the background stays: a disabled primary
     * button keeps its accent, which apps rely on) */
    css_color(col,sizeof col,(v->color&~255u)|((v->color&255u)/2));
    k+=snprintf(css+k,cap-(size_t)k,"%s.luna-s%d:disabled{color:%s;}",nn,n->id,col);
  }
  if (n->kind==8 && v->has_bg) {
    /* a pressed-in toggle stays distinguishable from an unpressed one: the base rule gives both the same background */
    k+=snprintf(css+k,cap-(size_t)k,"%s.luna-s%d:checked{box-shadow:inset 0 0 0 999px rgba(0,0,0,0.2);}",nn,n->id);
  }
  if (n->kind==6 && v->has_bg) {
    /* the layout inside a scroll area would cover its background */
    k+=snprintf(css+k,cap-(size_t)k,".luna-s%d-in{background-color:transparent;background-image:none;}",n->id);
  }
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
  if (n->kind==6 && n->widget) {
    /* horizontal scrolling is opt-in (overflowX: scroll); the scroller only shows when the content is wider */
    sw_policy(n->widget,v->scroll_x ? 1 : 2,0);
  }
  if (n->kind==10) refresh_image(n); /* the border and the radius decide how the pixels are fitted and clipped */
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
  if ((n->kind==9 || n->kind==6) && n->inner) {
    snprintf(cls,sizeof cls,"luna-s%d-in",n->id);
    style_add_class(widget_style_context(n->inner),cls);
  }
}
static void free_node(Node *n) {
  if (n->provider) g_object_unref_fn(n->provider);
  if (n->pixbuf) g_object_unref_fn(n->pixbuf);
  if (n->shown) g_object_unref_fn(n->shown);
  if (n->pulse) source_remove_fn(n->pulse);
  /* a context menu is a top level: destroy it with its node (a node whose
   * window went away has no menu left to touch) */
  if (n->menu) destroy(n->menu);
  free(n);
}

/* A container's deco starts fully transparent (an event box would otherwise
 * paint the theme's window colour over what is below it); a visual style with
 * a background replaces this through a more specific per-node rule. */
static void *transparent_provider;
static void style_transparent(Widget *w) {
  if (!transparent_provider) {
    transparent_provider=css_provider_new(); if (!transparent_provider) return;
    css_provider_load(transparent_provider,".luna-deco{background-color:transparent;background-image:none;}",-1,NULL);
  }
  /* below the application priority: any per-node rule wins */
  style_add_provider(widget_style_context(w),transparent_provider,300);
  style_add_class(widget_style_context(w),"luna-deco");
}
static void prepare_label(Widget *w) {
  label_wrap(w,1); label_wrap_mode(w,2);
  if (label_xalign) label_xalign(w,0.0f);
}
static void on_focus(Widget *w, int id) {
  signal_connect(w,"focus-in-event",(void (*)(void))on_focus_in,(void *)(intptr_t)id,NULL,0);
  signal_connect(w,"focus-out-event",(void (*)(void))on_focus_out,(void *)(intptr_t)id,NULL,0);
}

/* ---- Pointer interaction (protocol v8, set op 29) ----
 *
 * Containers are not GTK containers here: every node is a sibling in one
 * absolute layout, and a column/row is an event box ("deco") that sits under
 * the nodes that belong to it. A click on a label or image inside a card is
 * therefore a click on the deco's window (a label has no window of its own),
 * while a button or entry on top has its own window and keeps its clicks.
 * A label or image that is interactive gets an input-only event box laid over
 * it instead. The innermost interactive node under the pointer receives the
 * click; there is no bubbling to interactive ancestors.
 *
 * Hover is decided by geometry, not by the crossing events' details: moving
 * from a card onto a button inside it leaves the card's window (the button's
 * window is a sibling), but the pointer is still inside the card, so the card
 * stays hovered. Every windowed descendant of a hover-tracking node reports
 * its crossings to it for that reason. */
#define IA_CLICK 1
#define IA_DOUBLE 2
#define IA_HOVER 4
#define IA_PRESS 8
#define IA_DRAG 16
#define GDK_BUTTON_MASKS (256|512|4096|8192|32) /* press, release, enter, leave, motion while button 1 is down */

static int is_desc_of(Node *n, int root) {
  for (n=find(n->parent); n; n=find(n->parent)) if (n->id==root) return 1;
  return 0;
}
/* The widget whose window receives a node's own pointer events. */
static Widget *event_widget(Node *n) {
  if (n->kind==1 || n->kind==4) return n->deco;
  if (n->kind==6) return n->inner;
  return n->ev;
}
/* The input-only event box laid over a label or image (made when it becomes
 * interactive or focusable). */
static int ensure_ev(Node *n) {
  if (n->ev) return 0;
  if (!event_box_new || !event_box_visible_window) return -1;
  n->ev=event_box_new(); if (!n->ev) return -1;
  event_box_visible_window(n->ev,0);
  if (event_box_above_child) event_box_above_child(n->ev,1);
  fixed_put(n->host,n->ev,n->fx,n->fy);
  if (n->fwid>0 || n->fhei>0) { size_request(n->ev,n->fwid,n->fhei); widget_show(n->ev); }
  signal_connect(n->ev,"realize",(void (*)(void))on_realize_cursor,(void *)(intptr_t)n->id,NULL,0);
  return 0;
}
/* The widget of a container, label or image that holds keyboard focus. */
static Widget *focus_widget(Node *n) {
  if (n->kind==1 || n->kind==4) return n->deco;
  if (n->kind==6) return n->widget;
  if (n->kind==2 || n->kind==10) return n->ev;
  return NULL;
}
/* The node's rectangle in root coordinates; 0 when it is hidden or scrolled out of view. */
static int node_root_rect(Node *n, double *x0, double *y0, double *x1, double *y1) {
  Win *win=find_win(n->win_id); if (!win || !win->window) return 0;
  Widget *w = n->widget ? n->widget : n->deco; if (!w) w=n->ev; if (!w) return 0;
  if (widget_is_visible && !widget_is_visible(w)) return 0;
  void *gw=widget_get_window(win->window); if (!gw) return 0;
  int ox=0, oy=0; gdk_window_origin(gw,&ox,&oy);
  int tx=0, ty=0;
  if (!translate_coords(w,win->window,0,0,&tx,&ty)) return 0;
  Allocation a; get_allocation(w,&a);
  int ax0=tx, ay0=ty, ax1=tx+a.width, ay1=ty+a.height;
  for (Node *sc=find(n->parent); sc; sc=find(sc->parent)) {
    if (sc->kind!=6 || !sc->widget) continue;
    int sx=0, sy=0;
    if (!translate_coords(sc->widget,win->window,0,0,&sx,&sy)) return 0;
    Allocation sa; get_allocation(sc->widget,&sa);
    if (sx>ax0) ax0=sx;
    if (sy>ay0) ay0=sy;
    if (sx+sa.width<ax1) ax1=sx+sa.width;
    if (sy+sa.height<ay1) ay1=sy+sa.height;
  }
  *x0=ox+ax0; *y0=oy+ay0; *x1=ox+ax1; *y1=oy+ay1;
  return ax1>ax0 && ay1>ay0;
}
static void update_hover(Node *n, double rx, double ry) {
  if (!(n->interact & IA_HOVER)) return;
  double x0,y0,x1,y1;
  int inside = node_root_rect(n,&x0,&y0,&x1,&y1) && rx>=x0 && rx<x1 && ry>=y0 && ry<y1;
  if (inside && !n->hover) { n->hover=1; enqueue(21,n->id,0,0,NULL); }
  else if (!inside && n->hover) { n->hover=0; enqueue(22,n->id,0,0,NULL); }
}
static void update_hover_chain(Node *n, double rx, double ry) {
  for (; n; n=find(n->parent)) update_hover(n,rx,ry);
}
static int on_cross(Widget *w, CrossEvent *e, void *data) {
  (void)w;
  Node *n=find(ID(data)); if (!n) return 0;
  update_hover_chain(n,e->x_root,e->y_root);
  return 0;
}
static int on_ia_press(Widget *w, ButtonEvent *e, void *data) {
  (void)w;
  Node *n=find(ID(data));
  if (n && n->focusable && e->button==1) { Widget *fw=focus_widget(n); if (fw) grab_focus(fw); }
  if (!n || e->button!=1 || !(n->interact & (IA_CLICK|IA_DOUBLE|IA_PRESS|IA_DRAG))) return 0;
  n->pressed=1;
  n->prx=e->x_root; n->pry=e->y_root; n->ldx=0; n->ldy=0;
  n->dbl = e->type==5; /* GDK_2BUTTON_PRESS: the second press of a double click */
  if (n->interact & IA_PRESS) enqueue(23,n->id,0,0,NULL);
  return 1;
}
static int on_ia_release(Widget *w, ButtonEvent *e, void *data) {
  Node *n=find(ID(data));
  if (!n || e->button!=1 || !n->pressed) return 0;
  n->pressed=0;
  (void)w;
  double x0,y0,x1,y1;
  int inside = node_root_rect(n,&x0,&y0,&x1,&y1) && e->x_root>=x0 && e->x_root<x1 && e->y_root>=y0 && e->y_root<y1;
  if (n->interact & IA_PRESS) enqueue(24,n->id,0,0,NULL);
  if (inside) {
    if (n->dbl && (n->interact & IA_DOUBLE)) enqueue(20,n->id,0,0,NULL);
    else if (n->interact & IA_CLICK) enqueue(19,n->id,0,0,NULL);
  }
  n->dbl=0;
  /* the pointer may have been dragged off the node while the button was down */
  update_hover_chain(n,e->x_root,e->y_root);
  return 1;
}
/* Motion while the primary button is held (GDK implicit grab: the node's window gets it wherever the pointer goes). */
static int on_ia_motion(Widget *w, MotionEvent *e, void *data) {
  (void)w;
  Node *n=find(ID(data));
  if (!n || !n->pressed || !(n->interact & IA_DRAG)) return 0;
  int dx=(int)(e->x_root - n->prx), dy=(int)(e->y_root - n->pry);
  if (dx!=n->ldx || dy!=n->ldy) { n->ldx=dx; n->ldy=dy; enqueue(27,n->id,dx,dy,NULL); }
  return 1;
}
static void connect_cross_widget(Widget *w, int id) {
  if (!w) return;
  if (widget_add_events) widget_add_events(w,4096|8192);
  signal_connect(w,"enter-notify-event",(void (*)(void))on_cross,(void *)(intptr_t)id,NULL,0);
  signal_connect(w,"leave-notify-event",(void (*)(void))on_cross,(void *)(intptr_t)id,NULL,0);
}
/* Make `d` (a node below a hover-tracking one) report its crossings. */
static void connect_cross(Node *d) {
  if (d->xconn) return;
  d->xconn=1;
  connect_cross_widget(d->widget,d->id);
  connect_cross_widget(d->deco,d->id);
  if (d->inner && (d->kind==9 || d->kind==6)) connect_cross_widget(d->inner,d->id);
  connect_cross_widget(d->ev,d->id);
}
static void connect_descendants(Node *root) {
  for (Node *d=nodes; d; d=d->next) if (d->kind>0 && d!=root && is_desc_of(d,root->id)) connect_cross(d);
}
static int has_hover_ancestor(Node *n) {
  for (Node *a=find(n->parent); a; a=find(a->parent)) if (a->interact & IA_HOVER) return 1;
  return 0;
}
static int wire_interactive(Node *n) {
  if (n->wired) return 0;
  if (!widget_add_events || !event_box_visible_window) return -1;
  if (n->kind==2 || n->kind==10) {
    if (ensure_ev(n)!=0) return -1;
  }
  Widget *w=event_widget(n); if (!w) return -1;
  void *data=(void *)(intptr_t)n->id;
  widget_add_events(w,GDK_BUTTON_MASKS);
  signal_connect(w,"button-press-event",(void (*)(void))on_ia_press,data,NULL,0);
  signal_connect(w,"button-release-event",(void (*)(void))on_ia_release,data,NULL,0);
  signal_connect(w,"motion-notify-event",(void (*)(void))on_ia_motion,data,NULL,0);
  signal_connect(w,"enter-notify-event",(void (*)(void))on_cross,data,NULL,0);
  signal_connect(w,"leave-notify-event",(void (*)(void))on_cross,data,NULL,0);
  n->wired=1;
  return 0;
}
static int set_interactive(Node *n, int mask) {
  if (mask<0 || mask>31 || !(n->kind==1 || n->kind==4 || n->kind==6 || n->kind==2 || n->kind==10)) return -1;
  if (mask==n->interact) return 0;
  if (mask!=0 && wire_interactive(n)!=0) return -1;
  if (n->hover && !(mask & IA_HOVER)) { n->hover=0; enqueue(22,n->id,0,0,NULL); }
  if (n->pressed && !(mask & (IA_CLICK|IA_DOUBLE|IA_PRESS|IA_DRAG))) n->pressed=0;
  n->interact=mask;
  refresh_pass(n);
  if (mask & IA_HOVER) { connect_cross(n); connect_descendants(n); }
  return 0;
}

/* ---- Protocol v10: keyboard focus on containers, timers, window commands ---- */
static int on_focus_press(Widget *w, ButtonEvent *e, void *data) {
  Node *n=find(ID(data));
  if (n && n->focusable && e->button==1) grab_focus(w);
  return 0;
}
/* Op 37: a container, label or image takes keyboard focus (click and Focus).
 * The native controls always do. */
static int set_focusable(Node *n, int on) {
  static void (*can_focus)(Widget *,int);
  if (!can_focus) *(void **)(&can_focus)=dlsym(lib,"gtk_widget_set_can_focus");
  if (!can_focus || !widget_add_events) return -1;
  if (!(n->kind==1 || n->kind==2 || n->kind==4 || n->kind==6 || n->kind==10)) return (n->kind>0) ? 0 : -1;
  if (on && ((n->kind==2 || n->kind==10) ? ensure_ev(n) : 0)!=0) return -1;
  Widget *w=focus_widget(n);
  if (!w) return on ? -1 : 0;
  can_focus(w,on!=0);
  if (on && !n->fwired) {
    n->fwired=1;
    on_focus(w,n->id);
    widget_add_events(w,256|512); /* GDK_BUTTON_PRESS_MASK | GDK_BUTTON_RELEASE_MASK */
    signal_connect(w,"button-press-event",(void (*)(void))on_focus_press,(void *)(intptr_t)n->id,NULL,0);
  }
  n->focusable=on!=0;
  refresh_pass(n);
  return 0;
}

/* ---- Files dropped on a window (text/uri-list) ---- */
static int hexv(int c) { return c>='0'&&c<='9' ? c-'0' : c>='a'&&c<='f' ? c-'a'+10 : c>='A'&&c<='F' ? c-'A'+10 : -1; }
/* A local path from a `file:` URI (RFC 8089): the host must be empty or
 * `localhost`, %XX is decoded; NULL for anything else (a remote host, a bad
 * escape, a NUL or a line break in the name). Caller frees. */
static char *file_uri_to_path(const char *uri) {
  if (strncmp(uri,"file://",7)!=0) return NULL;
  const char *p=uri+7;
  if (strncmp(p,"localhost/",10)==0) p+=9;
  else if (*p!='/') return NULL;
  size_t n=strlen(p);
  char *out=malloc(n+1); if (!out) return NULL;
  size_t k=0;
  for (; *p && *p!='?' && *p!='#'; p++) {
    int c=(unsigned char)*p;
    if (c=='%') {
      int h=hexv((unsigned char)p[1]), l=h>=0 ? hexv((unsigned char)p[2]) : -1;
      if (h<0 || l<0) { free(out); return NULL; }
      c=h*16+l; p+=2;
    }
    if (c==0 || c=='\n' || c=='\r') { free(out); return NULL; }
    out[k++]=(char)c;
  }
  out[k]=0;
  return out;
}
/* Parse a text/uri-list body and report the local files in it as one event. */
static int handle_uri_list(int win_id, const char *data, int len) {
  if (!data || len<=0) return 0;
  char *copy=malloc((size_t)len+1); if (!copy) return 0;
  memcpy(copy,data,(size_t)len); copy[len]=0;
  size_t cap=(size_t)len+1, used=0; char *joined=calloc(cap,1);
  if (!joined) { free(copy); return 0; }
  int count=0;
  char *save=NULL;
  for (char *line=strtok_r(copy,"\r\n",&save); line; line=strtok_r(NULL,"\r\n",&save)) {
    if (line[0]=='#') continue;
    char *path=file_uri_to_path(line);
    if (!path) continue;
    size_t pl=strlen(path);
    if (used+pl+2>cap) { free(path); break; }
    if (count) joined[used++]='\n';
    memcpy(joined+used,path,pl); used+=pl; joined[used]=0;
    free(path); count++;
  }
  if (count) enqueue(26,win_id,0,0,joined);
  free(joined); free(copy);
  return count;
}
static void on_drag_data(Widget *w, void *ctx, int x, int y, void *sel, unsigned info, unsigned time, void *data) {
  (void)w; (void)ctx; (void)x; (void)y; (void)info; (void)time;
  if (!sel_get_data || !sel_get_length) return;
  handle_uri_list(ID(data),(const char *)sel_get_data(sel),sel_get_length(sel));
}
static void accept_file_drops(Win *win) {
  if (!drag_dest_set || !win->window) return;
  static const TargetEntry targets[1]={{"text/uri-list",0,0}};
  drag_dest_set(win->window,7 /* GTK_DEST_DEFAULT_ALL */,targets,1,2 /* GDK_ACTION_COPY */);
  signal_connect(win->window,"drag-data-received",(void (*)(void))on_drag_data,(void *)(intptr_t)win->id,NULL,0);
}

/* ---- Open a URL or path with the system's default handler (set op 32) ---- */
static int ext_has_ctl(const char *s) { for (; *s; s++) if ((unsigned char)*s<32 || (unsigned char)*s==127) return 1; return 0; }
static int ext_blocked_ext(const char *t) {
  static const char *bad[]={"exe","bat","cmd","com","scr","msi","ps1","vbs","vbe","wsf","jar","lnk","pif","app","command","sh","desktop","reg","hta","cpl","dll",NULL};
  size_t end=strcspn(t,"?#");
  while (end>0 && (t[end-1]=='.' || t[end-1]==' ')) end--;
  long dot=-1, sep=-1;
  for (size_t i=0; i<end; i++) { if (t[i]=='.') dot=(long)i; else if (t[i]=='/' || t[i]=='\\') sep=(long)i; }
  if (dot<0 || dot<sep) return 0;
  char ext[16]; size_t k=0;
  for (size_t i=(size_t)dot+1; i<end && k<sizeof ext-1; i++) ext[k++]=(char)tolower((unsigned char)t[i]);
  if (end-(size_t)dot-1>=sizeof ext) return 0;
  ext[k]=0;
  for (int i=0; bad[i]; i++) if (strcmp(ext,bad[i])==0) return 1;
  return 0;
}
/* The host-side twin of core.is_safe_external_target. */
static int external_target_ok(const char *t) {
  size_t n=strlen(t);
  if (n==0 || n>8192 || ext_has_ctl(t) || t[0]==' ' || t[n-1]==' ') return 0;
  size_t i=0; int scheme=0;
  if (isalpha((unsigned char)t[0])) {
    for (i=1; t[i] && (isalnum((unsigned char)t[i]) || t[i]=='+' || t[i]=='-' || t[i]=='.'); i++) {}
    if (t[i]==':' && !(i==1 && (t[2]==0 || t[2]=='/' || t[2]=='\\'))) scheme=1;
  }
  if (!scheme) return t[0]!='-' && !ext_blocked_ext(t);
  if (i==4 && strncasecmp(t,"http",4)==0) return strncmp(t+4,"://",3)==0 && t[7] && t[7]!='/' && t[7]!='?' && t[7]!='#';
  if (i==5 && strncasecmp(t,"https",5)==0) return strncmp(t+5,"://",3)==0 && t[8] && t[8]!='/' && t[8]!='?' && t[8]!='#';
  if (i==6 && strncasecmp(t,"mailto",6)==0) return t[7]!=0;
  if (i==4 && strncasecmp(t,"file",4)==0) return strncasecmp(t,"file://",7)==0 && t[7] && !ext_blocked_ext(t);
  return 0;
}
static char last_external[8200];
/* A local path as a file: URI (percent-encoding everything but unreserved characters and `/`). */
static char *path_to_uri(const char *path) {
  char cwd[4096]; cwd[0]=0;
  int rel = path[0]!='/';
  if (rel && !getcwd(cwd,sizeof cwd)) return NULL;
  size_t cap=(strlen(cwd)+strlen(path))*3+16;
  char *out=malloc(cap); if (!out) return NULL;
  size_t k=0; memcpy(out,"file://",7); k=7;
  const char *parts[3]={rel ? cwd : "", rel ? "/" : "", path};
  for (int pi=0; pi<3; pi++) for (const char *p=parts[pi]; *p; p++) {
    unsigned char c=(unsigned char)*p;
    if (isalnum(c) || c=='/' || c=='-' || c=='_' || c=='.' || c=='~') out[k++]=(char)c;
    else k+=(size_t)snprintf(out+k,cap-k,"%%%02X",c);
  }
  out[k]=0; return out;
}
#include <sys/types.h>
#include <sys/wait.h>
#include <signal.h>
static void spawn_xdg_open(const char *target) {
  pid_t pid=fork();
  if (pid<0) return;
  if (pid==0) {
    pid_t g=fork();
    if (g!=0) _exit(0); /* the grandchild is reparented: no zombie to reap */
    execlp("xdg-open","xdg-open",target,(char *)NULL);
    _exit(127);
  }
  int st; waitpid(pid,&st,0);
}
static int open_external(const char *target) {
  if (!external_target_ok(target)) return -1;
  snprintf(last_external,sizeof last_external,"%s",target);
  const char *off=getenv("LUNA_DISABLE_EXTERNAL_OPEN");
  if (off && *off && strcmp(off,"0")!=0) return 0; /* tests: validated and recorded, never launched */
  char *uri=NULL;
  const char *use=target;
  int is_url = strncasecmp(target,"http://",7)==0 || strncasecmp(target,"https://",8)==0 || strncasecmp(target,"mailto:",7)==0 || strncasecmp(target,"file://",7)==0;
  if (!is_url) { uri=path_to_uri(target); if (!uri) return 0; use=uri; }
  Win *w=find_win(0);
  void *err=NULL;
  int ok = show_uri_on_window ? show_uri_on_window(w ? w->window : NULL,use,0,&err) : 0;
  if (err) g_error_free_fn(err);
  if (!ok) spawn_xdg_open(use);
  free(uri);
  return 0; /* best effort: a missing handler must not close the application */
}


/* ---- System tray and notifications (protocol v9, set ops 33..36) ----
 *
 * The tray is a GtkStatusIcon (deprecated in GTK 3.14 but still shipped by
 * every GTK 3; the symbols are looked up at run time like everything else
 * here). Without a tray manager (a bare Xvfb session, GNOME without the
 * AppIndicator extension) the icon simply is not embedded: the patches are
 * still accepted and nothing is shown, which is the documented behaviour.
 * Notifications go through the `notify-send` tool when it exists. */
static void *tray_icon=NULL;
static Widget *tray_menu=NULL;
static int tray_menu_items=0, tray_has_image=0, tray_clicks=0;
static unsigned long tray_sig_activate=0, tray_sig_popup=0;
static char last_notify[8400];
static int notify_count=0, notify_spawned=0;
static char tray_text[512];
static void on_tray_activate(void *icon, void *data) { (void)icon; (void)data; tray_clicks++; enqueue(28,0,0,0,NULL); }
static void on_tray_popup(void *icon, unsigned button, unsigned time, void *data) {
  (void)data;
  if (!tray_menu || tray_menu_items==0) return;
  if (menu_popup_legacy) menu_popup_legacy(tray_menu,NULL,NULL,status_icon_position_menu,icon,button,time);
  else if (menu_popup_at_pointer) menu_popup_at_pointer(tray_menu,NULL);
}
static void tray_clear_menu(void) {
  if (tray_menu) { destroy(tray_menu); tray_menu=NULL; }
  tray_menu_items=0;
}
static void tray_destroy(void) {
  if (tray_icon) {
    if (status_icon_visible) status_icon_visible(tray_icon,0);
    if (signal_disconnect) {
      if (tray_sig_activate) signal_disconnect(tray_icon,tray_sig_activate);
      if (tray_sig_popup) signal_disconnect(tray_icon,tray_sig_popup);
    }
    g_object_unref_fn(tray_icon);
    tray_icon=NULL;
  }
  tray_sig_activate=tray_sig_popup=0;
  tray_clear_menu();
  tray_has_image=0;
}
/* a=title length, b=tooltip length, id=menu text length; payload title,tooltip,menu. */
static int tray_set(int menu_len,int title_len,int tip_len,const unsigned char *text,int len) {
  if (title_len<0 || tip_len<0 || menu_len<0 || (long)title_len+tip_len+menu_len!=len) return -1;
  char *title=copy_text(text,title_len); if (!title) return -1;
  char *tip=copy_text(text+title_len,tip_len); if (!tip) { free(title); return -1; }
  char *menu=copy_text(text+title_len+tip_len,menu_len); if (!menu) { free(title); free(tip); return -1; }
  int rc=0;
  if (!status_icon_new) rc=0; /* no GtkStatusIcon in this GTK: accepted, nothing shown */
  else {
    if (!tray_icon) {
      tray_icon=status_icon_new();
      if (!tray_icon) { rc=0; goto done; } /* quiet: no tray available */
      if (status_icon_icon_name) status_icon_icon_name(tray_icon,"application-x-executable");
      tray_sig_activate=signal_connect(tray_icon,"activate",(void (*)(void))on_tray_activate,NULL,NULL,0);
      tray_sig_popup=signal_connect(tray_icon,"popup-menu",(void (*)(void))on_tray_popup,NULL,NULL,0);
      tray_has_image=0;
    }
    if (status_icon_title) status_icon_title(tray_icon,title);
    if (status_icon_tooltip) status_icon_tooltip(tray_icon,*tip ? tip : title);
    if (status_icon_visible) status_icon_visible(tray_icon,1);
    tray_clear_menu();
    if (*menu) {
      Widget *m=menu_new();
      if (m) {
        char *p=menu;
        while (*p) {
          char *nl=strchr(p,'\n'); if (nl) *nl=0;
          tray_menu_items+=append_menu_line(m,p);
          if (!nl) break;
          p=nl+1;
        }
        show_all(m);
        tray_menu=m;
      }
    }
  }
  snprintf(tray_text,sizeof tray_text,"%s",title);
done:
  free(title); free(tip); free(menu);
  return rc;
}
static int tray_set_icon(int w,int h,const unsigned char *rgba,int len) {
  if (!tray_icon) return 0;
  if (w==0) { /* back to the generic icon */
    if (status_icon_icon_name) status_icon_icon_name(tray_icon,"application-x-executable");
    tray_has_image=0; return 0;
  }
  if (w<0 || h<0 || (long)w*h*4!=len || !status_icon_pixbuf) return -1;
  void *pb=pixbuf_new(0,1,8,w,h); if (!pb) return -1;
  unsigned char *dst=pixbuf_pixels(pb); int stride=pixbuf_rowstride(pb);
  for (int y=0; y<h; y++) memcpy(dst+(size_t)y*stride,rgba+(size_t)y*w*4,(size_t)w*4);
  status_icon_pixbuf(tray_icon,pb);
  g_object_unref_fn(pb);
  tray_has_image=1;
  return 0;
}
static int on_path(const char *tool) {
  const char *path=getenv("PATH"); if (!path) return 0;
  char buf[4096];
  for (const char *p=path; *p; ) {
    const char *e=strchr(p,':'); size_t n=e ? (size_t)(e-p) : strlen(p);
    if (n+strlen(tool)+2<sizeof buf) {
      memcpy(buf,p,n); buf[n]=0;
      snprintf(buf+n,sizeof buf-n,"%s%s",n ? "/" : "./",tool);
      if (access(buf,X_OK)==0) return 1;
    }
    if (!e) break;
    p=e+1;
  }
  return 0;
}
static void spawn_notify_send(const char *title,const char *body) {
  pid_t pid=fork();
  if (pid<0) return;
  if (pid==0) {
    pid_t g=fork();
    if (g!=0) _exit(0); /* reparented: no zombie to reap, never blocks the loop */
    int dn=open("/dev/null",O_RDWR);
    if (dn>=0) { dup2(dn,0); dup2(dn,1); dup2(dn,2); if (dn>2) close(dn); }
    execlp("notify-send","notify-send","-a","Luna Native","--",title,body,(char *)NULL);
    _exit(127);
  }
  int st; waitpid(pid,&st,0);
}
static int notify_show(int title_len,const unsigned char *text,int len) {
  if (title_len<=0 || title_len>len) return -1;
  char *title=copy_text(text,title_len); if (!title) return -1;
  char *body=copy_text(text+title_len,len-title_len); if (!body) { free(title); return -1; }
  snprintf(last_notify,sizeof last_notify,"%s\n%s",title,body);
  notify_count++;
  const char *off=getenv("LUNA_DISABLE_NOTIFY");
  if (!(off && *off && strcmp(off,"0")!=0) && on_path("notify-send")) { spawn_notify_send(title,body); notify_spawned++; }
  free(title); free(body);
  return 0; /* best effort: no notification service is not an error */
}

static Widget *host_layout(Node *p, int win_id) {
  while (p) { if (p->kind==6) return p->inner; p=find(p->parent); }
  Win *win=find_win(win_id);
  return win ? win->surface : NULL;
}

int luna_gtk_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
  if (!wins || id<=0 || index<0 || find(id) || kind<1 || kind>13) return -1;
  Node *p=NULL; int win_id=0;
  if (parent<=0) {
    win_id=-parent;
    if (!find_win(win_id)) return -1;
    for (Node *x=nodes; x; x=x->next) if (x->parent==parent) return -1;
  } else {
    p=find(parent);
    if (!p || (p->kind!=1 && p->kind!=4 && p->kind!=6)) return -1;
    win_id=p->win_id;
    int children=0; for (Node *x=nodes; x; x=x->next) if (x->kind>0 && x->parent==parent) children++;
    if (index>children) return -1; /* any position up to the end; the layout is absolute, order is bookkeeping */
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
      /* GtkEntry asks for ~150px by default and a size request can only grow a
       * widget, never shrink it: drop that minimum so a narrow <Input> fits */
      entry_width_chars(w,0);
      entry_set(w,s);
      signal_connect(w,"changed",(void (*)(void))on_changed,data,NULL,0);
      signal_connect(w,"notify::cursor-position",(void (*)(void))on_entry_selection,data,NULL,0);
      signal_connect(w,"notify::selection-bound",(void (*)(void))on_entry_selection,data,NULL,0);
      signal_connect(w,"preedit-changed",(void (*)(void))on_preedit,data,NULL,0);
      signal_connect(w,"activate",(void (*)(void))on_activate,data,NULL,0);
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
  case 10: w=image_new(); break;
  case 11:
    w=combo_new();
    if (w) { signal_connect(w,"changed",(void (*)(void))on_combo_changed,data,NULL,0); on_focus(w,id); }
    break;
  case 12: w=progress_new(); break;
  case 13:
    w=scale_new(0,0.0,10000.0,1.0);
    if (w) {
      scale_draw_value(w,0); range_round(w,0);
      signal_connect(w,"value-changed",(void (*)(void))on_range_changed,data,NULL,0);
      on_focus(w,id);
      n->ticks=10000;
    }
    break;
  default: break;
  }
  free(s);
  if (!w && kind!=1 && kind!=4) { free(n); return -1; }
  n->id=id; n->parent=parent; n->kind=kind; n->win_id=win_id; n->widget=w; n->inner=inner;
  n->host=host_layout(p,win_id); n->next=nodes; nodes=n;
  if (!w && (kind==1 || kind==4)) {
    /* an event box (no box), so the container can own a mouse cursor */
    n->deco=event_box_new();
    if (n->deco) {
      style_transparent(n->deco);
      signal_connect(n->deco,"realize",(void (*)(void))on_realize_cursor,data,NULL,0);
      fixed_put(n->host,n->deco,0,0); widget_show(n->deco);
    }
  }
  tag_node_classes(n);
  if (w) {
    Widget *cw = kind==9 ? inner : w;
    signal_connect(cw,"realize",(void (*)(void))on_realize_cursor,data,NULL,0);
    fixed_put(n->host,w,0,0); show_all(w);
  }
  if (has_hover_ancestor(n)) connect_cross(n);
  Win *win=find_win(win_id);
  if (win && win->window && !win->shown) { win->shown=1; show_all(win->window); } /* once: later nodes show themselves */
  return 0;
}

int luna_gtk_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if (!n || n->kind==1 || n->kind==4 || n->kind==6) return -1;
  if (n->kind>=10) return 0; /* image, select, progress and slider show no text */
  char *s=copy_text(text,len); if (!s) return -1;
  suppress_change=1;
  if (n->kind==2) label_set(n->widget,s);
  else if (n->kind==3 || n->kind==7 || n->kind==8) { button_set(n->widget,s); if (n->has_align) set_text_align(n,n->align); } /* the label may be rebuilt */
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
    } else if (cur_sub) {
      append_menu_line(cur_sub,p);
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
    else if (is_node_event(e->kind) && e->id) {
      Node *n=find(e->id);
      if (n && n->kind<0) drop=1;
    }
    if (drop) { *event=e->next; free(e->text); free(e); }
    else { tail=e; event=&e->next; }
  }
  Node **p=&nodes;
  while (*p) { Node *n=*p; if (n->kind<0) { *p=n->next; free_node(n); } else p=&n->next; }
}

/* ---- Protocol v10 ops 37..45 ---- */
typedef struct { int min_width,min_height,max_width,max_height,base_width,base_height,width_inc,height_inc; double min_aspect,max_aspect; int win_gravity; } Geometry;
static int on_timer(void *data) { enqueue(30,ID(data),0,0,NULL); return 0; }
/* The usable area of the primary monitor, logical px; 0 on success. */
static int work_area(Allocation *r) {
  void *disp=gdk_display_default();
  void *(*primary)(void *)=(void *(*)(void *))dlsym(gdk,"gdk_display_get_primary_monitor");
  void *(*nth)(void *,int)=(void *(*)(void *,int))dlsym(gdk,"gdk_display_get_monitor");
  void (*area)(void *,Allocation *)=(void (*)(void *,Allocation *))dlsym(gdk,"gdk_monitor_get_workarea");
  void *mon=NULL;
  if (disp && primary) mon=primary(disp);
  if (!mon && disp && nth) mon=nth(disp,0);
  if (mon && area) { memset(r,0,sizeof *r); area(mon,r); if (r->width>0 && r->height>0) return 0; }
  int (*sw)(void)=(int (*)(void))dlsym(gdk,"gdk_screen_width");
  int (*sh)(void)=(int (*)(void))dlsym(gdk,"gdk_screen_height");
  if (sw && sh && sw()>0 && sh()>0) { r->x=0; r->y=0; r->width=sw(); r->height=sh(); return 0; }
  return -1;
}
/* Size limits are on the content (the surface); the menu bar sits above it. */
static void apply_limits(Win *w) {
  static void (*hints)(Widget *,Widget *,Geometry *,int);
  if (!hints) *(void **)(&hints)=dlsym(lib,"gtk_window_set_geometry_hints");
  if (!hints || !w->window) return;
  int bar=0;
  if (w->menubar) { int mh=0,nh=0; pref_height(w->menubar,&mh,&nh); bar=mh; }
  Geometry g; memset(&g,0,sizeof g);
  int mask=0;
  if (w->minw>0 || w->minh>0) { g.min_width=w->minw; g.min_height=w->minh>0 ? w->minh+bar : 0; mask|=2; }
  if (w->maxw>0 || w->maxh>0) {
    g.max_width=w->maxw>0 ? w->maxw : 0x7fff;
    g.max_height=w->maxh>0 ? w->maxh+bar : 0x7fff;
    mask|=4;
  }
  hints(w->window,NULL,&g,mask);
}
static int v10_set(int op,int id,int a,int b) {
  if (op==38) { /* blur */
    static void (*set_focus)(Widget *,Widget *);
    if (!set_focus) *(void **)(&set_focus)=dlsym(lib,"gtk_window_set_focus");
    if (!set_focus) return -1;
    for (Win *w=wins; w; w=w->next) if (w->window) set_focus(w->window,NULL);
    return 0; }
  if (op==39) { /* set-timer: id = tag, a = delay ms */
    if (id<=0 || a<0) return -1;
    return timeout_add_fn((unsigned)a,on_timer,(void *)(intptr_t)id) ? 0 : -1; }
  if (op==37) { Node *n=find(id); return n ? set_focusable(n,a) : -1; }
  Win *w=find_win(id); if (!w || !w->window) return -1;
  switch (op) {
  case 40: { /* focus-window */
    void (*present)(Widget *)=(void (*)(Widget *))dlsym(lib,"gtk_window_present");
    if (!present) return -1;
    present(w->window); return 0; }
  case 41: if (a<0 || b<0) return -1; w->minw=a; w->minh=b; apply_limits(w); return 0;
  case 42: if (a<0 || b<0) return -1; w->maxw=a; w->maxh=b; apply_limits(w); return 0;
  case 43: {
    void (*mv)(Widget *,int,int)=(void (*)(Widget *,int,int))dlsym(lib,"gtk_window_move");
    if (!mv) return -1;
    mv(w->window,a,b); return 0; }
  case 44: {
    void (*mv)(Widget *,int,int)=(void (*)(Widget *,int,int))dlsym(lib,"gtk_window_move");
    void (*gsize)(Widget *,int *,int *)=(void (*)(Widget *,int *,int *))dlsym(lib,"gtk_window_get_size");
    Allocation r;
    if (!mv || !gsize || work_area(&r)!=0) return -1;
    int ww=0,wh=0; gsize(w->window,&ww,&wh);
    int x=r.x+(r.width-ww)/2, y=r.y+(r.height-wh)/2;
    if (x<r.x) x=r.x;
    if (y<r.y) y=r.y;
    mv(w->window,x,y); return 0; }
  case 45: {
    void (*above)(Widget *,int)=(void (*)(Widget *,int))dlsym(lib,"gtk_window_set_keep_above");
    if (!above) return -1;
    above(w->window,a!=0); return 0; }
  }
  return -1;
}

/* op: 1 checked, 2 enabled, 3 focus, 4 selection, 5 scroll-to, 6 cursor,
 * 7 open-window, 8 close-window, 9 set-title, 10 set-icon, 11 set-menu,
 * 12 set-clipboard, 13 read-clipboard, 14 open-file, 15 save-file, 16 message,
 * 17 set-window-size, 18 set-visual-style, 19 set-measure-font,
 * 20 set-image, 21 set-image-fit, 22 set-options, 23 set-selected,
 * 24 set-progress, 25 set-slider-ticks, 26 set-slider-position,
 * 27 set-context-menu, 28 move, 29 set-interactive, 30 set-placeholder,
 * 31 set-password, 32 open-external, 33 set-tray, 34 set-tray-icon,
 * 35 remove-tray, 36 notify, 37 set-focusable, 38 blur, 39 set-timer,
 * 40 focus-window, 41 set-window-min-size, 42 set-window-max-size,
 * 43 set-window-position, 44 center-window, 45 set-always-on-top */
int luna_gtk_set(int op,int id,int a,int b,const unsigned char *text,int len) {
  if (op>=29 && op<=31) {
    Node *n=find(id); if (!n) return -1;
    switch (op) {
    case 29: return set_interactive(n,a);
    case 30: { /* placeholder (the hint of an empty single-line input) */
      if (n->kind!=5) return -1;
      char *t=copy_text(text,len); if (!t) return -1;
      if (entry_placeholder) entry_placeholder(n->widget,t);
      free(t); return 0; }
    case 31: /* password: show bullets instead of the characters */
      if (n->kind!=5 || (a!=0 && a!=1)) return -1;
      if (entry_visibility) entry_visibility(n->widget,a==0);
      return 0;
    }
  }
  if (op>=37 && op<=45) return v10_set(op,id,a,b);
  if (op>=33 && op<=36) {
    switch (op) {
    case 33: return tray_set(id,a,b,text,len);
    case 34: return tray_set_icon(a,b,text,len);
    case 35: tray_destroy(); return 0;
    default: return notify_show(id,text,len);
    }
  }
  if (op==32) { /* open-external */
    char *t=copy_text(text,len); if (!t) return -1;
    int rc=open_external(t); free(t); return rc; }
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
      if (n->kind==2 || n->kind==1 || n->kind==4 || n->kind==6 || n->kind==10) {
        Widget *fw=n->focusable ? focus_widget(n) : NULL;
        if (!fw) return n->kind==10 && n->widget ? (grab_focus(n->widget),0) : -1;
        grab_focus(fw); return 0;
      }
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
      suppress_change=1;
      adj_set(sw_hadj(n->widget),(double)a); adj_set(sw_vadj(n->widget),(double)b);
      suppress_change=0; return 0;
    case 6:
      if (a<0 || a>7) return -1;
      n->cursor=a; apply_cursor_node(n); refresh_pass(n); return 0;
    }
  }
  if (op>=20 && op<=28) {
    Node *n=find(id); if (!n) return -1;
    switch (op) {
    case 20: if (n->kind!=10) return -1; return set_image(n,a,b,text,len);
    case 21:
      if (n->kind!=10 || a<0 || a>3) return -1;
      n->fit=a; refresh_image(n); return 0;
    case 22: { /* options joined by newlines; a = how many */
      if (n->kind!=11 || a<0) return -1;
      char *buf=copy_text(text,len); if (!buf) return -1;
      suppress_change=1;
      combo_remove_all(n->widget);
      char *p=buf;
      for (int i=0; i<a; i++) {
        char *nl=strchr(p,'\n'); if (nl) *nl=0;
        combo_append(n->widget,p);
        if (!nl) break;
        p=nl+1;
      }
      suppress_change=0;
      free(buf); return 0; }
    case 23:
      if (n->kind!=11) return -1;
      suppress_change=1; combo_set_active(n->widget,a); suppress_change=0; return 0;
    case 24:
      if (n->kind!=12 || a<0 || a>10000) return -1;
      n->indeterminate=b!=0;
      progress_fraction(n->widget,a/10000.0);
      if (b && !n->pulse) n->pulse=timeout_add_fn(80,on_pulse,(void *)(intptr_t)id);
      else if (!b && n->pulse) { source_remove_fn(n->pulse); n->pulse=0; }
      return 0;
    case 25:
      if (n->kind!=13 || a<1) return -1;
      n->ticks=a;
      suppress_change=1;
      range_set_range(n->widget,0.0,(double)a);
      range_increments(n->widget,a>=1000 ? a/100 : 1,a>=10 ? a/10 : 1);
      suppress_change=0; return 0;
    case 26:
      if (n->kind!=13) return -1;
      suppress_change=1; range_set_value(n->widget,(double)a); suppress_change=0; return 0;
    case 27: return set_context_menu(n,text,len);
    case 28: { /* move: order is bookkeeping here (placement is absolute) */
      if (n->parent!=a) return -1;
      if (n->parent<=0) return b==0 ? 0 : -1;
      int siblings=0; for (Node *x=nodes; x; x=x->next) if (x->kind>0 && x->parent==a) siblings++;
      return (b>=0 && b<siblings) ? 0 : -1; }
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
    w->shown=1; show_all(w->window);
    return 0; }
  case 8: { /* close-window */
    if (id<=0) return -1;
    Win **pp=&wins;
    while (*pp && (*pp)->id!=id) pp=&(*pp)->next;
    if (!*pp) return -1;
    Win *w=*pp; *pp=w->next;
    remove_nodes_for_window(id);
    if (w->gesture) g_object_unref_fn(w->gesture);
    if (w->window) destroy(w->window);
    free(w);
    return 0; }
  case 9: { /* set-title */
    Win *w=find_win(id); if (!w || !w->window) return -1;
    char *t=copy_text(text,len); if (!t) return -1;
    title_set(w->window,t); free(t); return 0; }
  case 17: { /* set-window-size: a=width, b=height (logical px) */
    Win *w=find_win(id); if (!w || !w->window || a<=0 || b<=0) return -1;
    int bar=0;
    if (w->menubar) { int mh=0,nh=0; pref_height(w->menubar,&mh,&nh); bar=mh; } /* the bar sits above the surface: the surface stays a x b */
    window_size(w->window,a,b+bar);   /* before the window is shown */
    window_resize(w->window,a,b+bar); /* once it is shown */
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
    Node *n=(is_node_event(e->kind) && e->id) ? find(e->id) : NULL;
    if (n && n->kind<0) { *event=e->next; free(e->text); free(e); }
    else { tail=e; event=&e->next; }
  }
  for (Node *n=nodes; n; n=n->next) {
    Widget *outer = n->widget ? n->widget : n->deco;
    if (n->kind>=0 || (!outer && !n->ev)) continue;
    int covered=0;
    for (Node *a=find(n->parent); a; a=find(a->parent)) if (a->kind<0 && a->widget) { covered=1; break; }
    if (!covered) { if (outer) destroy(outer); if (n->ev) destroy(n->ev); }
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
  if (kind==6 || kind==7) { Allocation r; return work_area(&r)==0 ? (kind==6 ? r.width : r.height) : 0; }
  Win *w=find_win(win_id);
  if (!w) return kind==2 ? 100 : 0;
  if (kind==0) return w->width;
  if (kind==1) return w->height;
  if (kind==2) { int f=w->window ? scale_factor(w->window) : 1; return (f>0 ? f : 1)*100; }
  if (kind==4 || kind==5) {
    int x=0,y=0;
    if (w->window && window_get_pos) window_get_pos(w->window,&x,&y);
    return kind==4 ? x : y;
  }
  return 0;
}
int luna_gtk_scale(void) { return luna_gtk_metric(0,2); }
int luna_gtk_measure(int kind,const unsigned char *text,int len,int max_width) {
  if (!wins || (kind!=2 && kind!=3 && kind!=5 && kind!=7 && kind!=8 && kind!=11 && kind!=12 && kind!=13)) return -1;
  char *s=copy_text(text,len); if (!s) return -1;
  Widget *w=NULL; int minw=0,natw=0,minh=0,nath=0;
  if (kind>=12) {
    /* a progress bar and a slider have a native height but take their width
     * from the layout (160 by default) */
    if (kind==12) {
      if (!probe_progress) { probe_progress=progress_new(); if (probe_progress) widget_show(probe_progress); }
      w=probe_progress;
    } else {
      if (!probe_scale) { probe_scale=scale_new(0,0.0,10000.0,1.0); if (probe_scale) { scale_draw_value(probe_scale,0); widget_show(probe_scale); } }
      w=probe_scale;
    }
    free(s); if (!w) return -1;
    pref_width(w,&minw,&natw);
    pref_height_for_width(w,natw,&minh,&nath);
    measured_height=nath;
    return 160;
  }
  if (kind==2) { if (!probe_label) { probe_label=label_new(""); if (probe_label) { prepare_label(probe_label); widget_show(probe_label); } } w=probe_label; if (w) label_set(w,s); }
  else if (kind==3) { if (!probe_button) { probe_button=button_new(""); if (probe_button) widget_show(probe_button); } w=probe_button; if (w) button_set(w,s); }
  else if (kind==11) {
    /* a select is as wide as its longest option (and measures in a styled font like the text controls) */
    if (!probe_combo) { probe_combo=combo_new(); if (probe_combo) widget_show(probe_combo); }
    w=probe_combo; if (w) { suppress_change=1; combo_remove_all(w); combo_append(w,s); combo_set_active(w,0); suppress_change=0; }
  }
  else if (kind==7) { if (!probe_check) { probe_check=check_new(""); if (probe_check) widget_show(probe_check); } w=probe_check; if (w) button_set(w,s); }
  else if (kind==8) { if (!probe_toggle) { probe_toggle=toggle_new(""); if (probe_toggle) widget_show(probe_toggle); } w=probe_toggle; if (w) button_set(w,s); }
  else { if (!probe_entry) { probe_entry=entry_new(); if (probe_entry) widget_show(probe_entry); } w=probe_entry; if (w) entry_set(w,s); }
  free(s); if (!w) return -1;
  pref_width(w,&minw,&natw);
  int width=natw;
  int wraps = kind==2 && max_width>0 && natw>max_width;
  if (wraps) width = max_width<minw ? minw : max_width;
  pref_height_for_width(w,width,&minh,&nath);
  measured_height=nath;
  int custom_font = mfont_size>0 || mfont_weight>0 || (mfont_family[0] && strcmp(mfont_family,"system")!=0);
  if ((custom_font || wraps)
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
        if (custom_font) playout_set_font(styled,fd);
        playout_pixel_size(styled,&sw,&sh);
        if (kind==2 && max_width>0 && sw>max_width-chrome_w && playout_set_width && playout_set_wrap) {
          playout_set_width(styled,(max_width-chrome_w>1 ? max_width-chrome_w : 1)*1024);
          playout_set_wrap(styled,2);
          playout_pixel_size(styled,&sw,&sh);
        }
        /* wrapped text is as wide as its widest line, not as the room it was offered */
        width=chrome_w+sw;
        measured_height=chrome_h+sh;
        if (kind==2 && max_width>0 && width>max_width) width=max_width;
        if (wraps && !custom_font && width<minw) width=minw;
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
  /* A 0x0 frame is `display: none`; a size request of 0 means "no request" to
   * GTK, so the widget would otherwise sit at its natural size. */
  int hidden = width==0 && height==0;
  n->fx=x; n->fy=y; n->fwid=width; n->fhei=height;
  if (n->ev) {
    fixed_move(n->host,n->ev,x,y); size_request(n->ev,width,height);
    if (hidden) widget_hide(n->ev); else widget_show(n->ev);
  }
  if(n->widget) {
    fixed_move(n->host,n->widget,x,y); size_request(n->widget,width,height);
    if (hidden) widget_hide(n->widget); else widget_show(n->widget);
    if (n->kind==6) layout_size(n->inner,(unsigned)content_width,(unsigned)content_height);
    if (n->kind==10 && (n->fw!=width || n->fh!=height)) { n->fw=width; n->fh=height; refresh_image(n); }
    else if (n->kind==10) refresh_image_if_scale_changed(n);
  } else if (n->deco) {
    fixed_move(n->host,n->deco,x,y); size_request(n->deco,width,height);
    if (hidden) widget_hide(n->deco); else widget_show(n->deco);
  }
  return 0;
}
void luna_gtk_close(void) {
  if (settings_default && signal_disconnect) {
    void *st=settings_default();
    if (st && theme_sig1) { signal_disconnect(st,theme_sig1); theme_sig1=0; }
    if (st && theme_sig2) { signal_disconnect(st,theme_sig2); theme_sig2=0; }
  }
  tray_destroy();
  while (wins) {
    Win *w=wins; wins=w->next;
    if (w->gesture) g_object_unref_fn(w->gesture);
    if (w->window) destroy(w->window);
    free(w);
  }
  while (nodes) { Node *n=nodes; nodes=n->next; free_node(n); }
  while (head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(cur.text); memset(&cur,0,sizeof cur);
  if (transparent_provider) { g_object_unref_fn(transparent_provider); transparent_provider=NULL; }
  closed=0; /* a later open() (or a loop-only caller) starts from a clean state */
  { Widget **probes[]={&probe_label,&probe_button,&probe_entry,&probe_check,&probe_toggle,&probe_combo,&probe_progress,&probe_scale};
    for (unsigned i=0; i<sizeof probes/sizeof *probes; i++) {
      Widget *pw=*probes[i];
      if (pw) { g_object_ref_sink_fn(pw); destroy(pw); g_object_unref_fn(pw); } /* parentless: a floating reference */
      *probes[i]=NULL;
    } }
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
 * 14 font weight, 15 label x-alignment*1000, 16..19 computed border
 * widths top,right,bottom,left (px), 20..23 computed padding t,r,b,l (px). */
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
  if (what>=16 && what<=23) {
    /* GtkBorder is { gint16 left, right, top, bottom } */
    short b[4]={0,0,0,0};
    void (*gb)(void *,int,void *)=(void (*)(void *,int,void *))dlsym(lib,what<=19 ? "gtk_style_context_get_border" : "gtk_style_context_get_padding");
    if (!gb) return -1;
    gb(ctx,0,b);
    int i=(what-16)&3; /* 0 top, 1 right, 2 bottom, 3 left */
    return i==0 ? b[2] : i==1 ? b[1] : i==2 ? b[3] : b[0];
  }
  if (what==15) {
    Widget *label = n->kind==2 ? n->widget : (n->kind==3 || n->kind==7 || n->kind==8) ? bin_child(n->widget) : NULL;
    float (*gx)(Widget *)=(float (*)(Widget *))dlsym(lib,"gtk_label_get_xalign");
    if (!label || !gx) return -1;
    return (int)(gx(label)*1000.0f+0.5f);
  }
  return -1;
}


/* ---- Test support for the widgets of protocol v6 ---- */
long luna_gtk_test_handle(int id) { Node *n=find(id); return n ? (long)(n->widget ? n->widget : n->deco) : 0; }
/* what: 0 original width, 1 original height, 2 shown width, 3 shown height,
 * 4 has a displayed image (0/1) */
int luna_gtk_test_image(int id,int what) {
  Node *n=find(id); if (!n || n->kind!=10) return -1;
  switch (what) {
  case 0: return n->pixbuf ? pixbuf_width(n->pixbuf) : 0;
  case 1: return n->pixbuf ? pixbuf_height(n->pixbuf) : 0;
  case 2: return n->shown ? pixbuf_width(n->shown) : 0;
  case 3: return n->shown ? pixbuf_height(n->shown) : 0;
  case 4: return n->shown ? 1 : 0;
  case 5: return n->sc;
  case 6: n->sc=99; return 0; /* pretend the pixbuf was made for another scale */
  case 7: { /* rebuild the pixbuf: 1 when the previous one (and the backing pixbuf it crops) was freed */
    if (!n->shown) return -1;
    static void *weak; weak=n->shown;
    g_weak_pointer_fn(n->shown,&weak);
    refresh_image(n);
    return weak==NULL ? 1 : 0; }
  }
  return -1;
}
/* what: 0..3 the widget's allocation x, y, width, height; 4 visible (shown,
 * with every ancestor), 5 vertical scroll offset of a scroll container,
 * 7 horizontal scroll offset, 8 horizontal scrollbar policy (GtkPolicyType),
 * 9 horizontal adjustment upper bound, 10 its page size */
int luna_gtk_test_widget(int id,int what) {
  Node *n=find(id); if (!n) return -1;
  Widget *w=n->widget ? n->widget : n->deco; if (!w) return -1;
  if (what>=0 && what<=3) { Allocation a; get_allocation(w,&a); return what==0 ? a.x : what==1 ? a.y : what==2 ? a.width : a.height; }
  if (what==4) return widget_is_visible ? widget_is_visible(w) : 1;
  if (what==5 && n->kind==6) return (int)adj_get(sw_vadj(w));
  if (what==7 && n->kind==6) return (int)adj_get(sw_hadj(w));
  if (what==8 && n->kind==6) {
    int hp=-1,vp=-1;
    void (*gp)(void *,int *,int *)=(void (*)(void *,int *,int *))dlsym(lib,"gtk_scrolled_window_get_policy");
    if (!gp) return -1;
    gp(w,&hp,&vp); return hp; }
  if ((what==9 || what==10) && n->kind==6) {
    double (*gu)(void *)=(double (*)(void *))dlsym(lib,what==9 ? "gtk_adjustment_get_upper" : "gtk_adjustment_get_page_size");
    return gu ? (int)gu(sw_hadj(w)) : -1; }
  if (what==6) { /* the node's native window shows a mouse cursor of its own */
    void *(*getc)(void *)=(void *(*)(void *))dlsym(gdk,"gdk_window_get_cursor");
    void *gw=widget_get_window(n->kind==9 ? n->inner : w);
    return getc && gw && getc(gw) ? 1 : 0; }
  return -1;
}
/* RGBA of a pixel of the displayed (fitted) pixbuf as 0xrrggbbaa, or -1. */
long luna_gtk_test_image_pixel(int id,int x,int y) {
  Node *n=find(id); if (!n || n->kind!=10 || !n->shown) return -1;
  int w=pixbuf_width(n->shown), h=pixbuf_height(n->shown);
  if (x<0 || y<0 || x>=w || y>=h) return -1;
  int stride=pixbuf_rowstride(n->shown);
  const unsigned char *p=pixbuf_pixels(n->shown)+(size_t)y*(size_t)stride;
  int ch=pixbuf_channels(n->shown);
  const unsigned char *q=p+(size_t)x*(size_t)ch;
  return ((long)q[0]<<24)|((long)q[1]<<16)|((long)q[2]<<8)|(ch==4 ? q[3] : 255);
}
/* simulate the user choosing an option / dragging to a position */
int luna_gtk_test_choose(int id,int index) { Node *n=find(id); if (!n || n->kind!=11) return -1; combo_set_active(n->widget,index); return 0; }
int luna_gtk_test_active(int id) { Node *n=find(id); if (!n || n->kind!=11) return -2; return combo_get_active(n->widget); }
int luna_gtk_test_slide(int id,int pos) { Node *n=find(id); if (!n || n->kind!=13) return -1; range_set_value(n->widget,(double)pos); return 0; }
int luna_gtk_test_position(int id) { Node *n=find(id); if (!n || n->kind!=13) return -1; return (int)(range_get_value(n->widget)+0.5); }
int luna_gtk_test_ticks(int id) { Node *n=find(id); if (!n || n->kind!=13) return -1; return n->ticks; }
/* progress fraction * 10000, or -1; what 1: indeterminate (pulsing) */
int luna_gtk_test_progress(int id,int what) {
  Node *n=find(id); if (!n || n->kind!=12) return -1;
  if (what==1) return n->indeterminate && n->pulse ? 1 : 0;
  return (int)(progress_get_fraction(n->widget)*10000.0+0.5);
}
/* the context menu: its selectable item count (what 0), or activate its k-th
 * child, separators included, as a click would (what 1) */
int luna_gtk_test_menu(int id,int what,int k) {
  Node *n=find(id); if (!n) return -1;
  if (what==0) return n->menu ? n->menu_items : 0;
  if (!n->menu) return -1;
  void *kids=container_children(n->menu);
  int count=(int)glist_length(kids), r=-1;
  if (k>=0 && k<count) { menuitem_activate(glist_nth(kids,(unsigned)k)); r=0; }
  glist_free(kids);
  return r;
}
/* Which node's context menu a right click at window point (x, y) opens, or 0. */
int luna_gtk_test_menu_at(int win_id,int x,int y) { Node *n=menu_node_at(win_id,(double)x,(double)y); return n ? n->id : 0; }

/* The colour of one pixel of what is on screen in window `win_id` (window
 * coordinates, device pixels) as 0xrrggbb, or -1 when it cannot be read. */
long luna_gtk_test_screen_pixel(int win_id,int x,int y) {
  Win *w=find_win(win_id); if (!w || !w->window) return -1;
  void *(*from_window)(void *,int,int,int,int)=(void *(*)(void *,int,int,int,int))dlsym(gdk,"gdk_pixbuf_get_from_window");
  void *gw=widget_get_window(w->window);
  if (!from_window || !gw) return -1;
  void *pb=from_window(gw,x,y,1,1); if (!pb) return -1;
  const unsigned char *p=pixbuf_pixels(pb);
  long rgb=((long)p[0]<<16)|((long)p[1]<<8)|p[2];
  g_object_unref_fn(pb);
  return rgb;
}
/* How many pixels of the rectangle (x, y, w, h) of what is on screen in window
 * `win_id` (device pixels) differ from the colour `bg` (0xrrggbb): the "ink" of
 * the text or border drawn over a flat background; -1 when it cannot be read. */
long luna_gtk_test_screen_ink(int win_id,int x,int y,int w,int h,long bg) {
  Win *win=find_win(win_id); if (!win || !win->window || w<=0 || h<=0) return -1;
  void *(*from_window)(void *,int,int,int,int)=(void *(*)(void *,int,int,int,int))dlsym(gdk,"gdk_pixbuf_get_from_window");
  void *gw=widget_get_window(win->window);
  if (!from_window || !gw) return -1;
  void *pb=from_window(gw,x,y,w,h); if (!pb) return -1;
  int stride=pixbuf_rowstride(pb), ch=pixbuf_channels(pb);
  const unsigned char *base=pixbuf_pixels(pb);
  long count=0;
  for (int j=0; j<h; j++) for (int i=0; i<w; i++) {
    const unsigned char *p=base+(size_t)j*(size_t)stride+(size_t)i*(size_t)ch;
    long rgb=((long)p[0]<<16)|((long)p[1]<<8)|p[2];
    if (rgb!=bg) count++;
  }
  g_object_unref_fn(pb);
  return count;
}

/* ---- Test support for protocol v8 ---- */
/* what: 0 interactive bits, 1 hovered, 2 pressed, 3 has an overlay event box,
 * 4 the node's event widget has the button + crossing event mask */
int luna_gtk_test_interactive(int id,int what) {
  Node *n=find(id); if (!n) return -1;
  switch (what) {
  case 0: return n->interact;
  case 1: return n->hover;
  case 2: return n->pressed;
  case 3: return n->ev ? 1 : 0;
  case 4: {
    Widget *w=event_widget(n); void *gw=w ? widget_get_window(w) : NULL; if (!gw) return -1;
    int (*ge)(void *)=(int (*)(void *))dlsym(gdk,"gdk_window_get_events");
    return ge ? ((ge(gw) & GDK_BUTTON_MASKS)==GDK_BUTTON_MASKS) : -1; }
  }
  return -1;
}
/* Run a node's pointer handler as GTK would with this event; (x, y) are in
 * the node's own coordinates. kind: 1 press, 2 double-click press, 3 release,
 * 4 enter, 5 leave, 6 right-button press, 7 motion with the button held (x, y
 * are then the offset from the press position, as the event would report it). */
int luna_gtk_test_pointer(int id,int kind,int x,int y) {
  Node *n=find(id); if (!n) return -1;
  Widget *w=event_widget(n); if (!w) return -1;
  double x0=0,y0=0,x1=0,y1=0; node_root_rect(n,&x0,&y0,&x1,&y1);
  void *data=(void *)(intptr_t)id;
  ButtonEvent be; memset(&be,0,sizeof be);
  be.button=1; be.x=x; be.y=y; be.x_root=x0+x; be.y_root=y0+y;
  CrossEvent ce; memset(&ce,0,sizeof ce);
  ce.x=x; ce.y=y; ce.x_root=x0+x; ce.y_root=y0+y;
  switch (kind) {
  case 1: be.type=4; return on_ia_press(w,&be,data) ? 1 : 0;
  case 2: be.type=5; return on_ia_press(w,&be,data) ? 1 : 0;
  case 3: be.type=7; return on_ia_release(w,&be,data) ? 1 : 0;
  case 4: case 5: ce.type=kind==4 ? 10 : 11; return on_cross(w,&ce,data);
  case 6: be.type=4; be.button=3; return on_ia_press(w,&be,data) ? 1 : 0;
  case 7: { MotionEvent me; memset(&me,0,sizeof me); me.type=3; me.x_root=n->prx+x; me.y_root=n->pry+y; return on_ia_motion(w,&me,data); }
  }
  return -1;
}
int luna_gtk_test_entry(int id,int what) {
  Node *n=find(id); if (!n || n->kind!=5) return -1;
  if (what==0) { /* visibility */
    int (*gv)(void *)=(int (*)(void *))dlsym(lib,"gtk_entry_get_visibility");
    return gv ? gv(n->widget) : -1; }
  if (what==1) { /* placeholder length in bytes, -1 when none */
    const char *(*gp)(void *)=(const char *(*)(void *))dlsym(lib,"gtk_entry_get_placeholder_text");
    const char *t=gp ? gp(n->widget) : NULL; return t ? (int)strlen(t) : -1; }
  if (what==2) { /* the entry's own text, as a password entry still holds it */
    return (int)strlen(entry_get(n->widget)); }
  return -1;
}
int luna_gtk_test_placeholder_is(int id,const unsigned char *text,int len) {
  Node *n=find(id); if (!n || n->kind!=5) return -1;
  const char *(*gp)(void *)=(const char *(*)(void *))dlsym(lib,"gtk_entry_get_placeholder_text");
  const char *t=gp ? gp(n->widget) : NULL; if (!t) return 0;
  return (int)strlen(t)==len && memcmp(t,text,(size_t)len)==0;
}
/* Fire the entry's real "activate" signal, as Enter in it does. */
int luna_gtk_test_activate(int id) {
  Node *n=find(id); if (!n || n->kind!=5) return -1;
  void (*emit)(void *,const char *,...)=(void (*)(void *,const char *,...))dlsym(gobj,"g_signal_emit_by_name");
  if (!emit) return -1;
  emit(n->widget,"activate"); return 0;
}
/* Feed a text/uri-list body through the drop path; returns how many files it reported. */
int luna_gtk_test_drop(int win_id,const unsigned char *text,int len) { return handle_uri_list(win_id,(const char *)text,len); }
/* 1 when the window is registered as a destination for text/uri-list. */
int luna_gtk_test_drop_registered(int win_id) {
  Win *w=find_win(win_id); if (!w || !w->window || !drag_dest_target_list || !target_list_find) return -1;
  void *tl=drag_dest_target_list(w->window); if (!tl) return 0;
  unsigned info=0;
  return target_list_find(tl,gdk_atom_intern_fn("text/uri-list",0),&info) ? 1 : 0;
}
int luna_gtk_test_external_ok(const unsigned char *text,int len) {
  char *t=copy_text(text,len); if (!t) return 0;
  int ok=external_target_ok(t); free(t); return ok;
}
/* Open a target the way OpenExternal does (set LUNA_DISABLE_EXTERNAL_OPEN to only record it). */
int luna_gtk_test_open_external(const unsigned char *text,int len) {
  char *t=copy_text(text,len); if (!t) return -1;
  int rc=open_external(t); free(t); return rc;
}
int luna_gtk_test_last_external_is(const unsigned char *text,int len) {
  return (int)strlen(last_external)==len && memcmp(last_external,text,(size_t)len)==0;
}

/* Tray / notification probes. what: 0 shown (1/0), 1 menu item count,
 * 2 choose menu entry k (index in the menu), 3 click the icon, 4 has a custom
 * image, 5 notifications requested, 6 notify-send processes spawned,
 * 7 activations seen (clicks), 8 popup menu present. */
int luna_gtk_test_tray(int what,int k) {
  switch (what) {
  case 0: return tray_icon ? 1 : 0;
  case 1: return tray_icon ? tray_menu_items : -1;
  case 2: {
    if (!tray_menu) return -1;
    void *kids=container_children(tray_menu);
    int count=(int)glist_length(kids), r=-1;
    if (k>=0 && k<count) { menuitem_activate(glist_nth(kids,(unsigned)k)); r=0; }
    glist_free(kids);
    return r; }
  case 3: if (!tray_icon) return -1; on_tray_activate(tray_icon,NULL); return 0;
  case 4: return tray_has_image;
  case 5: return notify_count;
  case 6: return notify_spawned;
  case 7: return tray_clicks;
  case 8: return tray_menu ? 1 : 0;
  }
  return -1;
}
int luna_gtk_test_tray_title_is(const unsigned char *text,int len) {
  return tray_icon && (int)strlen(tray_text)==len && memcmp(tray_text,text,(size_t)len)==0;
}
/* The last notification as `title\nbody`. */
int luna_gtk_test_last_notify_is(const unsigned char *text,int len) {
  return (int)strlen(last_notify)==len && memcmp(last_notify,text,(size_t)len)==0;
}

/* ---- Test support for protocol v10 ----
 * what: 0 focusable, 1 has keyboard focus, 2 deco passes the pointer through,
 * 3 can-focus flag of the focus widget, 4 focus widget exists, 5 / 6 run the
 * focus-in / focus-out handler. */
int luna_gtk_test_focus(int id,int what) {
  Node *n=find(id); if (!n) return -1;
  switch (what) {
  case 0: return n->focusable;
  case 1: return focused_node==id;
  case 2: return n->passes;
  case 3: {
    int (*cf)(Widget *)=(int (*)(Widget *))dlsym(lib,"gtk_widget_get_can_focus");
    Widget *w=focus_widget(n); return (w && cf) ? cf(w) : -1; }
  case 4: return focus_widget(n) ? 1 : 0;
  case 5: return on_focus_in(NULL,NULL,(void *)(intptr_t)id);  /* as if GTK moved focus here */
  case 6: return on_focus_out(NULL,NULL,(void *)(intptr_t)id);
  }
  return -1;
}
/* Run the window key handler with a keyval and GDK modifier state; returns
 * whether it swallowed the key (1) or let GTK have it (0). */
int luna_gtk_test_key(int win_id,unsigned keyval,unsigned state) {
  KeyEvent k; memset(&k,0,sizeof k); k.type=8; k.keyval=keyval; k.state=state;
  Win *w=find_win(win_id);
  return on_key(w ? w->window : NULL,&k,(void *)(intptr_t)win_id);
}
/* Window probes: 0 min width, 1 min height, 2 max width, 3 max height,
 * 4 always-on-top flag as GDK reports it is not queryable: 4 shown. */
int luna_gtk_test_window(int win_id,int what) {
  Win *w=find_win(win_id); if (!w) return -1;
  switch (what) {
  case 0: return w->minw;
  case 1: return w->minh;
  case 2: return w->maxw;
  case 3: return w->maxh;
  case 4: return w->shown;
  }
  return -1;
}
/* Force the "configure-event" handler as if the window manager moved the window. */
int luna_gtk_test_configure(int win_id) {
  Win *w=find_win(win_id); if (!w || !w->window) return -1;
  return on_configure(w->window,NULL,(void *)(intptr_t)win_id);
}
