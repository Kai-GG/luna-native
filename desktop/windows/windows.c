/* Win32 backend: exports the luna_windows_* shim ABI v10 described in
 * docs/host-protocol.md. Element kinds: 1 column, 2 label, 3 button, 4 row,
 * 5 input, 6 scroll, 7 checkbox, 8 toggle, 9 textarea, 10 image, 11 select,
 * 12 progress, 13 slider.
 * Event kinds: 0 closed, 1 resized (id=win), 2 pressed, 3 text, 4 toggled,
 * 5 focus, 6 selection, 7 scrolled, 8 key, 10 close-requested, 11 activated,
 * 12 theme-changed, 13 menu-selected, 14 clipboard-read, 15 dialog-result,
 * 16 option-selected, 17 value-changed, 18 image-decoded, 19 clicked,
 * 20 double-clicked, 21 pointer-entered, 22 pointer-exited, 23 pointer-down,
 * 24 pointer-up, 25 submitted, 26 files-dropped, 27 pointer-dragged (a, b = the
 * offset from the press in logical pixels), 28 tray-activated (protocol v9),
 * 29 window-moved (id=win, a, b = x, y of the window's top-left corner in logical pixels), 30 timer-fired (id=tag)
 * (protocol v10).
 * (9, composition, is not produced on Windows: EDIT keeps IME composition
 * internal.) */
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <stdio.h>
#include <ctype.h>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#ifndef WM_MOUSEHWHEEL
#define WM_MOUSEHWHEEL 0x020E
#endif
#include <commdlg.h>
#include <shellapi.h>
#include <wctype.h>
#define COBJMACROS
#include <objbase.h>
#ifdef _MSC_VER
#pragma comment(lib, "ole32.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#pragma comment(lib, "comdlg32.lib")
#pragma comment(lib, "advapi32.lib")
#pragma comment(lib, "shell32.lib")
#endif

typedef struct Win {
  int id;
  HWND window;
  HMENU menu;
  HICON icon;
  int width, height; /* physical client pixels */
  int scale;         /* display scale in percent */
  int resized;
  int px, py, pos_known;      /* the last position reported (logical px) */
  int minw, minh, maxw, maxh; /* content size limits in logical px (0 = none), protocol v10 */
  HFONT font;        /* owned: this window's default font at its own scale (windows other than 0; window 0 uses `font`) */
  struct Win *next;
} Win;
/* Parsed `set-visual-style` payload (protocol v5, op 18). Colours are RRGGBBAA. */
typedef struct Vis {
  int has_color, has_bg, has_bc;
  unsigned color, bg, bc;
  int size100, weight, align; /* font px*100 (0 = default), CSS weight (0 = default), -1 unset / 0 start / 1 center / 2 end */
  int radius100, opacity1000, bw100;
  int bt, br, bb, bl, pt, pr, pb, pl; /* per-side border widths and leaf text padding, logical px * 100 */
  int clip, scroll_x;
  char family[64];
} Vis;
typedef struct Node {
  int id, parent, index, kind, win_id, cursor, dead;
  int seq;             /* creation order (bookkeeping only: painting and z-order follow the tree, see z_cmp_nodes) */
  Vis *vis;            /* NULL until the first visual style */
  HFONT hfont;         /* owned: the node's styled font, NULL = the default font */
  int owner_draw;      /* push button drawn by WM_DRAWITEM */
  int has_rgn, rgn_w, rgn_h, rgn_r; /* SetWindowRgn state (rounded clipping) */
  HWND widget;         /* NULL for column and row */
  HWND panel;          /* scroll: the clipping window children live in */
  int x, y, w, h;      /* last logical frame, relative to the content origin */
  int scroll_x, scroll_y, content_w, content_h; /* scroll: physical offset, logical extent */
  int hscroll;         /* scroll: the horizontal scrollbar is enabled (overflowX: scroll) */
  int sel_start, sel_end;
  void *gimg;          /* image: the decoded GDI+ bitmap (32bpp ARGB) */
  unsigned char *gpix; /* image: the pixel buffer a raw RGBA bitmap reads from (GDI+ keeps pointing at it) */
  int img_w, img_h, fit; /* image: its pixel size; 0 contain, 1 cover, 2 fill, 3 original */
  HMENU ctx_menu;      /* the context menu (owned) */
  WNDPROC oldproc;     /* an EDIT subclassed to show the context menu */
  int ticks, last_pos; /* slider: highest position, last reported position */
  int focusable;       /* protocol v10: a container, label or image that takes keyboard focus (virtual: see vfocus) */
  int interact, hover, pressed, dbl; /* protocol v8: SetInteractive bits (1 click, 2 double, 4 hover, 8 press, 16 drag) and the pointer state */
  POINT press_pt;      /* where the primary button went down (screen pixels): a drag is reported relative to it */
  int ldx, ldy;        /* the last drag offset reported (logical px) */
  wchar_t *placeholder; /* input: the hint painted over the empty field (owned) */
  int password;        /* input: shows bullets */
  struct Node *par;    /* the parent node (NULL for a window root); outlives its children */
  int indeterminate, sweep; /* progress: sweeping, current sweep position (0..10000) */
  struct Node *next;
} Node;
typedef struct Event { int kind, id, a, b; char *text; struct Event *next; } Event;

static Win *wins;
static Node *nodes;
static Event *head, *tail;
static Event cur;
static int closed, suppress_change, focused_id, last_dark;
/* Protocol v10: the node that holds keyboard focus when it is a container, label or image. They have no focusable
 * window of their own (a column is painted, a STATIC cannot take focus), so the top-level window holds the real
 * focus and this is the virtual one; a native control that takes focus clears it. */
static int vfocus;
static int base_scale=100, forced_scale, measured_height;
static HFONT font;
static int class_registered;
static LOGFONTW base_lf;               /* the message font the default HFONT was made from */
static int seq_counter, any_deco;      /* any_deco: some node has a visual style that needs painting */
#define BRUSH_SLOTS 32
static struct { COLORREF c; HBRUSH b; } brush_cache[BRUSH_SLOTS]; /* bounded, freed in close */
static int brush_next;
static int mfont_size, mfont_weight;   /* op 19: the font `measure` uses */
static char mfont_family[64];
static HFONT mfont_h;                  /* lazily built for the current op 19 state */

static Win *find_win(int id) { for (Win *w=wins;w;w=w->next) if(w->id==id) return w; return NULL; }
static Win *win_for_hwnd(HWND h) { for (Win *w=wins;w;w=w->next) if(w->window==h) return w; return NULL; }
static int win_scale(int win_id) { Win *w=find_win(win_id); return w ? w->scale : base_scale; }
/* The top-left corner of a window's frame in logical pixels (virtual screen coordinates). */
static void win_pos(Win *w,int *x,int *y) {
  RECT r; *x=0; *y=0;
  if(!w || !w->window || !GetWindowRect(w->window,&r)) return;
  int s=w->scale>0 ? w->scale : 100;
  *x=MulDiv(r.left,100,s); *y=MulDiv(r.top,100,s);
}
/* The default font of a window: its own at its DPI, window 0 (and unknown windows) use the shared one. */
static HFONT win_font(int win_id) { Win *w=find_win(win_id); return (w && w->id!=0 && w->font) ? w->font : font; }
#define PXS(v,s) MulDiv((v),(s),100)
#define PX(v) PXS((v),base_scale)
static int logical_ceil(int px,int s) { return (int)(((long long)px*100+s-1)/s); }
static Node *find(int id) { for (Node *n=nodes;n;n=n->next) if(!n->dead && n->id==id) return n; return NULL; }
/* Like `find`, but also returns a node marked dead (being removed). */
static Node *find_raw(int id) { for (Node *n=nodes;n;n=n->next) if(n->id==id) return n; return NULL; }
static Node *by_widget(HWND w) { for (Node *n=nodes;n;n=n->next) if(!n->dead && n->widget==w) return n; return NULL; }
static Node *by_panel(HWND w) { for (Node *n=nodes;n;n=n->next) if(!n->dead && n->panel==w) return n; return NULL; }
/* protocol v8 (defined below, used by the window procedures and the set dispatcher) */
static int set_interactive(Node *n,int mask);
static void set_vfocus(Node *n);
static int set_placeholder(Node *n,const unsigned char *text,int len);
static int set_password(Node *n,int on);
static int open_external(const char *target);
static char *copy_cstr(const unsigned char *s,int len) {
  if (len<0 || memchr(s,0,(size_t)len)) return NULL;
  char *p=malloc((size_t)len+1); if (!p) return NULL;
  if (len>0) memcpy(p,s,(size_t)len);
  p[len]=0; return p;
}
static wchar_t *wide(const unsigned char *s,int len) {
  if (len<0 || memchr(s,0,(size_t)len)) return NULL;
  int count=len ? MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,(const char *)s,len,NULL,0) : 0;
  if (len && !count) return NULL;
  wchar_t *p=calloc((size_t)count*2+1,sizeof(wchar_t)); if(!p) return NULL;
  if(count && !MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,(const char *)s,len,p,count)) { free(p); return NULL; }
  return p;
}
/* Events whose `id` is a node (the others carry a window, menu item or tag). */
static int is_node_event(int kind) { return (kind>=2 && kind<=9) || (kind>=16 && kind<=25); }
static void wake(void) {
  Win *w0=find_win(0);
  if(w0 && w0->window) PostMessageW(w0->window,WM_APP,0,0);
  else PostThreadMessageW(GetCurrentThreadId(),WM_APP,0,0);
}
static void enqueue(int kind,int id,int a,int b,char *text) {
  Event *e=calloc(1,sizeof(*e));
  if(!e) { free(text); closed=1; wake(); return; }
  e->kind=kind; e->id=id; e->a=a; e->b=b; e->text=text;
  if(tail) tail->next=e; else head=e; tail=e;
  wake();
}
static int detect_dark_theme(void) {
  HKEY key=NULL;
  if(RegOpenKeyExW(HKEY_CURRENT_USER,L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",0,KEY_READ,&key)!=ERROR_SUCCESS)
    return 0;
  DWORD val=1, size=sizeof(val), type=0;
  LONG rc=RegQueryValueExW(key,L"AppsUseLightTheme",NULL,&type,(LPBYTE)&val,&size);
  RegCloseKey(key);
  return (rc==ERROR_SUCCESS && type==REG_DWORD && val==0) ? 1 : 0;
}
typedef HRESULT (WINAPI *DwmSetAttrFn)(HWND,DWORD,LPCVOID,DWORD);
static void drop_files(Win *w,HDROP drop);
static void apply_dark_titlebar(HWND hwnd,int dark) {
  if(!hwnd) return;
  HMODULE dwm=LoadLibraryW(L"dwmapi.dll"); if(!dwm) return;
  DwmSetAttrFn fn=(DwmSetAttrFn)GetProcAddress(dwm,"DwmSetWindowAttribute");
  if(fn) { BOOL v=dark?TRUE:FALSE; fn(hwnd,20,&v,sizeof(v)); }
  FreeLibrary(dwm);
}
static HCURSOR load_cursor(int code) {
  LPCTSTR idc=IDC_ARROW;
  switch(code) {
  case 1: idc=IDC_HAND; break;
  case 2: idc=IDC_IBEAM; break;
  case 3: idc=IDC_WAIT; break;
  case 4: idc=IDC_CROSS; break;
  case 5: idc=IDC_NO; break;
  case 6: idc=IDC_SIZEWE; break;
  case 7: idc=IDC_SIZENS; break;
  }
  return LoadCursor(NULL,idc);
}
static char *dup_utf8(const wchar_t *text,int len,int multiline) {
  wchar_t *flat=calloc((size_t)len+1,sizeof(*flat)); if(!flat) return NULL;
  int n=0;
  for(int i=0;i<len;i++) { if(multiline && text[i]==L'\r' && i+1<len && text[i+1]==L'\n') continue; flat[n++]=text[i]; }
  int size=n ? WideCharToMultiByte(CP_UTF8,0,flat,n,NULL,0,NULL,NULL) : 0;
  if(n && !size) { free(flat); return NULL; }
  char *out=malloc((size_t)size+1); if(!out) { free(flat); return NULL; }
  if(size && !WideCharToMultiByte(CP_UTF8,0,flat,n,out,size,NULL,NULL)) { free(flat); free(out); return NULL; }
  out[size]=0; free(flat); return out;
}
static wchar_t *edit_wide(HWND widget,int *len_out) {
  int len=GetWindowTextLengthW(widget);
  wchar_t *text=calloc((size_t)len+1,sizeof(*text)); if(!text) return NULL;
  int got=GetWindowTextW(widget,text,len+1);
  if(got!=len) { free(text); return NULL; }
  *len_out=len; return text;
}
static char *edit_text(HWND widget,int multiline) {
  int len=0; wchar_t *text=edit_wide(widget,&len); if(!text) return NULL;
  char *out=dup_utf8(text,len,multiline); free(text); return out;
}
static int logical_from_edit(const wchar_t *t,int n,int ep) {
  int e=0,l=0;
  while(e<ep && e<n) { if(t[e]==L'\r' && e+1<n && t[e+1]==L'\n') e+=2; else e++; l++; }
  return l;
}
static int edit_from_logical(const wchar_t *t,int n,int lp) {
  int e=0,l=0;
  while(l<lp && e<n) { if(t[e]==L'\r' && e+1<n && t[e+1]==L'\n') e+=2; else e++; l++; }
  return e;
}
static wchar_t *to_crlf(const wchar_t *s) {
  size_t n=wcslen(s), lf=0; for(size_t i=0;i<n;i++) if(s[i]==L'\n') lf++;
  wchar_t *out=calloc(n+lf+1,sizeof(*out)); if(!out) return NULL;
  size_t j=0; for(size_t i=0;i<n;i++) { if(s[i]==L'\n' && (i==0 || s[i-1]!=L'\r')) out[j++]=L'\r'; out[j++]=s[i]; }
  return out;
}

/* ---- Visual style (protocol v5, set op 18) ----
 *
 * Per node state (`Node.vis`, `Node.hfont`) plus a small shared brush cache:
 *  - text colour and background of STATIC / EDIT / BUTTON controls come from
 *    WM_CTLCOLORSTATIC / EDIT / BTN (answered with a cached solid brush);
 *  - a push button with a colour or background is owner drawn (WM_DRAWITEM),
 *    because themed push buttons ignore WM_CTLCOLORBTN;
 *  - border, rounded background and container backgrounds are painted by the
 *    host window / scroll panel in WM_ERASEBKGND, in creation order, *under*
 *    the child controls (both host windows clip their children). A widget with
 *    a border is inset by the border width and clipped to a rounded region
 *    (SetWindowRgn), so its face never covers the painted border;
 *  - fonts are per node HFONTs scaled by the window DPI (CreateFontIndirectW),
 *    deleted when replaced, on remove and on close; brushes live in a cache of
 *    BRUSH_SLOTS entries, also freed on close (no GDI leak: see the
 *    LUNA_VISUAL_READBACK `gdi=` count);
 *  - opacity is applied by compositing every colour this backend paints over
 *    the surface behind the node (ancestor background, else COLOR_WINDOW).
 *    Native control chrome (a themed checkbox glyph or a toggle's face) is not
 *    faded, and a container's opacity does not fade its children. */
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
static HBRUSH brush_for(COLORREF c) {
  for(int i=0;i<BRUSH_SLOTS;i++) if(brush_cache[i].b && brush_cache[i].c==c) return brush_cache[i].b;
  HBRUSH b=CreateSolidBrush(c);
  if(!b) return (HBRUSH)GetStockObject(WHITE_BRUSH);
  int slot=brush_next; brush_next=(brush_next+1)%BRUSH_SLOTS;
  if(brush_cache[slot].b) DeleteObject(brush_cache[slot].b);
  brush_cache[slot].c=c; brush_cache[slot].b=b;
  return b;
}
static void free_brushes(void) {
  for(int i=0;i<BRUSH_SLOTS;i++) { if(brush_cache[i].b) DeleteObject(brush_cache[i].b); brush_cache[i].b=NULL; }
  brush_next=0;
}
/* `rgba` at `opacity1000`/1000 composited over `back`. */
static COLORREF blend(unsigned rgba,int opacity1000,COLORREF back) {
  long a=(long)(rgba&255)*(opacity1000<0?0:opacity1000>1000?1000:opacity1000); /* 0 .. 255000 */
  long r=(rgba>>24)&255, g=(rgba>>16)&255, b=(rgba>>8)&255;
  long R=(r*a+(long)GetRValue(back)*(255000-a)+127500)/255000;
  long G=(g*a+(long)GetGValue(back)*(255000-a)+127500)/255000;
  long B=(b*a+(long)GetBValue(back)*(255000-a)+127500)/255000;
  return RGB((int)R,(int)G,(int)B);
}
static unsigned rgba_of(COLORREF c) { return ((unsigned)GetRValue(c)<<24)|((unsigned)GetGValue(c)<<16)|((unsigned)GetBValue(c)<<8)|255u; }
/* The colour of the nearest ancestor background (composited recursively), else the window colour. */
static COLORREF surface_behind(Node *n) {
  for(Node *a=find(n->parent);a;a=find(a->parent))
    if(a->vis && a->vis->has_bg) return blend(a->vis->bg,a->vis->opacity1000,surface_behind(a));
  return GetSysColor(COLOR_WINDOW);
}
static int has_surface_behind(Node *n) {
  for(Node *a=find(n->parent);a;a=find(a->parent)) if(a->vis && a->vis->has_bg) return 1;
  return 0;
}
/* One border side in physical pixels: a visible border is at least one pixel wide. */
static int side_px(int w100,int scale) {
  if(w100<=0) return 0;
  int p=MulDiv(w100,scale,10000);
  return p<1 ? 1 : p;
}
/* The four border widths in physical pixels (0 unless a border colour is set). Each side has its own width:
 * borderBottomWidth alone paints, and insets the control by, the bottom edge only. */
static void border_sides(Node *n,int *l,int *t,int *r,int *b) {
  *l=*t=*r=*b=0;
  if(!n->vis || !n->vis->has_bc) return;
  int s=win_scale(n->win_id);
  *l=side_px(n->vis->bl,s); *t=side_px(n->vis->bt,s); *r=side_px(n->vis->br,s); *b=side_px(n->vis->bb,s);
}
/* The widest border side (the readback value, and the uniform case). */
static int border_px(Node *n) {
  int l,t,r,b; border_sides(n,&l,&t,&r,&b);
  int m=l; if(t>m) m=t; if(r>m) m=r; if(b>m) m=b;
  return m;
}
static int radius_px(Node *n) { return n->vis ? MulDiv(n->vis->radius100,win_scale(n->win_id),10000) : 0; }
/* The padding of a leaf <Text> in physical pixels (Taffy added it to the label's frame, so the text sits inside it). */
static void padding_sides(Node *n,int *l,int *t,int *r,int *b) {
  *l=*t=*r=*b=0;
  if(!n->vis || n->kind!=2) return;
  int s=win_scale(n->win_id);
  *l=MulDiv(n->vis->pl,s,10000); *t=MulDiv(n->vis->pt,s,10000); *r=MulDiv(n->vis->pr,s,10000); *b=MulDiv(n->vis->pb,s,10000);
}
static int has_padding(Node *n) { int l,t,r,b; padding_sides(n,&l,&t,&r,&b); return (l|t|r|b)>0; }
/* Does the host window paint something for this node (under its control)? */
static int needs_paint(Node *n) {
  if(!n->vis) return 0;
  if(n->kind==6) return border_px(n)>0; /* the panel paints its own background; the host paints the border under it */
  if(n->kind==1 || n->kind==4) return n->vis->has_bg || border_px(n)>0;
  if(n->kind==2 && n->vis->has_bg && has_padding(n)) return 1; /* the label's own window covers only the text box: the padding ring is painted here */
  return border_px(n)>0 || radius_px(n)>0;
}
static Node *scroll_of(Node *n) { Node *p=find(n->parent); while(p && p->kind!=6) p=find(p->parent); return p; }
static void frame_rect(Node *n,RECT *r) {
  int s=win_scale(n->win_id);
  Node *p=scroll_of(n);
  int ox=p ? p->scroll_x : 0, oy=p ? p->scroll_y : 0;
  if(p) { int bl,bt,br,bb; border_sides(p,&bl,&bt,&br,&bb); ox+=bl; oy+=bt; } /* the panel is inset by its border: its client origin is inside it */
  r->left=PXS(n->x,s)-ox; r->top=PXS(n->y,s)-oy; r->right=PXS(n->x+n->w,s)-ox; r->bottom=PXS(n->y+n->h,s)-oy;
}
static HFONT build_font(int s,int size100,int weight,const char *family) {
  int named = family[0] && strcmp(family,"system")!=0 && strcmp(family,"sans-serif")!=0;
  if(size100<=0 && weight<=0 && !named) return NULL;
  LOGFONTW lf=base_lf;
  lf.lfHeight = size100>0 ? -(int)(((long long)size100*s+5000)/10000) : -MulDiv(12,s,100);
  if(lf.lfHeight==0) lf.lfHeight=-1;
  lf.lfWidth=0;
  if(weight>0) lf.lfWeight=weight;
  if(strcmp(family,"monospace")==0) {
    wcscpy(lf.lfFaceName,L"Consolas"); lf.lfPitchAndFamily=FIXED_PITCH|FF_MODERN;
  } else if(named) {
    wchar_t *w=wide((const unsigned char *)family,(int)strlen(family));
    if(w) { wcsncpy(lf.lfFaceName,w,LF_FACESIZE-1); lf.lfFaceName[LF_FACESIZE-1]=0; free(w); lf.lfPitchAndFamily=DEFAULT_PITCH|FF_DONTCARE; }
  }
  return CreateFontIndirectW(&lf);
}
/* (Re)make the node's font for its style and DPI; the old one is deleted after the control let go of it. */
static void rebuild_font(Node *n) {
  if(!n->widget || n->kind==6) return;
  HFONT next=n->vis ? build_font(win_scale(n->win_id),n->vis->size100,n->vis->weight,n->vis->family) : NULL;
  SendMessageW(n->widget,WM_SETFONT,(WPARAM)(next ? next : win_font(n->win_id)),TRUE);
  if(n->hfont) DeleteObject(n->hfont);
  n->hfont=next;
}
static void dispose_image(Node *n);
static void free_node(Node *n) {
  dispose_image(n);
  if(n->ctx_menu) DestroyMenu(n->ctx_menu);
  if(n->widget && IsWindow(n->widget)) SendMessageW(n->widget,WM_SETFONT,0,FALSE);
  if(n->hfont) DeleteObject(n->hfont);
  free(n->vis);
  free(n->placeholder);
  free(n);
}
static void drop_measure_font(void) { if(mfont_h) { DeleteObject(mfont_h); mfont_h=NULL; } }
/* Round the widget to its corners (radius minus border); the border itself is painted by the host window. */
static void apply_region(Node *n,int w,int h) {
  int r=radius_px(n)-border_px(n);
  if(n->kind==2 && has_padding(n)) r=0; /* the pill is painted by the host around the inset text box: nothing to clip */
  if(r*2>w) r=w/2;
  if(r*2>h) r=h/2;
  if(!n->vis || r<=0 || w<=0 || h<=0) {
    if(n->has_rgn) { SetWindowRgn(n->widget,NULL,TRUE); n->has_rgn=0; }
    return;
  }
  if(n->has_rgn && n->rgn_w==w && n->rgn_h==h && n->rgn_r==r) return;
  HRGN rg=CreateRoundRectRgn(0,0,w+1,h+1,2*r,2*r);
  if(!rg) return;
  if(!SetWindowRgn(n->widget,rg,TRUE)) { DeleteObject(rg); return; } /* on success the window owns it */
  n->has_rgn=1; n->rgn_w=w; n->rgn_h=h; n->rgn_r=r;
}
static HWND host_window(Node *p,int win_id);
static void invalidate_host(Node *n) {
  HWND host=host_window(find(n->parent),n->win_id);
  if(host) RedrawWindow(host,NULL,NULL,RDW_INVALIDATE|RDW_ERASE|RDW_ALLCHILDREN);
}
static void draw_deco(HDC dc,Node *n) {
  Vis *v=n->vis; RECT f; frame_rect(n,&f);
  int w=f.right-f.left, h=f.bottom-f.top;
  if(w<=0 || h<=0) return;
  int bw=border_px(n), rad=radius_px(n);
  if(rad*2>w) rad=w/2;
  if(rad*2>h) rad=h/2;
  COLORREF behind=surface_behind(n);
  COLORREF fill=v->has_bg ? blend(v->bg,v->opacity1000,behind) : behind;
  HBRUSH nb=NULL, br;
  if(v->has_bg) { nb=CreateSolidBrush(fill); br=nb ? nb : (HBRUSH)GetStockObject(NULL_BRUSH); } else br=(HBRUSH)GetStockObject(NULL_BRUSH);
  int sl,st,sr,sb; border_sides(n,&sl,&st,&sr,&sb);
  /* four equal sides: one inside-frame pen follows the rounded outline; different sides are filled as strips below */
  int uniform = sl==sr && sr==st && st==sb;
  HPEN np=NULL, pen;
  if(bw>0 && uniform) { np=CreatePen(PS_INSIDEFRAME,bw,blend(v->bc,v->opacity1000,fill)); pen=np ? np : (HPEN)GetStockObject(NULL_PEN); } else pen=(HPEN)GetStockObject(NULL_PEN);
  HGDIOBJ ob=SelectObject(dc,br), op=SelectObject(dc,pen);
  int extra=(bw>0 && np) ? 0 : 1; /* the null pen leaves the right/bottom edge out */
  if(rad>0) RoundRect(dc,f.left,f.top,f.right+extra,f.bottom+extra,2*rad,2*rad);
  else Rectangle(dc,f.left,f.top,f.right+extra,f.bottom+extra);
  SelectObject(dc,op); SelectObject(dc,ob);
  if(bw>0 && !uniform) {
    /* only the sides that have a width are painted (straight edges: a corner radius rounds the background only) */
    HBRUSH eb=brush_for(blend(v->bc,v->opacity1000,fill));
    RECT e;
    if(st>0) { e=f; e.bottom=f.top+st; FillRect(dc,&e,eb); }
    if(sb>0) { e=f; e.top=f.bottom-sb; FillRect(dc,&e,eb); }
    if(sl>0) { e=f; e.right=f.left+sl; FillRect(dc,&e,eb); }
    if(sr>0) { e=f; e.left=f.right-sr; FillRect(dc,&e,eb); }
  }
  if(nb) DeleteObject(nb);
  if(np) DeleteObject(np);
}
/* Tree pre-order (the order of the core's children, as sync_zorder uses): a parent sorts before its
 * descendants, siblings by `index`. Allocation free, any depth. */
static int z_depth(Node *n) { int d=0; for(;n;n=n->par) d++; return d; }
static int z_cmp_nodes(Node *a,Node *b) {
  if(a==b) return 0;
  int da=z_depth(a), db=z_depth(b);
  Node *x=a,*y=b;
  while(da>db) { x=x->par; da--; }
  while(db>da) { y=y->par; db--; }
  if(x==y) return z_depth(a)<z_depth(b) ? -1 : 1; /* one is an ancestor of the other: the ancestor first */
  while(x->par!=y->par) { x=x->par; y=y->par; }
  if(x->index!=y->index) return x->index<y->index ? -1 : 1;
  return 0;
}
static int z_cmp(const void *a,const void *b) { return z_cmp_nodes(*(Node *const *)a,*(Node *const *)b); }
/* Paint what the nodes of one host (a window, or a scroll panel) decorate, in tree pre-order (parents first). */
static void paint_decos(HDC dc,int win_id,Node *scroll) {
  int count=0;
  for(Node *n=nodes;n;n=n->next) if(!n->dead && n->win_id==win_id && needs_paint(n) && scroll_of(n)==scroll) count++;
  if(!count) return;
  Node **list=malloc((size_t)count*sizeof(*list)); if(!list) return;
  int k=0;
  for(Node *n=nodes;n && k<count;n=n->next) if(!n->dead && n->win_id==win_id && needs_paint(n) && scroll_of(n)==scroll) list[k++]=n;
  qsort(list,(size_t)k,sizeof(*list),z_cmp);
  for(int i=0;i<k;i++) draw_deco(dc,list[i]);
  free(list);
}
static void draw_button(Node *n,DRAWITEMSTRUCT *d) {
  Vis *v=n->vis; HDC dc=d->hDC; RECT r=d->rcItem;
  int s=win_scale(n->win_id), op=v ? v->opacity1000 : 1000;
  COLORREF behind=surface_behind(n);
  COLORREF face=(v && v->has_bg) ? blend(v->bg,op,behind)
    : op<1000 ? blend(rgba_of(GetSysColor(COLOR_BTNFACE)),op,behind) : GetSysColor(COLOR_BTNFACE);
  if(d->itemState&ODS_SELECTED) face=RGB(GetRValue(face)*85/100,GetGValue(face)*85/100,GetBValue(face)*85/100);
  FillRect(dc,&r,brush_for(face));
  COLORREF fg;
  if(d->itemState&ODS_DISABLED) fg=GetSysColor(COLOR_GRAYTEXT);
  else fg=blend((v && v->has_color) ? v->color : rgba_of(GetSysColor(COLOR_BTNTEXT)),op,face);
  int len=GetWindowTextLengthW(n->widget);
  wchar_t *text=calloc((size_t)len+1,sizeof(*text));
  if(text) {
    GetWindowTextW(n->widget,text,len+1);
    HFONT f=(HFONT)SendMessageW(n->widget,WM_GETFONT,0,0);
    HGDIOBJ old=f ? SelectObject(dc,f) : NULL;
    SetBkMode(dc,TRANSPARENT); SetTextColor(dc,fg);
    RECT t=r; int pad=PXS(8,s); t.left+=pad; t.right-=pad;
    UINT flags=DT_SINGLELINE|DT_VCENTER|DT_NOPREFIX|DT_END_ELLIPSIS;
    flags|= (v && v->align==0) ? DT_LEFT : (v && v->align==2) ? DT_RIGHT : DT_CENTER;
    DrawTextW(dc,text,-1,&t,flags);
    if(old) SelectObject(dc,old);
    free(text);
  }
  if(d->itemState&ODS_FOCUS) { RECT fr=r; InflateRect(&fr,-PXS(3,s),-PXS(3,s)); DrawFocusRect(dc,&fr); }
}
/* WM_CTLCOLOR*, WM_DRAWITEM: returns 1 when handled (result in *out). */
static int style_msg(HWND w,UINT msg,WPARAM wp,LPARAM lp,LRESULT *out) {
  if(msg==WM_DRAWITEM) {
    DRAWITEMSTRUCT *d=(DRAWITEMSTRUCT *)lp;
    if(!d || d->CtlType!=ODT_BUTTON) return 0;
    Node *n=by_widget(d->hwndItem); if(!n || !n->owner_draw) return 0;
    draw_button(n,d); *out=TRUE; return 1;
  }
  Node *n=by_widget((HWND)lp);
  if(!n || n->kind==6) return 0;
  /* Label-like controls draw no surface of their own: they take the one of the container behind them,
   * styled or not. A field (input, textarea) keeps its own default surface unless it has a background. */
  int label_like=(n->kind==2 || n->kind==7 || n->kind==8 || n->kind==13);
  int field=(n->kind==5 || n->kind==9);
  int anc=(!field && has_surface_behind(n));
  if(!n->vis && !(label_like && anc)) return 0;
  Vis dv; Vis *v=n->vis; HDC dc=(HDC)wp;
  if(!v) { memset(&dv,0,sizeof dv); dv.opacity1000=1000; dv.align=-1; v=&dv; }
  int own_bg=v->has_bg, has_back=own_bg || anc;
  if(!v->has_color && !has_back && v->opacity1000>=1000) return 0;
  LRESULT r=DefWindowProcW(w,msg,wp,lp); /* the default brush and DC state; overridden below */
  COLORREF back;
  if(has_back) { COLORREF behind=surface_behind(n); back=own_bg ? blend(v->bg,v->opacity1000,behind) : behind; }
  else back=GetBkColor(dc);
  if(v->has_color) SetTextColor(dc,blend(v->color,v->opacity1000,back));
  else if(v->opacity1000<1000) SetTextColor(dc,blend(rgba_of(GetTextColor(dc)),v->opacity1000,back));
  if(has_back) { SetBkColor(dc,back); SetBkMode(dc,OPAQUE); *out=(LRESULT)brush_for(back); }
  else *out=r;
  return 1;
}

/* ---- Widgets of protocol v6: image, select, progress, slider, context menus ----
 *
 * Images are decoded by GDI+ (gdiplus.dll, loaded on first use through its
 * flat API: no import library, no third-party code) into a self contained
 * 32bpp bitmap and painted by the "LunaNativeImage" window class. Progress and
 * slider are the common controls msctls_progress32 and msctls_trackbar32
 * (registered with InitCommonControlsEx at runtime); an indeterminate progress
 * bar sweeps from a thread timer, because the marquee style needs visual
 * styles, which this unmanifested executable does not have. */
typedef struct { UINT32 version; void *debug_cb; BOOL no_thread; BOOL no_codecs; } GdipStartupInput;
typedef int (WINAPI *GdipStartupFn)(ULONG_PTR *,const GdipStartupInput *,void *);
typedef void (WINAPI *GdipShutdownFn)(ULONG_PTR);
typedef int (WINAPI *GdipFromStreamFn)(IStream *,void **);
typedef int (WINAPI *GdipFromScan0Fn)(int,int,int,int,BYTE *,void **);
typedef int (WINAPI *GdipCloneAreaFn)(int,int,int,int,int,void *,void **);
typedef int (WINAPI *GdipImageFn)(void *);
typedef int (WINAPI *GdipImageDimFn)(void *,UINT *);
typedef int (WINAPI *GdipFromHdcFn)(HDC,void **);
typedef int (WINAPI *GdipIntFn)(void *,int);
typedef int (WINAPI *GdipCreateAttrFn)(void **);
typedef int (WINAPI *GdipWrapFn)(void *,int,DWORD,BOOL);
typedef int (WINAPI *GdipDrawFn)(void *,void *,int,int,int,int,int,int,int,int,int,void *,void *,void *);
static struct {
  HMODULE dll; ULONG_PTR token; int ready;
  GdipStartupFn startup; GdipShutdownFn shutdown;
  GdipFromStreamFn from_stream; GdipFromScan0Fn from_scan0; GdipCloneAreaFn clone_area;
  GdipImageFn dispose, validate, delete_graphics, dispose_attr;
  GdipImageDimFn width, height;
  GdipFromHdcFn graphics_from_hdc;
  GdipIntFn set_interp, set_pixel_offset;
  GdipCreateAttrFn create_attr; GdipWrapFn set_wrap; GdipDrawFn draw;
} gdip;
static int gdip_init(void) {
  if(gdip.ready) return 0;
  gdip.dll=LoadLibraryW(L"gdiplus.dll"); if(!gdip.dll) return -1;
#define GP(field,type,name) do { gdip.field=(type)GetProcAddress(gdip.dll,name); if(!gdip.field) goto fail; } while(0)
  GP(startup,GdipStartupFn,"GdiplusStartup"); GP(shutdown,GdipShutdownFn,"GdiplusShutdown");
  GP(from_stream,GdipFromStreamFn,"GdipCreateBitmapFromStream"); GP(from_scan0,GdipFromScan0Fn,"GdipCreateBitmapFromScan0");
  GP(clone_area,GdipCloneAreaFn,"GdipCloneBitmapAreaI");
  GP(dispose,GdipImageFn,"GdipDisposeImage"); GP(validate,GdipImageFn,"GdipImageForceValidation");
  GP(delete_graphics,GdipImageFn,"GdipDeleteGraphics"); GP(dispose_attr,GdipImageFn,"GdipDisposeImageAttributes");
  GP(width,GdipImageDimFn,"GdipGetImageWidth"); GP(height,GdipImageDimFn,"GdipGetImageHeight");
  GP(graphics_from_hdc,GdipFromHdcFn,"GdipCreateFromHDC");
  GP(set_interp,GdipIntFn,"GdipSetInterpolationMode"); GP(set_pixel_offset,GdipIntFn,"GdipSetPixelOffsetMode");
  GP(create_attr,GdipCreateAttrFn,"GdipCreateImageAttributes"); GP(set_wrap,GdipWrapFn,"GdipSetImageAttributesWrapMode");
  GP(draw,GdipDrawFn,"GdipDrawImageRectRectI");
#undef GP
  { GdipStartupInput in; memset(&in,0,sizeof in); in.version=1;
    if(gdip.startup(&gdip.token,&in,NULL)!=0) goto fail; }
  gdip.ready=1; return 0;
fail:
  FreeLibrary(gdip.dll); memset(&gdip,0,sizeof gdip); return -1;
}
static void gdip_close(void) {
  if(!gdip.ready) return;
  gdip.shutdown(gdip.token);
  FreeLibrary(gdip.dll); memset(&gdip,0,sizeof gdip);
}
static void dispose_image(Node *n) {
  if(n->gimg && gdip.ready) gdip.dispose(n->gimg);
  free(n->gpix);
  n->gimg=NULL; n->gpix=NULL; n->img_w=n->img_h=0;
}
/* Make a self contained 32bpp ARGB copy of `src` and dispose `src`; NULL when
 * the image cannot be decoded (the copy reads, and so validates, every pixel). */
static void *finish_bitmap(void *src) {
  UINT w=0,h=0; void *copy=NULL;
  if(!src) return NULL;
  if(gdip.validate(src)!=0 || gdip.width(src,&w)!=0 || gdip.height(src,&h)!=0 || w==0 || h==0 || w>65535 || h>65535) { gdip.dispose(src); return NULL; }
  if(gdip.clone_area(0,0,(int)w,(int)h,0x0026200A,src,&copy)!=0) copy=NULL;
  gdip.dispose(src);
  return copy;
}
static void *decode_encoded(const unsigned char *data,int len) {
  if(len<=0 || gdip_init()!=0) return NULL;
  HGLOBAL hg=GlobalAlloc(GMEM_MOVEABLE,(SIZE_T)len); if(!hg) return NULL;
  void *p=GlobalLock(hg); if(!p) { GlobalFree(hg); return NULL; }
  memcpy(p,data,(size_t)len); GlobalUnlock(hg);
  IStream *st=NULL;
  if(CreateStreamOnHGlobal(hg,TRUE,&st)!=S_OK || !st) { GlobalFree(hg); return NULL; }
  void *bmp=NULL;
  if(gdip.from_stream(st,&bmp)!=0) bmp=NULL;
  void *copy=finish_bitmap(bmp);
  IStream_Release(st); /* also frees the memory (delete on release) */
  return copy;
}
/* A bitmap made from scan0 keeps reading the caller's buffer (cloning it does not copy the pixels),
 * so the BGRA buffer is returned in `*pixels` and lives as long as the bitmap. */
static void *decode_rgba(int w,int h,const unsigned char *rgba,unsigned char **pixels) {
  *pixels=NULL;
  if(gdip_init()!=0) return NULL;
  unsigned char *bgra=malloc((size_t)w*(size_t)h*4); if(!bgra) return NULL;
  for(int i=0;i<w*h;i++) { bgra[i*4+0]=rgba[i*4+2]; bgra[i*4+1]=rgba[i*4+1]; bgra[i*4+2]=rgba[i*4+0]; bgra[i*4+3]=rgba[i*4+3]; }
  void *bmp=NULL;
  if(gdip.from_scan0(w,h,w*4,0x0026200A,bgra,&bmp)!=0 || !bmp) { free(bgra); return NULL; }
  *pixels=bgra;
  return bmp;
}
static void paint_image(Node *n,HDC dc) {
  RECT rc; GetClientRect(n->widget,&rc);
  int bw=rc.right-rc.left, bh=rc.bottom-rc.top;
  COLORREF behind=surface_behind(n);
  COLORREF back=(n->vis && n->vis->has_bg) ? blend(n->vis->bg,n->vis->opacity1000,behind) : behind;
  FillRect(dc,&rc,brush_for(back));
  if(!n->gimg || n->img_w<=0 || n->img_h<=0 || bw<=0 || bh<=0 || !gdip.ready) return;
  double iw=n->img_w, ih=n->img_h;
  double s=win_scale(n->win_id)/100.0; /* one image pixel is one logical pixel */
  double dx=0,dy=0,dw=bw,dh=bh, sx=0,sy=0,sw=iw,sh=ih;
  if(n->fit==0) {
    double r=bw/iw<bh/ih ? bw/iw : bh/ih;
    dw=iw*r; dh=ih*r; dx=(bw-dw)/2; dy=(bh-dh)/2;
  } else if(n->fit==1) {
    double r=bw/iw>bh/ih ? bw/iw : bh/ih;
    sw=bw/r; sh=bh/r; sx=(iw-sw)/2; sy=(ih-sh)/2;
  } else if(n->fit==3) {
    double pw=iw*s, ph=ih*s;
    if(pw<=bw) { dx=(bw-pw)/2; dw=pw; } else { sx=(pw-bw)/2/s; sw=bw/s; }
    if(ph<=bh) { dy=(bh-ph)/2; dh=ph; } else { sy=(ph-bh)/2/s; sh=bh/s; }
  }
  void *g=NULL;
  if(gdip.graphics_from_hdc(dc,&g)!=0 || !g) return;
  void *attr=NULL;
  { /* magnifying: plain bilinear (the high quality modes wash a tiny source out into its surroundings); a tiny source
       blown up 16x or more is drawn as crisp pixels; shrinking keeps the high quality filter */
    double fx=sw>0 ? dw/sw : 1, fy=sh>0 ? dh/sh : 1;
    gdip.set_interp(g,(fx>=16 && fy>=16) ? 5 : (fx>=1 && fy>=1) ? 3 : 6);
  }
  gdip.set_pixel_offset(g,4); /* half: no half pixel shift when scaling */
  if(gdip.create_attr(&attr)==0 && attr) gdip.set_wrap(attr,3,0,FALSE); /* flipped tiles: no faded edge */
  gdip.draw(g,n->gimg,(int)(dx+0.5),(int)(dy+0.5),(int)(dw+0.5),(int)(dh+0.5),(int)(sx+0.5),(int)(sy+0.5),(int)(sw+0.5),(int)(sh+0.5),2,attr,NULL,NULL);
  if(attr) gdip.dispose_attr(attr);
  gdip.delete_graphics(g);
}
static LRESULT CALLBACK image_proc(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg) {
    case WM_ERASEBKGND: return 1;
    case WM_PAINT: {
      PAINTSTRUCT ps; HDC dc=BeginPaint(w,&ps);
      Node *n=by_widget(w); if(n && n->kind==10) paint_image(n,dc);
      EndPaint(w,&ps); return 0; }
    case WM_PRINTCLIENT: { /* PrintWindow: render into the caller's DC (used by the tests to read pixels) */
      Node *n=by_widget(w); if(n && n->kind==10) paint_image(n,(HDC)wp);
      return 0; }
  }
  return DefWindowProcW(w,msg,wp,lp);
}
/* common controls the progress bar and the slider are made of */
typedef struct { DWORD size; DWORD icc; } LunaInitCC;
typedef BOOL (WINAPI *InitCCFn)(const LunaInitCC *);
static void init_common_controls(void) {
  static int done;
  if(done) return;
  done=1;
  HMODULE cc=LoadLibraryW(L"comctl32.dll"); if(!cc) return;
  InitCCFn fn=(InitCCFn)GetProcAddress(cc,"InitCommonControlsEx");
  if(fn) { LunaInitCC in; in.size=sizeof in; in.icc=0x20|0x4; /* ICC_PROGRESS_CLASS | ICC_BAR_CLASSES */ fn(&in); }
}
#define LUNA_PBM_SETPOS (WM_USER+2)
#define LUNA_PBM_SETRANGE32 (WM_USER+6)
#define LUNA_TBM_GETPOS (WM_USER)
#define LUNA_TBM_SETPOS (WM_USER+5)
#define LUNA_TBM_SETRANGEMIN (WM_USER+7)
#define LUNA_TBM_SETRANGEMAX (WM_USER+8)
#define LUNA_TBM_SETPAGESIZE (WM_USER+21)
#define LUNA_TBM_SETLINESIZE (WM_USER+23)
static UINT_PTR sweep_timer;
static void CALLBACK sweep_proc(HWND h,UINT m,UINT_PTR id,DWORD t) {
  (void)h;(void)m;(void)id;(void)t;
  int any=0;
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || n->kind!=12 || !n->indeterminate || !n->widget) continue;
    any=1;
    n->sweep=(n->sweep+400)%10400;
    SendMessageW(n->widget,LUNA_PBM_SETPOS,(WPARAM)(n->sweep>10000 ? 10000 : n->sweep),0);
  }
  if(!any && sweep_timer) { KillTimer(NULL,sweep_timer); sweep_timer=0; }
}
/* One menu line, `S` or `I<TAB>id<TAB>enabled<TAB>shortcut<TAB>label`, appended to a popup menu. */
static void append_menu_line(HMENU menu,char *p) {
  if(p[0]=='S' && p[1]==0) { AppendMenuW(menu,MF_SEPARATOR,0,NULL); return; }
  if(!(p[0]=='I' && p[1]=='\t')) return;
  char *t1=strchr(p+2,'\t');
  char *t2=t1 ? strchr(t1+1,'\t') : NULL;
  char *t3=t2 ? strchr(t2+1,'\t') : NULL;
  if(!t1 || !t2 || !t3) return;
  *t1=0; *t2=0; *t3=0;
  int item_id=atoi(p+2), en=atoi(t1+1);
  const char *sc=t2+1, *lbl=t3+1;
  char full[256];
  if(sc[0]) snprintf(full,sizeof full,"%s\tCtrl+%c",lbl,(char)toupper((unsigned char)sc[0]));
  else snprintf(full,sizeof full,"%s",lbl);
  wchar_t *wl=wide((const unsigned char *)full,(int)strlen(full));
  if(wl) { AppendMenuW(menu,MF_STRING|(en?0:MF_GRAYED),(UINT_PTR)item_id,wl); free(wl); }
}
#define EDIT_OLDPROC_PROP L"LunaEditOldProc"
static LRESULT CALLBACK edit_menu_proc(HWND w,UINT msg,WPARAM wp,LPARAM lp);
static void paint_placeholder(Node *n,HWND w,HDC given);
static int set_context_menu(Node *n,const unsigned char *data,int len) {
  if(n->ctx_menu) { DestroyMenu(n->ctx_menu); n->ctx_menu=NULL; }
  if(len==0) return 0;
  char *buf=copy_cstr(data,len); if(!buf) return -1;
  HMENU m=CreatePopupMenu(); if(!m) { free(buf); return -1; }
  char *p=buf;
  while(*p) {
    char *nl=strchr(p,'\n'); if(nl) *nl=0;
    append_menu_line(m,p);
    if(!nl) break;
    p=nl+1;
  }
  free(buf);
  n->ctx_menu=m;
  /* an EDIT shows its own menu and keeps WM_CONTEXTMENU: subclass it */
  if(n->widget && (n->kind==5 || n->kind==9) && !n->oldproc) {
    WNDPROC old=(WNDPROC)SetWindowLongPtrW(n->widget,GWLP_WNDPROC,(LONG_PTR)edit_menu_proc);
    if(old && SetPropW(n->widget,EDIT_OLDPROC_PROP,(HANDLE)old)) n->oldproc=old;
    else if(old) SetWindowLongPtrW(n->widget,GWLP_WNDPROC,(LONG_PTR)old);
  }
  return 0;
}
static HWND host_window(Node *p,int win_id);
/* Pop up the context menu of the node under the right click: the control that
 * was clicked or its nearest ancestor with a menu, else the smallest container
 * of the clicked host (window or scroll panel) with one. */
static int show_context_menu(HWND host,HWND src,LPARAM lp) {
  POINT pt;
  if(lp==(LPARAM)-1) GetCursorPos(&pt); else { pt.x=(short)LOWORD(lp); pt.y=(short)HIWORD(lp); }
  Node *target=NULL;
  for(Node *n=by_widget(src);n;n=find(n->parent)) if(n->ctx_menu) { target=n; break; }
  if(!target) {
    POINT cp=pt; ScreenToClient(host,&cp);
    long best=0;
    for(Node *n=nodes;n;n=n->next) {
      if(n->dead || n->widget || !n->ctx_menu) continue;
      if(host_window(find(n->parent),n->win_id)!=host) continue;
      RECT r; frame_rect(n,&r);
      if(cp.x>=r.left && cp.x<r.right && cp.y>=r.top && cp.y<r.bottom) {
        long area=(long)(r.right-r.left)*(r.bottom-r.top);
        if(!target || area<best) { target=n; best=area; }
      }
    }
  }
  if(!target) return 0;
  Win *w=find_win(target->win_id); if(!w || !w->window) return 0;
  SetForegroundWindow(w->window);
  TrackPopupMenu(target->ctx_menu,TPM_RIGHTBUTTON|TPM_LEFTALIGN|TPM_TOPALIGN,pt.x,pt.y,0,w->window,NULL);
  PostMessageW(w->window,WM_NULL,0,0);
  return 1;
}
/* The original window procedure of a subclassed EDIT lives in a window property, not only in its node:
 * the node can already be gone (removed or being freed) while the control is torn down, and the original
 * procedure must still see WM_DESTROY / WM_NCDESTROY. */
static LRESULT CALLBACK edit_menu_proc(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
  WNDPROC old=(WNDPROC)GetPropW(w,EDIT_OLDPROC_PROP);
  if(!old) return DefWindowProcW(w,msg,wp,lp);
  if(msg==WM_CONTEXTMENU) {
    Node *n=by_widget(w);
    if(n && n->ctx_menu && show_context_menu(GetParent(w),w,lp)) return 0;
  }
  if(msg==WM_PAINT || msg==WM_PRINTCLIENT) {
    LRESULT r=CallWindowProcW(old,w,msg,wp,lp);
    Node *n=by_widget(w);
    if(n && n->kind==5 && n->placeholder && n->placeholder[0] && GetWindowTextLengthW(w)==0) paint_placeholder(n,w,msg==WM_PRINTCLIENT ? (HDC)wp : NULL);
    return r;
  }
  if(msg==WM_NCDESTROY) { /* last message: unhook before the original procedure frees its state */
    SetWindowLongPtrW(w,GWLP_WNDPROC,(LONG_PTR)old);
    RemovePropW(w,EDIT_OLDPROC_PROP);
  }
  return CallWindowProcW(old,w,msg,wp,lp);
}
/* WM_HSCROLL from a trackbar: a user move, reported once per position. */
static void slider_scrolled(HWND h) {
  Node *n=by_widget(h);
  if(!n || n->kind!=13 || suppress_change) return;
  int pos=(int)SendMessageW(n->widget,LUNA_TBM_GETPOS,0,0);
  if(pos==n->last_pos) return;
  n->last_pos=pos;
  enqueue(17,n->id,pos,0,NULL);
}

typedef BOOL (WINAPI *SetDpiContextFn)(HANDLE);
typedef UINT (WINAPI *GetDpiFn)(HWND);
typedef UINT (WINAPI *GetSysDpiFn)(void);
typedef BOOL (WINAPI *AdjustForDpiFn)(LPRECT,DWORD,BOOL,DWORD,UINT);
static void make_font(void) {
  NONCLIENTMETRICSW ncm; memset(&ncm,0,sizeof(ncm)); ncm.cbSize=sizeof(ncm);
  LOGFONTW lf; memset(&lf,0,sizeof(lf));
  if(SystemParametersInfoW(SPI_GETNONCLIENTMETRICS,sizeof(ncm),&ncm,0)) lf=ncm.lfMessageFont;
  else wcscpy(lf.lfFaceName,L"Segoe UI");
  lf.lfHeight=-MulDiv(12,base_scale,100);
  lf.lfWidth=0;
  base_lf=lf;
  HFONT next=CreateFontIndirectW(&lf);
  if(!next) return;
  HFONT old=font; font=next;
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || !n->widget || n->kind==6 || n->win_id!=0) continue; /* the other windows have their own font */
    if(n->vis) rebuild_font(n); /* styled fonts follow the DPI too */
    else SendMessageW(n->widget,WM_SETFONT,(WPARAM)font,TRUE);
  }
  drop_measure_font();
  if(old) DeleteObject(old);
}
/* A window other than 0 follows its own monitor's DPI: (re)make its default font at its scale and give it
 * to its controls (styled ones get their DPI scaled font again). */
static void make_win_font(Win *w) {
  if(!w || w->id==0) return;
  LOGFONTW lf=base_lf;
  lf.lfHeight=-MulDiv(12,w->scale,100);
  lf.lfWidth=0;
  HFONT next=CreateFontIndirectW(&lf);
  if(!next) return;
  HFONT old=w->font; w->font=next;
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || !n->widget || n->kind==6 || n->win_id!=w->id) continue;
    if(n->vis) rebuild_font(n);
    else SendMessageW(n->widget,WM_SETFONT,(WPARAM)next,TRUE);
  }
  if(old) DeleteObject(old);
}
static void init_scale(void) {
  const char *force=getenv("LUNA_FORCE_SCALE");
  if(force && atoi(force)>=50 && atoi(force)<=500) { forced_scale=atoi(force); base_scale=forced_scale; }
  HMODULE user=GetModuleHandleW(L"user32.dll");
  SetDpiContextFn set_ctx=user ? (SetDpiContextFn)GetProcAddress(user,"SetProcessDpiAwarenessContext") : NULL;
  if(set_ctx) set_ctx((HANDLE)(INT_PTR)-4); else SetProcessDPIAware();
  if(!forced_scale) {
    GetSysDpiFn sys=user ? (GetSysDpiFn)GetProcAddress(user,"GetDpiForSystem") : NULL;
    UINT dpi=sys ? sys() : 96;
    base_scale=(int)(dpi*100/96);
  }
}
static void adjust_for_scale_menu(RECT *r,DWORD style,int s,BOOL has_menu) {
  HMODULE user=GetModuleHandleW(L"user32.dll");
  AdjustForDpiFn adj=user ? (AdjustForDpiFn)GetProcAddress(user,"AdjustWindowRectExForDpi") : NULL;
  if(adj) adj(r,style,has_menu,0,(UINT)(s*96/100)); else AdjustWindowRectEx(r,style,has_menu,0);
}
static void adjust_for_scale(RECT *r,DWORD style,int s) { adjust_for_scale_menu(r,style,s,FALSE); }

static int logical_from_wide_sel(Node *n,int px) {
  if(n->kind!=9) return px;
  int len=0; wchar_t *t=edit_wide(n->widget,&len); if(!t) return px;
  int l=logical_from_edit(t,len,px); free(t); return l;
}
static void poll_state(void) {
  HWND f=GetFocus();
  Node *fn=f ? by_widget(f) : NULL;
  if(fn) vfocus=0; /* a native control took the real focus */
  int id=fn ? fn->id : 0;
  if(!fn && vfocus) {
    Node *vn=find(vfocus); Win *vw=vn ? find_win(vn->win_id) : NULL;
    if(!vn) vfocus=0;
    else if(f && vw && vw->window && GetAncestor(f,GA_ROOT)==vw->window) id=vfocus; /* its window holds the focus */
  }
  if(id!=focused_id) {
    if(focused_id) enqueue(5,focused_id,0,0,NULL);
    if(id) enqueue(5,id,1,0,NULL);
    focused_id=id;
  }
  if(fn && (fn->kind==5 || fn->kind==9)) {
    DWORD s=0,e=0; SendMessageW(fn->widget,EM_GETSEL,(WPARAM)&s,(LPARAM)&e);
    int ls=logical_from_wide_sel(fn,(int)s), le=logical_from_wide_sel(fn,(int)e);
    if(ls!=fn->sel_start || le!=fn->sel_end) { fn->sel_start=ls; fn->sel_end=le; enqueue(6,fn->id,ls,le,NULL); }
  }
}
static void place(Node *n) {
  if(!n->widget) return;
  RECT f; frame_rect(n,&f);
  /* a styled border is painted by the host: inset the control by each side's width; a label's text box is also
   * inset by its padding (the host paints the background behind both) */
  int bl,bt,br,bb; border_sides(n,&bl,&bt,&br,&bb);
  int pl,pt,pr,pb; padding_sides(n,&pl,&pt,&pr,&pb);
  int il=bl+pl, it=bt+pt, ir=br+pr, ib=bb+pb;
  int w=f.right-f.left-il-ir, h=f.bottom-f.top-it-ib;
  if(w<0) w=0; if(h<0) h=0;
  if(n->kind==11) {
    /* a drop-down list takes the height of the field plus the open list; the
     * window snaps back to the closed height */
    int sc=win_scale(n->win_id);
    int field=h-PXS(6,sc); if(field<1) field=1;
    SendMessageW(n->widget,CB_SETITEMHEIGHT,(WPARAM)-1,(LPARAM)field);
    MoveWindow(n->widget,f.left+il,f.top+it,w,h+PXS(220,sc),TRUE);
  } else MoveWindow(n->widget,f.left+il,f.top+it,w,h,TRUE);
  if(n->kind!=11) apply_region(n,w,h);
}
static void place_children(Node *scroll) {
  for(Node *c=nodes;c;c=c->next) {
    if(c->dead) continue;
    Node *p=find(c->parent); while(p && p->kind!=6) p=find(p->parent);
    if(p==scroll) place(c);
  }
}
static void scroll_limits(Node *n,int *max_x,int *max_y) {
  int s=win_scale(n->win_id);
  RECT c; GetClientRect(n->widget,&c);
  int bl,bt,br,bb; border_sides(n,&bl,&bt,&br,&bb); /* the layout's content extent includes the border the panel is inset by */
  int cw=PXS(n->content_w,s)-bl-br, ch=PXS(n->content_h,s)-bt-bb;
  if(cw<0) cw=0; if(ch<0) ch=0;
  *max_x=cw>c.right ? cw-c.right : 0; *max_y=ch>c.bottom ? ch-c.bottom : 0;
}
/* overflowX: scroll: the panel's own horizontal bar; the system shows it only when the content is wider than the panel. */
static void update_hbar(Node *n) {
  int s=win_scale(n->win_id);
  int bl,bt,br,bb; border_sides(n,&bl,&bt,&br,&bb);
  RECT c; GetClientRect(n->widget,&c);
  int wide=PXS(n->content_w,s)-bl-br; if(wide<0) wide=0;
  SCROLLINFO hi; memset(&hi,0,sizeof hi); hi.cbSize=sizeof hi; hi.fMask=SIF_RANGE|SIF_PAGE|SIF_POS;
  hi.nMin=0; hi.nMax=wide>0 ? wide-1 : 0; hi.nPage=(UINT)c.right; hi.nPos=n->scroll_x;
  SetScrollInfo(n->widget,SB_HORZ,&hi,TRUE);
}
static void update_scrollbar(Node *n) {
  int s=win_scale(n->win_id);
  /* each bar changes the client area the other one measures: the horizontal one is set before and after the vertical one */
  if(n->hscroll) update_hbar(n);
  SCROLLINFO si; memset(&si,0,sizeof si); si.cbSize=sizeof si; si.fMask=SIF_RANGE|SIF_PAGE|SIF_POS;
  RECT c; GetClientRect(n->widget,&c);
  int bl,bt,br,bb; border_sides(n,&bl,&bt,&br,&bb);
  int content=PXS(n->content_h,s)-bt-bb; if(content<0) content=0;
  si.nMin=0; si.nMax=content>0 ? content-1 : 0; si.nPage=(UINT)c.bottom; si.nPos=n->scroll_y;
  SetScrollInfo(n->widget,SB_VERT,&si,TRUE);
  if(n->hscroll) update_hbar(n);
}
static void scroll_to(Node *n,int x,int y,int report) {
  int s=win_scale(n->win_id);
  int mx,my; scroll_limits(n,&mx,&my);
  if(x<0) x=0; if(x>mx) x=mx; if(y<0) y=0; if(y>my) y=my;
  if(x==n->scroll_x && y==n->scroll_y) return;
  n->scroll_x=x; n->scroll_y=y;
  place_children(n); update_scrollbar(n);
  if(any_deco) InvalidateRect(n->widget,NULL,TRUE); /* painted decorations move with the content */
  if(report) enqueue(7,n->id,MulDiv(x,100,s),MulDiv(y,100,s),NULL);
}
static int key_event(const MSG *m) {
  int swallow=0, mods=0; char name[16]={0};
  int vk=(int)m->wParam;
  if(GetKeyState(VK_SHIFT)&0x8000) mods|=1;
  if(GetKeyState(VK_CONTROL)&0x8000) mods|=2|16;
  if(GetKeyState(VK_MENU)&0x8000) mods|=4;
  if((GetKeyState(VK_LWIN)|GetKeyState(VK_RWIN))&0x8000) mods|=8;
  const char *nav=NULL;
  switch(vk) {
  case VK_UP: nav="ArrowUp"; break; case VK_DOWN: nav="ArrowDown"; break;
  case VK_LEFT: nav="ArrowLeft"; break; case VK_RIGHT: nav="ArrowRight"; break;
  case VK_HOME: nav="Home"; break; case VK_END: nav="End"; break;
  case VK_PRIOR: nav="PageUp"; break; case VK_NEXT: nav="PageDown"; break;
  }
  if(nav) {
    strcpy(name,nav);
    /* protocol v10: a focused container owns the navigation keys (the dialog manager would move focus with them);
     * an input keeps them for its caret and the core still hears them */
    Node *fnode=focused_id ? find(focused_id) : NULL;
    swallow=fnode && (fnode->kind==1 || fnode->kind==2 || fnode->kind==4 || fnode->kind==6 || fnode->kind==10);
  }
  else if(vk==VK_TAB) { strcpy(name,"Tab"); swallow=1; }
  else if(vk==VK_RETURN) {
    strcpy(name,"Enter");
    /* Enter in a single-line <Input> also submits it (not on auto-repeat) */
    if(m->message==WM_KEYDOWN && !(m->lParam&0x40000000)) {
      HWND f=GetFocus(); Node *fn=f ? by_widget(f) : NULL;
      if(fn && fn->kind==5) enqueue(25,fn->id,0,0,NULL);
    }
  }
  else if(vk==VK_ESCAPE) strcpy(name,"Escape");
  else if(vk>=VK_F1 && vk<=VK_F12) snprintf(name,sizeof name,"F%d",vk-VK_F1+1);
  else if(mods&(2|4|8)) {
    UINT ch=MapVirtualKeyW((UINT)vk,MAPVK_VK_TO_CHAR)&0x7FFFFFFF;
    if(!ch) return 0;
    wchar_t w[2]={(wchar_t)ch,0}; w[0]=(wchar_t)towlower(w[0]);
    WideCharToMultiByte(CP_UTF8,0,w,1,name,(int)sizeof name-1,NULL,NULL);
  } else return 0;
  char *copy=_strdup(name); enqueue(8,0,mods,0,copy);
  return swallow;
}
static void handle_command(WPARAM wp,LPARAM lp) {
  if(!lp) {
    if(HIWORD(wp)==0 && LOWORD(wp)>0) enqueue(13,(int)LOWORD(wp),0,0,NULL);
    return;
  }
  Node *n=by_widget((HWND)lp); if(!n) return;
  WORD code=HIWORD(wp);
  if(n->kind==3 && code==BN_CLICKED) enqueue(2,n->id,0,0,NULL);
  else if(n->kind==11 && code==CBN_SELCHANGE) enqueue(16,n->id,(int)SendMessageW(n->widget,CB_GETCURSEL,0,0),0,NULL);
  else if((n->kind==7 || n->kind==8) && code==BN_CLICKED) {
    if(!suppress_change) enqueue(4,n->id,SendMessageW(n->widget,BM_GETCHECK,0,0)==BST_CHECKED,0,NULL);
  } else if((n->kind==5 || n->kind==9) && code==EN_CHANGE && !suppress_change) {
    char *text=edit_text(n->widget,n->kind==9);
    if(!text) { closed=1; wake(); }
    else enqueue(3,n->id,0,0,text);
  }
}
static void handle_wheel(WPARAM wp,LPARAM lp,int horizontal) {
  POINT pt={(short)LOWORD(lp),(short)HIWORD(lp)};
  HWND h=WindowFromPoint(pt);
  while(h) {
    Node *n=by_panel(h);
    if(n) {
      int s=win_scale(n->win_id);
      int delta=MulDiv((short)HIWORD(wp),PXS(48,s),WHEEL_DELTA);
      /* WM_MOUSEHWHEEL (tilt wheel, touchpad): positive is to the right; Shift + the wheel scrolls sideways too */
      if(horizontal) scroll_to(n,n->scroll_x+delta,n->scroll_y,1);
      else if(n->hscroll && (LOWORD(wp)&MK_SHIFT)) scroll_to(n,n->scroll_x-delta,n->scroll_y,1);
      else scroll_to(n,n->scroll_x,n->scroll_y-delta,1);
      return;
    }
    if(win_for_hwnd(h)) break;
    h=GetParent(h);
  }
}
/* The node whose cursor applies at the pointer. A control with a window of its own answers for itself; on the
 * surface of a host (window or scroll panel), the smallest container, or label (a STATIC lets the pointer through
 * to its host), under the pointer that has a cursor. */
static Node *cursor_node(HWND host,HWND src) {
  if(src==host) {
    POINT pt;
    if(GetCursorPos(&pt) && ScreenToClient(host,&pt)) {
      Node *best=NULL; long best_area=0;
      for(Node *n=nodes;n;n=n->next) {
        if(n->dead || n->cursor<=0 || (n->widget && n->kind!=2)) continue;
        if(host_window(find(n->parent),n->win_id)!=host) continue;
        RECT r; frame_rect(n,&r);
        if(pt.x>=r.left && pt.x<r.right && pt.y>=r.top && pt.y<r.bottom) {
          long area=(long)(r.right-r.left)*(r.bottom-r.top);
          if(!best || area<best_area) { best=n; best_area=area; }
        }
      }
      if(best) return best;
    }
  }
  return by_widget(src);
}
static LRESULT CALLBACK panel_proc(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg) {
    case WM_CTLCOLORSTATIC: case WM_CTLCOLOREDIT: case WM_CTLCOLORBTN: case WM_DRAWITEM: {
      LRESULT out=0; if(style_msg(w,msg,wp,lp,&out)) return out;
      break; }
    case WM_ERASEBKGND: {
      Node *pn=by_panel(w);
      LRESULT r;
      if(pn && pn->vis && pn->vis->has_bg) {
        RECT c; GetClientRect(w,&c);
        FillRect((HDC)wp,&c,brush_for(blend(pn->vis->bg,pn->vis->opacity1000,surface_behind(pn)))); r=1;
      } else r=DefWindowProcW(w,msg,wp,lp);
      if(pn && any_deco) paint_decos((HDC)wp,pn->win_id,pn);
      return r; }
    case WM_COMMAND: handle_command(wp,lp); return 0;
    case WM_HSCROLL: {
      /* A trackbar child reports through its parent with its own handle in lParam; the panel's own horizontal
       * scroll bar sends lParam 0. */
      if(lp) { slider_scrolled((HWND)lp); return 0; }
      Node *n=by_panel(w); if(!n) return 0;
      int s=win_scale(n->win_id);
      SCROLLINFO si; memset(&si,0,sizeof si); si.cbSize=sizeof si; si.fMask=SIF_ALL; GetScrollInfo(w,SB_HORZ,&si);
      int x=n->scroll_x, line=PXS(24,s);
      switch(LOWORD(wp)) {
        case SB_LINELEFT: x-=line; break; case SB_LINERIGHT: x+=line; break;
        case SB_PAGELEFT: x-=(int)si.nPage; break; case SB_PAGERIGHT: x+=(int)si.nPage; break;
        case SB_LEFT: x=0; break; case SB_RIGHT: x=si.nMax; break;
        case SB_THUMBTRACK: case SB_THUMBPOSITION: x=si.nTrackPos; break;
      }
      scroll_to(n,x,n->scroll_y,1); return 0; }
    case WM_CONTEXTMENU: if(show_context_menu(w,(HWND)wp,lp)) return 0; break;
    case WM_SETCURSOR:
      if(LOWORD(lp)==HTCLIENT) {
        Node *n=cursor_node(w,(HWND)wp);
        if(n && n->cursor>0) { SetCursor(load_cursor(n->cursor)); return TRUE; }
      }
      break;
    case WM_VSCROLL: {
      Node *n=by_panel(w); if(!n) return 0;
      int s=win_scale(n->win_id);
      SCROLLINFO si; memset(&si,0,sizeof si); si.cbSize=sizeof si; si.fMask=SIF_ALL; GetScrollInfo(w,SB_VERT,&si);
      int y=n->scroll_y, line=PXS(24,s);
      switch(LOWORD(wp)) {
        case SB_LINEUP: y-=line; break; case SB_LINEDOWN: y+=line; break;
        case SB_PAGEUP: y-=(int)si.nPage; break; case SB_PAGEDOWN: y+=(int)si.nPage; break;
        case SB_TOP: y=0; break; case SB_BOTTOM: y=si.nMax; break;
        case SB_THUMBTRACK: case SB_THUMBPOSITION: y=si.nTrackPos; break;
      }
      scroll_to(n,n->scroll_x,y,1); return 0; }
    case WM_MOUSEWHEEL: handle_wheel(wp,lp,0); return 0;
    case WM_MOUSEHWHEEL: handle_wheel(wp,lp,1); return 0;
  }
  return DefWindowProcW(w,msg,wp,lp);
}
/* ---- System tray and notifications (protocol v9, set ops 33..36) ----
 * A Shell_NotifyIconW icon of window 0 (uID 1). The shell reports the mouse through LUNA_WM_TRAY: a left click is
 * TrayActivated, a right click opens the tray's popup menu, whose items arrive as WM_COMMAND (MenuSelected) like
 * every other menu. A notification is a balloon / toast (NIF_INFO) on the tray icon; with no tray it uses a temporary
 * icon (uID 2) that a timer removes. LUNA_DISABLE_NOTIFY=1 records the notification without showing it. If the shell
 * is not running Shell_NotifyIconW fails: that is not an error for the app, nothing is shown. */
#define LUNA_WM_TRAY (WM_APP+2)
#define LUNA_TRAY_UID 1
#define LUNA_NOTE_UID 2
static int tray_shown, tray_menu_items, tray_clicks, tray_has_image, tray_notified;
static HMENU tray_menu;
static HICON tray_hicon;
static wchar_t tray_tip[128];
static char tray_text[512];
static char last_notify[8400];
static int notify_count, notify_shown;
static int note_icon_live;
static UINT_PTR note_timer;
static void fill_nid(NOTIFYICONDATAW *nid,HWND hwnd,UINT uid) {
  memset(nid,0,sizeof *nid);
  nid->cbSize=sizeof *nid; nid->hWnd=hwnd; nid->uID=uid;
}
static void CALLBACK note_timer_proc(HWND h,UINT m,UINT_PTR id,DWORD t) {
  (void)h;(void)m;(void)id;(void)t;
  Win *w0=find_win(0);
  if(note_icon_live && w0 && w0->window) { NOTIFYICONDATAW nid; fill_nid(&nid,w0->window,LUNA_NOTE_UID); Shell_NotifyIconW(NIM_DELETE,&nid); }
  note_icon_live=0;
  if(note_timer) { KillTimer(NULL,note_timer); note_timer=0; }
}
static void tray_clear_menu(void) {
  if(tray_menu) { DestroyMenu(tray_menu); tray_menu=NULL; }
  tray_menu_items=0;
}
static void tray_destroy(void) {
  Win *w0=find_win(0);
  if(tray_shown && w0 && w0->window) { NOTIFYICONDATAW nid; fill_nid(&nid,w0->window,LUNA_TRAY_UID); Shell_NotifyIconW(NIM_DELETE,&nid); }
  tray_shown=0;
  note_timer_proc(NULL,0,0,0);
  if(tray_hicon) { DestroyIcon(tray_hicon); tray_hicon=NULL; }
  tray_has_image=0;
  tray_clear_menu();
}
static void tray_nid_icon(NOTIFYICONDATAW *nid) {
  nid->hIcon=tray_hicon ? tray_hicon : LoadIconW(NULL,IDI_APPLICATION);
}
/* a left click is TrayActivated, a right click shows the menu */
static void tray_message(HWND hwnd,LPARAM lp) {
  switch(LOWORD(lp)) {
  case WM_LBUTTONUP:
    tray_clicks++; enqueue(28,0,0,0,NULL); break;
  case WM_RBUTTONUP: case WM_CONTEXTMENU:
    if(tray_menu && tray_menu_items>0) {
      POINT pt; GetCursorPos(&pt);
      SetForegroundWindow(hwnd); /* or the menu would not close when the user clicks elsewhere */
      TrackPopupMenu(tray_menu,TPM_RIGHTBUTTON|TPM_BOTTOMALIGN|TPM_LEFTALIGN,pt.x,pt.y,0,hwnd,NULL);
      PostMessageW(hwnd,WM_NULL,0,0);
    }
    break;
  }
}
/* id = menu text length, a = title length, b = tooltip length; payload: title, tooltip, menu */
static int tray_set(int menu_len,int title_len,int tip_len,const unsigned char *text,int len) {
  if(title_len<0 || tip_len<0 || menu_len<0 || (long)title_len+tip_len+menu_len!=len) return -1;
  wchar_t *wt=wide(text,title_len); if(!wt) return -1;
  wchar_t *wtip=wide(text+title_len,tip_len); if(!wtip) { free(wt); return -1; }
  char *menu=copy_cstr(text+title_len+tip_len,menu_len); if(!menu) { free(wt); free(wtip); return -1; }
  Win *w0=find_win(0);
  int rc=0;
  if(w0 && w0->window) {
    wcsncpy(tray_tip,wtip[0] ? wtip : wt,127); tray_tip[127]=0;
    NOTIFYICONDATAW nid; fill_nid(&nid,w0->window,LUNA_TRAY_UID);
    nid.uFlags=NIF_MESSAGE|NIF_ICON|NIF_TIP; nid.uCallbackMessage=LUNA_WM_TRAY;
    tray_nid_icon(&nid);
    wcsncpy(nid.szTip,tray_tip,127);
    if(!tray_shown) { if(Shell_NotifyIconW(NIM_ADD,&nid)) tray_shown=1; }
    else Shell_NotifyIconW(NIM_MODIFY,&nid);
    tray_clear_menu();
    if(*menu) {
      HMENU m=CreatePopupMenu();
      if(m) {
        char *p=menu;
        while(*p) {
          char *nl=strchr(p,'\n'); if(nl) *nl=0;
          if(p[0]=='I') tray_menu_items++;
          append_menu_line(m,p);
          if(!nl) break;
          p=nl+1;
        }
        tray_menu=m;
      }
    }
    snprintf(tray_text,sizeof tray_text,"%.*s",title_len<(int)sizeof tray_text-1 ? title_len : (int)sizeof tray_text-1,(const char *)text);
  }
  free(wt); free(wtip); free(menu);
  return rc;
}
static int tray_set_icon(int iw,int ih,const unsigned char *rgba,int len) {
  Win *w0=find_win(0);
  if(!w0 || !w0->window) return 0;
  HICON hicon=NULL;
  if(iw!=0) {
    if(iw<0 || ih<=0 || (long)iw*ih*4!=len) return -1;
    BITMAPV5HEADER bi; memset(&bi,0,sizeof bi);
    bi.bV5Size=sizeof bi; bi.bV5Width=iw; bi.bV5Height=-ih; bi.bV5Planes=1; bi.bV5BitCount=32;
    bi.bV5Compression=BI_BITFIELDS;
    bi.bV5RedMask=0x00FF0000; bi.bV5GreenMask=0x0000FF00; bi.bV5BlueMask=0x000000FF; bi.bV5AlphaMask=0xFF000000;
    HDC dc=GetDC(NULL);
    unsigned char *bits=NULL;
    HBITMAP color=CreateDIBSection(dc,(BITMAPINFO *)&bi,DIB_RGB_COLORS,(void **)&bits,NULL,0);
    ReleaseDC(NULL,dc);
    if(!color || !bits) { if(color) DeleteObject(color); return -1; }
    for(int i=0;i<iw*ih;i++) {
      bits[i*4+0]=rgba[i*4+2]; bits[i*4+1]=rgba[i*4+1]; bits[i*4+2]=rgba[i*4+0]; bits[i*4+3]=rgba[i*4+3];
    }
    HBITMAP mask=CreateBitmap(iw,ih,1,1,NULL);
    ICONINFO ii; memset(&ii,0,sizeof ii); ii.fIcon=TRUE; ii.hbmColor=color; ii.hbmMask=mask;
    hicon=CreateIconIndirect(&ii);
    DeleteObject(color); if(mask) DeleteObject(mask);
    if(!hicon) return -1;
  }
  if(tray_hicon) {
    HICON old=tray_hicon; tray_hicon=hicon; tray_has_image=hicon!=NULL;
    if(tray_shown) { NOTIFYICONDATAW nid; fill_nid(&nid,w0->window,LUNA_TRAY_UID); nid.uFlags=NIF_ICON; tray_nid_icon(&nid); Shell_NotifyIconW(NIM_MODIFY,&nid); }
    DestroyIcon(old);
  } else {
    tray_hicon=hicon; tray_has_image=hicon!=NULL;
    if(tray_shown) { NOTIFYICONDATAW nid; fill_nid(&nid,w0->window,LUNA_TRAY_UID); nid.uFlags=NIF_ICON; tray_nid_icon(&nid); Shell_NotifyIconW(NIM_MODIFY,&nid); }
  }
  return 0;
}
/* id = title length, payload: title then body */
static int notify_show(int title_len,const unsigned char *text,int len) {
  if(title_len<=0 || title_len>len) return -1;
  char *t8=copy_cstr(text,title_len); if(!t8) return -1;
  char *b8=copy_cstr(text+title_len,len-title_len); if(!b8) { free(t8); return -1; }
  snprintf(last_notify,sizeof last_notify,"%s\n%s",t8,b8);
  free(t8); free(b8);
  notify_count++;
  const char *off=getenv("LUNA_DISABLE_NOTIFY");
  if(off && *off && strcmp(off,"0")!=0) return 0;
  wchar_t *wt=wide(text,title_len), *wb=wide(text+title_len,len-title_len);
  Win *w0=find_win(0);
  if(wt && wb && w0 && w0->window) {
    NOTIFYICONDATAW nid; fill_nid(&nid,w0->window,tray_shown ? LUNA_TRAY_UID : LUNA_NOTE_UID);
    int ok=1;
    if(!tray_shown) {
      note_timer_proc(NULL,0,0,0); /* a previous temporary icon */
      nid.uFlags=NIF_ICON|NIF_TIP; nid.uCallbackMessage=0;
      tray_nid_icon(&nid);
      wcsncpy(nid.szTip,L"Luna Native",127);
      ok=Shell_NotifyIconW(NIM_ADD,&nid) ? 1 : 0;
      if(ok) note_icon_live=1;
    }
    if(ok) {
      nid.uFlags=NIF_INFO; nid.dwInfoFlags=NIIF_INFO;
      wcsncpy(nid.szInfoTitle,wt,63); nid.szInfoTitle[63]=0;
      wcsncpy(nid.szInfo,wb,255); nid.szInfo[255]=0;
      if(Shell_NotifyIconW(NIM_MODIFY,&nid)) notify_shown++;
      if(note_icon_live) {
        if(note_timer) KillTimer(NULL,note_timer);
        note_timer=SetTimer(NULL,0,10000,note_timer_proc);
      }
    }
  }
  free(wt); free(wb);
  return 0; /* best effort: no shell, no service, no toast is not an error */
}
static LRESULT CALLBACK proc(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg) {
    case LUNA_WM_TRAY: tray_message(w,lp); return 0;
    case WM_SIZE: {
      Win *win=win_for_hwnd(w);
      if(win) { win->width=LOWORD(lp); win->height=HIWORD(lp); win->resized=1; }
      PostMessageW(w,WM_APP,0,0); return 0; }
    case WM_GETMINMAXINFO: {
      Win *win=win_for_hwnd(w);
      if(win && (win->minw>0 || win->minh>0 || win->maxw>0 || win->maxh>0)) {
        MINMAXINFO *mm=(MINMAXINFO *)lp;
        int sc=win->scale>0 ? win->scale : 100;
        if(win->minw>0 || win->minh>0) {
          RECT r={0,0,PXS(win->minw,sc),PXS(win->minh,sc)};
          adjust_for_scale_menu(&r,WS_OVERLAPPEDWINDOW,sc,win->menu!=NULL);
          if(win->minw>0) mm->ptMinTrackSize.x=r.right-r.left;
          if(win->minh>0) mm->ptMinTrackSize.y=r.bottom-r.top;
        }
        if(win->maxw>0 || win->maxh>0) {
          RECT r={0,0,PXS(win->maxw,sc),PXS(win->maxh,sc)};
          adjust_for_scale_menu(&r,WS_OVERLAPPEDWINDOW,sc,win->menu!=NULL);
          if(win->maxw>0) mm->ptMaxTrackSize.x=r.right-r.left;
          if(win->maxh>0) mm->ptMaxTrackSize.y=r.bottom-r.top;
        }
        return 0;
      }
      break; }
    case WM_MOVE: {
      Win *win=win_for_hwnd(w);
      if(win && win->pos_known && !IsIconic(w)) { /* a minimized window sits at -32000,-32000: not a move */
        int x,y; win_pos(win,&x,&y);
        if(x!=win->px || y!=win->py) { win->px=x; win->py=y; enqueue(29,win->id,x,y,NULL); }
      }
      return 0; }
    case WM_DPICHANGED:
      if(!forced_scale) {
        Win *win=win_for_hwnd(w);
        RECT *r=(RECT *)lp; int ns=(int)(HIWORD(wp)*100/96);
        if(win) {
          int os=win->scale;
          if(ns>0 && os>0 && ns!=os) /* scroll offsets are physical pixels: keep the same logical position */
            for(Node *n=nodes;n;n=n->next)
              if(!n->dead && n->kind==6 && n->win_id==win->id) { n->scroll_x=MulDiv(n->scroll_x,ns,os); n->scroll_y=MulDiv(n->scroll_y,ns,os); }
          win->scale=ns; win->resized=1;
          if(win->id==0) { base_scale=ns; make_font(); } else make_win_font(win);
        }
        SetWindowPos(w,NULL,r->left,r->top,r->right-r->left,r->bottom-r->top,SWP_NOZORDER|SWP_NOACTIVATE);
        PostMessageW(w,WM_APP,0,0);
      }
      return 0;
    case WM_CTLCOLORSTATIC: case WM_CTLCOLOREDIT: case WM_CTLCOLORBTN: case WM_DRAWITEM: {
      LRESULT out=0; if(style_msg(w,msg,wp,lp,&out)) return out;
      break; }
    case WM_ERASEBKGND: {
      Win *win=win_for_hwnd(w);
      LRESULT r=DefWindowProcW(w,msg,wp,lp);
      if(win && any_deco) paint_decos((HDC)wp,win->id,NULL);
      return r; }
    case WM_COMMAND: handle_command(wp,lp); return 0;
    case WM_HSCROLL: slider_scrolled((HWND)lp); return 0;
    case WM_CONTEXTMENU: if(show_context_menu(w,(HWND)wp,lp)) return 0; break;
    case WM_MOUSEWHEEL: handle_wheel(wp,lp,0); return 0;
    case WM_MOUSEHWHEEL: handle_wheel(wp,lp,1); return 0;
    case WM_SETCURSOR:
      if(LOWORD(lp)==HTCLIENT) {
        Node *n=cursor_node(w,(HWND)wp);
        if(n && n->cursor>0) { SetCursor(load_cursor(n->cursor)); return TRUE; }
      }
      break;
    case WM_ACTIVATE: {
      Win *win=win_for_hwnd(w);
      if(win) enqueue(11,win->id,LOWORD(wp)!=WA_INACTIVE ? 1 : 0,0,NULL);
      return 0; }
    case WM_SETTINGCHANGE:
      if(lp && wcscmp((const wchar_t *)lp,L"ImmersiveColorSet")==0) {
        int d=detect_dark_theme();
        if(d!=last_dark) {
          last_dark=d;
          for(Win *x=wins;x;x=x->next) apply_dark_titlebar(x->window,d);
          enqueue(12,0,d,0,NULL);
        }
      }
      return 0;
    case WM_DROPFILES: {
      Win *win=win_for_hwnd(w);
      if(win) { drop_files(win,(HDROP)wp); return 0; }
      DragFinish((HDROP)wp);
      return 0; }
    case WM_CLOSE: {
      Win *win=win_for_hwnd(w);
      if(win) { enqueue(10,win->id,0,0,NULL); return 0; }
      break; }
    case WM_DESTROY: {
      Win *win=win_for_hwnd(w);
      if(win) { win->window=NULL; if(win->id==0) { closed=1; PostThreadMessageW(GetCurrentThreadId(),WM_APP,0,0); } }
      return 0; }
  }
  return DefWindowProcW(w,msg,wp,lp);
}

static Win *open_win(int id,const wchar_t *title,int lw,int lh) {
  if(find_win(id)) return NULL;
  int ww=lw>0?lw:360, hh=lh>0?lh:240;
  int initial_scale=base_scale;
  HINSTANCE instance=GetModuleHandleW(NULL);
  RECT frame={0,0,PXS(ww,base_scale),PXS(hh,base_scale)};
  adjust_for_scale(&frame,WS_OVERLAPPEDWINDOW,base_scale);
  Win *entry=calloc(1,sizeof(*entry)); if(!entry) return NULL;
  entry->id=id; entry->scale=base_scale; entry->next=wins; wins=entry;
  HWND hwnd=CreateWindowExW(0,L"LunaNativePrototype",title,WS_OVERLAPPEDWINDOW|WS_CLIPCHILDREN,CW_USEDEFAULT,CW_USEDEFAULT,frame.right-frame.left,frame.bottom-frame.top,NULL,NULL,instance,NULL);
  if(!hwnd) { wins=entry->next; free(entry); return NULL; }
  entry->window=hwnd;
  if(!forced_scale) {
    HMODULE user=GetModuleHandleW(L"user32.dll");
    GetDpiFn get=user ? (GetDpiFn)GetProcAddress(user,"GetDpiForWindow") : NULL;
    if(get) { UINT dpi=get(hwnd); if(dpi) { entry->scale=(int)(dpi*100/96); if(id==0) base_scale=entry->scale; } }
    if(entry->scale!=initial_scale) { /* it opened on a monitor of another DPI: give it the requested logical size there */
      RECT again={0,0,PXS(ww,entry->scale),PXS(hh,entry->scale)};
      adjust_for_scale(&again,WS_OVERLAPPEDWINDOW,entry->scale);
      SetWindowPos(hwnd,NULL,0,0,again.right-again.left,again.bottom-again.top,SWP_NOMOVE|SWP_NOZORDER|SWP_NOACTIVATE);
    }
  }
  if(id!=0) make_win_font(entry); /* its own default font at its own scale (window 0's is made by luna_windows_open) */
  apply_dark_titlebar(hwnd,last_dark);
  DragAcceptFiles(hwnd,TRUE);
  { RECT c; GetClientRect(hwnd,&c); entry->width=c.right; entry->height=c.bottom; }
  ShowWindow(hwnd,SW_SHOW); UpdateWindow(hwnd);
  win_pos(entry,&entry->px,&entry->py); entry->pos_known=1;
  return entry;
}

int luna_windows_open(void) {
  if(wins || nodes) return -1;
  HINSTANCE instance=GetModuleHandleW(NULL);
  if(!class_registered) {
    WNDCLASSW wc={0}; wc.style=CS_DBLCLKS; wc.lpfnWndProc=proc; wc.hInstance=instance; wc.lpszClassName=L"LunaNativePrototype"; wc.hCursor=LoadCursor(NULL,IDC_ARROW); wc.hbrBackground=(HBRUSH)(COLOR_WINDOW+1);
    if(!RegisterClassW(&wc) && GetLastError()!=ERROR_CLASS_ALREADY_EXISTS) return -1;
    WNDCLASSW pc={0}; pc.style=CS_DBLCLKS; pc.lpfnWndProc=panel_proc; pc.hInstance=instance; pc.lpszClassName=L"LunaNativeScroll"; pc.hCursor=LoadCursor(NULL,IDC_ARROW); pc.hbrBackground=(HBRUSH)(COLOR_WINDOW+1);
    if(!RegisterClassW(&pc) && GetLastError()!=ERROR_CLASS_ALREADY_EXISTS) return -1;
    WNDCLASSW ic={0}; ic.style=CS_HREDRAW|CS_VREDRAW|CS_DBLCLKS; ic.lpfnWndProc=image_proc; ic.hInstance=instance; ic.lpszClassName=L"LunaNativeImage"; ic.hCursor=LoadCursor(NULL,IDC_ARROW);
    if(!RegisterClassW(&ic) && GetLastError()!=ERROR_CLASS_ALREADY_EXISTS) return -1;
    class_registered=1;
  }
  init_scale();
  last_dark=detect_dark_theme();
  closed=0;
  if(!open_win(0,L"Luna Native",360,240)) return -1;
  make_font();
  return 0;
}

static HWND host_window(Node *p,int win_id) {
  while(p) { if(p->kind==6) return p->widget; p=find(p->parent); }
  Win *w=find_win(win_id);
  return w ? w->window : NULL;
}
/* ---- sibling order -------------------------------------------------------
 * Frames are absolute, but the z-order of the child windows is also the Tab
 * order (and the order UI Automation walks), so it must follow the core's
 * child order: Create at an index and Move. Every control of one parent window
 * is placed in tree pre-order with SetWindowPos (no window is destroyed,
 * activated or loses focus). */
static void sync_zorder(Node *n,int force) {
  if(!n->widget) return;
  HWND parent=GetParent(n->widget); if(!parent) return;
  int total=0,later=0;
  for(Node *x=nodes;x;x=x->next) {
    if(x->dead || !x->widget || GetParent(x->widget)!=parent) continue;
    total++;
    if(x!=n && z_cmp_nodes(x,n)>0) later++;
  }
  if(!later && !force) return;
  Node **all=calloc((size_t)total+1,sizeof(*all)); if(!all) return;
  int k=0;
  for(Node *x=nodes;x && k<total;x=x->next) {
    if(x->dead || !x->widget || GetParent(x->widget)!=parent) continue;
    all[k++]=x;
  }
  qsort(all,(size_t)k,sizeof(*all),z_cmp);
  HWND prev=HWND_TOP;
  for(int i=0;i<k;i++) {
    SetWindowPos(all[i]->widget,prev,0,0,0,0,SWP_NOMOVE|SWP_NOSIZE|SWP_NOACTIVATE|SWP_NOREDRAW);
    prev=all[i]->widget;
  }
  free(all);
}
static int descendant(Node *n,int id);
int luna_windows_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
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
    int children=0; for(Node *n=nodes;n;n=n->next) if(!n->dead && n->parent==parent) children++;
    if(index>children) return -1; /* any position up to the end; frames are absolute, order is bookkeeping */
    for(Node *n=nodes;n;n=n->next) if(!n->dead && n->parent==parent && n->index>=index) n->index++;
  }
  wchar_t *raw=wide(text,len); if(!raw) return -1;
  wchar_t *s=kind==9 ? to_crlf(raw) : raw; if(kind==9) free(raw);
  if(!s) return -1;
  Node *n=calloc(1,sizeof(*n)); if(!n) { free(s); return -1; }
  HWND child=NULL, owner=host_window(p,win_id);
  HINSTANCE inst=GetModuleHandleW(NULL);
  switch(kind) {
  case 2: child=CreateWindowExW(0,L"STATIC",s,WS_CHILD|WS_VISIBLE|SS_LEFT|SS_NOPREFIX|SS_NOTIFY,0,0,1,1,owner,NULL,inst,NULL); break;
  case 3: child=CreateWindowExW(0,L"BUTTON",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|BS_PUSHBUTTON,0,0,1,1,owner,NULL,inst,NULL); break;
  case 5: child=CreateWindowExW(0,L"EDIT",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|WS_BORDER|ES_AUTOHSCROLL,0,0,1,1,owner,NULL,inst,NULL); break;
  case 7: child=CreateWindowExW(0,L"BUTTON",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|BS_AUTOCHECKBOX,0,0,1,1,owner,NULL,inst,NULL); break;
  case 8: child=CreateWindowExW(0,L"BUTTON",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|BS_AUTOCHECKBOX|BS_PUSHLIKE,0,0,1,1,owner,NULL,inst,NULL); break;
  case 9: child=CreateWindowExW(0,L"EDIT",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|WS_BORDER|WS_VSCROLL|ES_MULTILINE|ES_AUTOVSCROLL|ES_WANTRETURN,0,0,1,1,owner,NULL,inst,NULL); break;
  case 6: child=CreateWindowExW(0,L"LunaNativeScroll",L"",WS_CHILD|WS_VISIBLE|WS_CLIPCHILDREN|WS_VSCROLL,0,0,1,1,owner,NULL,inst,NULL); break;
  case 10: child=CreateWindowExW(0,L"LunaNativeImage",L"",WS_CHILD|WS_VISIBLE,0,0,1,1,owner,NULL,inst,NULL); break;
  case 11: child=CreateWindowExW(0,L"COMBOBOX",L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP|WS_VSCROLL|CBS_DROPDOWNLIST,0,0,1,1,owner,NULL,inst,NULL); break;
  case 12: init_common_controls(); child=CreateWindowExW(0,L"msctls_progress32",L"",WS_CHILD|WS_VISIBLE|1/*PBS_SMOOTH*/,0,0,1,1,owner,NULL,inst,NULL);
    if(child) SendMessageW(child,LUNA_PBM_SETRANGE32,0,10000);
    break;
  case 13: init_common_controls(); child=CreateWindowExW(0,L"msctls_trackbar32",L"",WS_CHILD|WS_VISIBLE|WS_TABSTOP|0x10/*TBS_NOTICKS*/,0,0,1,1,owner,NULL,inst,NULL);
    if(child) { SendMessageW(child,LUNA_TBM_SETRANGEMIN,FALSE,0); SendMessageW(child,LUNA_TBM_SETRANGEMAX,TRUE,10000); }
    break;
  }
  free(s);
  if((kind!=1 && kind!=4) && !child) { free(n); return -1; }
  { HFONT df=win_font(win_id); if(child && kind!=6 && df) SendMessageW(child,WM_SETFONT,(WPARAM)df,TRUE); }
  n->id=id; n->parent=parent; n->index=index; n->kind=kind; n->win_id=win_id; n->widget=child; n->seq=++seq_counter;
  if(kind==13) n->ticks=10000;
  if(kind==6) n->panel=child;
  n->par=p;
  n->next=nodes; nodes=n;
  sync_zorder(n,0);
  return 0;
}
int luna_windows_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if(!n || !n->widget || n->kind==6) return -1;
  if(n->kind>=10) return 0; /* image, select, progress and slider show no text */
  wchar_t *raw=wide(text,len); if(!raw) return -1;
  wchar_t *s=n->kind==9 ? to_crlf(raw) : raw; if(n->kind==9) free(raw);
  if(!s) return -1;
  suppress_change=1; int ok=SetWindowTextW(n->widget,s); suppress_change=0; free(s); return ok?0:-1;
}

static int apply_menu(Win *w,const unsigned char *data,int len) {
  if(len==0) {
    SetMenu(w->window,NULL);
    if(w->menu) { DestroyMenu(w->menu); w->menu=NULL; }
    DrawMenuBar(w->window);
    { RECT c; GetClientRect(w->window,&c); w->width=c.right; w->height=c.bottom; }
    return 0;
  }
  char *buf=copy_cstr(data,len); if(!buf) return -1;
  HMENU bar=CreateMenu(); if(!bar) { free(buf); return -1; }
  HMENU cur_sub=NULL;
  char *p=buf;
  while(*p) {
    char *nl=strchr(p,'\n'); if(nl) *nl=0;
    if(p[0]=='M' && p[1]=='\t') {
      cur_sub=CreatePopupMenu();
      wchar_t *wt=wide((const unsigned char *)(p+2),(int)strlen(p+2));
      if(cur_sub && wt) AppendMenuW(bar,MF_POPUP,(UINT_PTR)cur_sub,wt);
      free(wt);
    } else if(p[0]=='S' && cur_sub) {
      AppendMenuW(cur_sub,MF_SEPARATOR,0,NULL);
    } else if(p[0]=='I' && p[1]=='\t' && cur_sub) {
      char *t1=strchr(p+2,'\t');
      char *t2=t1 ? strchr(t1+1,'\t') : NULL;
      char *t3=t2 ? strchr(t2+1,'\t') : NULL;
      if(t1 && t2 && t3) {
        *t1=0; *t2=0; *t3=0;
        int item_id=atoi(p+2);
        int en=atoi(t1+1);
        const char *sc=t2+1;
        const char *lbl=t3+1;
        char full[256];
        if(sc[0]) snprintf(full,sizeof full,"%s\tCtrl+%c",lbl,(char)toupper((unsigned char)sc[0]));
        else snprintf(full,sizeof full,"%s",lbl);
        wchar_t *wl=wide((const unsigned char *)full,(int)strlen(full));
        if(wl) {
          AppendMenuW(cur_sub,MF_STRING|(en?0:MF_GRAYED),(UINT_PTR)item_id,wl);
          free(wl);
        }
      }
    }
    if(!nl) break;
    p=nl+1;
  }
  free(buf);
  HMENU old=w->menu; w->menu=bar;
  SetMenu(w->window,bar); DrawMenuBar(w->window);
  if(old) DestroyMenu(old);
  { RECT c; GetClientRect(w->window,&c); w->width=c.right; w->height=c.bottom; }
  return 0;
}

static int apply_icon(Win *w,int iw,int ih,const unsigned char *rgba,int len) {
  if(iw<=0 || ih<=0 || len!=iw*ih*4) return -1;
  BITMAPV5HEADER bi; memset(&bi,0,sizeof bi);
  bi.bV5Size=sizeof bi; bi.bV5Width=iw; bi.bV5Height=-ih; bi.bV5Planes=1; bi.bV5BitCount=32;
  bi.bV5Compression=BI_BITFIELDS;
  bi.bV5RedMask=0x00FF0000; bi.bV5GreenMask=0x0000FF00; bi.bV5BlueMask=0x000000FF; bi.bV5AlphaMask=0xFF000000;
  HDC dc=GetDC(NULL);
  unsigned char *bits=NULL;
  HBITMAP color=CreateDIBSection(dc,(BITMAPINFO *)&bi,DIB_RGB_COLORS,(void **)&bits,NULL,0);
  ReleaseDC(NULL,dc);
  if(!color || !bits) { if(color) DeleteObject(color); return -1; }
  for(int i=0;i<iw*ih;i++) {
    bits[i*4+0]=rgba[i*4+2]; bits[i*4+1]=rgba[i*4+1]; bits[i*4+2]=rgba[i*4+0]; bits[i*4+3]=rgba[i*4+3];
  }
  HBITMAP mask=CreateBitmap(iw,ih,1,1,NULL);
  ICONINFO ii; memset(&ii,0,sizeof ii); ii.fIcon=TRUE; ii.hbmColor=color; ii.hbmMask=mask;
  HICON hicon=CreateIconIndirect(&ii);
  DeleteObject(color); if(mask) DeleteObject(mask);
  if(!hicon) return -1;
  SendMessageW(w->window,WM_SETICON,ICON_SMALL,(LPARAM)hicon);
  SendMessageW(w->window,WM_SETICON,ICON_BIG,(LPARAM)hicon);
  if(w->icon) DestroyIcon(w->icon);
  w->icon=hicon;
  return 0;
}

static void remove_nodes_for_window(int win_id) {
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
  for(Node *n=nodes;n;n=n->next) if(n->dead && n->id==focused_id) focused_id=0;
  Node **p=&nodes; while(*p) { Node *n=*p; if(n->dead) { *p=n->next; free_node(n); } else p=&n->next; }
}

static void fmt_col(char *buf,int has,unsigned c) { if(has) snprintf(buf,10,"%08x",c); else { buf[0]='-'; buf[1]=0; } }
static int apply_visual(Node *n,const Vis *v) {
  if(!n->vis) { n->vis=calloc(1,sizeof(Vis)); if(!n->vis) return -1; }
  *n->vis=*v;
  if(v->has_bg || v->has_bc || v->radius100>0) any_deco=1;
  if(n->widget && n->kind!=6) {
    HWND h=n->widget;
    rebuild_font(n);
    LONG_PTR st=GetWindowLongPtrW(h,GWL_STYLE), ns=st;
    int al=v->align<0 ? 0 : v->align;
    if(n->kind==2) ns=(ns&~(LONG_PTR)0x1F)|(al==1 ? SS_CENTER : al==2 ? SS_RIGHT : SS_LEFT);
    else if(n->kind==5 || n->kind==9) {
      ns=(ns&~(LONG_PTR)(ES_CENTER|ES_RIGHT))|(al==1 ? ES_CENTER : al==2 ? ES_RIGHT : ES_LEFT);
      if(border_px(n)>0) ns&=~(LONG_PTR)WS_BORDER; else ns|=(LONG_PTR)WS_BORDER; /* a styled border replaces the native one */
    } else if(n->kind==3) {
      n->owner_draw = (v->has_color || v->has_bg || border_px(n)>0 || v->radius100>0 || v->align>=0 || v->opacity1000<1000) ? 1 : 0;
      ns=(ns&~(LONG_PTR)BS_TYPEMASK)|(n->owner_draw ? BS_OWNERDRAW : BS_PUSHBUTTON);
    }
    if(ns!=st) {
      SetWindowLongPtrW(h,GWL_STYLE,ns);
      SetWindowPos(h,NULL,0,0,0,0,SWP_NOMOVE|SWP_NOSIZE|SWP_NOZORDER|SWP_NOACTIVATE|SWP_FRAMECHANGED);
    }
    if(n->w || n->h) place(n);
    InvalidateRect(h,NULL,TRUE);
  } else if(n->widget && n->kind==6) { /* a scroll panel: border inset and rounded corners */
    int want_h=v->scroll_x!=0;
    if(want_h!=n->hscroll) {
      /* overflowX: scroll adds the panel's own horizontal scroll bar (WS_HSCROLL); without it the bar is removed */
      n->hscroll=want_h;
      LONG_PTR st=GetWindowLongPtrW(n->widget,GWL_STYLE);
      st = want_h ? (st|(LONG_PTR)WS_HSCROLL) : (st&~(LONG_PTR)WS_HSCROLL);
      SetWindowLongPtrW(n->widget,GWL_STYLE,st);
      if(!want_h) ShowScrollBar(n->widget,SB_HORZ,FALSE);
      SetWindowPos(n->widget,NULL,0,0,0,0,SWP_NOMOVE|SWP_NOSIZE|SWP_NOZORDER|SWP_NOACTIVATE|SWP_FRAMECHANGED);
    }
    if(n->w || n->h) { place(n); place_children(n); update_scrollbar(n); }
    InvalidateRect(n->widget,NULL,TRUE);
  }
  invalidate_host(n);
  if(getenv("LUNA_VISUAL_READBACK")) {
    int px=0, wt=0;
    if(n->widget && n->kind!=6) {
      HFONT hf=(HFONT)SendMessageW(n->widget,WM_GETFONT,0,0); LOGFONTW lf;
      if(hf && GetObjectW(hf,sizeof lf,&lf)) { px=lf.lfHeight<0 ? -lf.lfHeight : lf.lfHeight; wt=lf.lfWeight; }
    }
    char c[10], b[10], k[10]; fmt_col(c,v->has_color,v->color); fmt_col(b,v->has_bg,v->bg); fmt_col(k,v->has_bc,v->bc);
    fprintf(stderr,"luna-visual: id=%d color=%s bg=%s border=%s/%d radius=%d opacity=%d font_px=%d weight=%d ownerdraw=%d gdi=%lu\n",
      n->id,c,b,k,border_px(n),radius_px(n),v->opacity1000,px,wt,n->owner_draw,(unsigned long)GetGuiResources(GetCurrentProcess(),GR_GDIOBJECTS));
    fflush(stderr);
  }
  return 0;
}

/* op: 1 checked, 2 enabled, 3 focus, 4 selection, 5 scroll-to, 6 cursor,
 * 7 open-window, 8 close-window, 9 set-title, 10 set-icon, 11 set-menu,
 * 12 set-clipboard, 13 read-clipboard, 14 open-file, 15 save-file, 16 message,
 * 17 set-window-size, 18 set-visual-style, 19 set-measure-font,
 * 20 set-image, 21 set-image-fit, 22 set-options, 23 set-selected,
 * 24 set-progress, 25 set-slider-ticks, 26 set-slider-position,
 * 27 set-context-menu, 28 move */
/* ---- Protocol v10 ops 37..45 ---- */
static int set_tag_timer(int tag,int delay);
static int work_area(RECT *r) { return SystemParametersInfoW(SPI_GETWORKAREA,0,r,0) ? 1 : 0; }
/* After a size limit changed: bring a window that is outside it back inside. */
static void clamp_to_limits(Win *w) {
  int sc=w->scale>0 ? w->scale : 100;
  RECT c; if(!GetClientRect(w->window,&c)) return;
  int cw=MulDiv(c.right,100,sc), ch=MulDiv(c.bottom,100,sc), nw=cw, nh=ch;
  if(w->minw>0 && nw<w->minw) nw=w->minw;
  if(w->maxw>0 && nw>w->maxw) nw=w->maxw;
  if(w->minh>0 && nh<w->minh) nh=w->minh;
  if(w->maxh>0 && nh>w->maxh) nh=w->maxh;
  if(nw==cw && nh==ch) return;
  RECT f={0,0,PXS(nw,sc),PXS(nh,sc)};
  adjust_for_scale_menu(&f,WS_OVERLAPPEDWINDOW,sc,w->menu!=NULL);
  SetWindowPos(w->window,NULL,0,0,f.right-f.left,f.bottom-f.top,SWP_NOMOVE|SWP_NOZORDER|SWP_NOACTIVATE);
  if(GetClientRect(w->window,&c)) { w->width=c.right; w->height=c.bottom; }
}
static int v10_set(int op,int id,int a,int b) {
  if(op==38) { /* blur: no node keeps keyboard focus, the windows keep it */
    vfocus=0;
    HWND f=GetFocus();
    if(f) for(Win *w=wins;w;w=w->next) if(w->window && f!=w->window && GetAncestor(f,GA_ROOT)==w->window) SetFocus(w->window);
    poll_state(); return 0; }
  if(op==39) return set_tag_timer(id,a); /* id = tag, a = delay in ms */
  if(op==37) { /* set-focusable */
    Node *n=find(id); if(!n) return -1;
    if(!(n->kind==1 || n->kind==2 || n->kind==4 || n->kind==6 || n->kind==10)) return 0; /* native controls always take focus */
    n->focusable=a!=0;
    if(!n->focusable && vfocus==id) { vfocus=0; poll_state(); }
    return 0; }
  Win *w=find_win(id); if(!w || !w->window) return -1;
  int sc=w->scale>0 ? w->scale : 100;
  switch(op) {
  case 40: /* focus-window */
    if(IsIconic(w->window)) ShowWindow(w->window,SW_RESTORE);
    BringWindowToTop(w->window);
    SetForegroundWindow(w->window); /* best effort: the system may refuse to take the foreground from another process */
    return 0;
  case 41: if(a<0 || b<0) return -1; w->minw=a; w->minh=b; clamp_to_limits(w); return 0;
  case 42: if(a<0 || b<0) return -1; w->maxw=a; w->maxh=b; clamp_to_limits(w); return 0;
  case 43: /* set-window-position: the top-left corner of the frame in logical pixels */
    return SetWindowPos(w->window,NULL,PXS(a,sc),PXS(b,sc),0,0,SWP_NOSIZE|SWP_NOZORDER|SWP_NOACTIVATE) ? 0 : -1;
  case 44: { /* center-window: the middle of the primary monitor's work area */
    RECT wa, r;
    if(!work_area(&wa) || !GetWindowRect(w->window,&r)) return -1;
    int ww=r.right-r.left, wh=r.bottom-r.top;
    int x=wa.left+((wa.right-wa.left)-ww)/2, y=wa.top+((wa.bottom-wa.top)-wh)/2;
    if(x<wa.left) x=wa.left;
    if(y<wa.top) y=wa.top;
    return SetWindowPos(w->window,NULL,x,y,0,0,SWP_NOSIZE|SWP_NOZORDER|SWP_NOACTIVATE) ? 0 : -1; }
  case 45: /* set-always-on-top */
    return SetWindowPos(w->window,a ? HWND_TOPMOST : HWND_NOTOPMOST,0,0,0,0,SWP_NOMOVE|SWP_NOSIZE|SWP_NOACTIVATE) ? 0 : -1;
  }
  return -1;
}
int luna_windows_set(int op,int id,int a,int b,const unsigned char *text,int len) {
  if(op>=37 && op<=45) return v10_set(op,id,a,b);
  if(op>=1 && op<=6) {
    Node *n=find(id); if(!n) return -1;
    switch(op) {
    case 1:
      if(!n->widget || (n->kind!=7 && n->kind!=8)) return -1;
      suppress_change=1; SendMessageW(n->widget,BM_SETCHECK,a?BST_CHECKED:BST_UNCHECKED,0); suppress_change=0; return 0;
    case 2:
      if(!n->widget || n->kind==6) return -1;
      EnableWindow(n->widget,a?TRUE:FALSE); return 0;
    case 3:
      if(n->kind==1 || n->kind==2 || n->kind==4 || n->kind==6 || (n->kind==10 && n->focusable)) {
        if(!n->focusable) return -1; /* protocol v10: only what SetFocusable made focusable */
        set_vfocus(n); return 0;
      }
      if(!n->widget) return -1;
      SetFocus(n->widget); poll_state(); return 0;
    case 4: {
      if(!n->widget || (n->kind!=5 && n->kind!=9)) return -1;
      int s=a<b?a:b, e=a<b?b:a;
      if(n->kind==9) {
        int tl=0; wchar_t *t=edit_wide(n->widget,&tl); if(!t) return -1;
        s=edit_from_logical(t,tl,s); e=edit_from_logical(t,tl,e); free(t);
      }
      SendMessageW(n->widget,EM_SETSEL,(WPARAM)s,(LPARAM)e); poll_state(); return 0; }
    case 5: {
      if(!n->widget || n->kind!=6) return -1;
      int sc=win_scale(n->win_id);
      scroll_to(n,PXS(a,sc),PXS(b,sc),0); return 0; }
    case 6:
      if(a<0 || a>7) return -1;
      n->cursor=a; return 0;
    }
  }
  if(op>=29 && op<=31) {
    Node *n=find(id); if(!n) return -1;
    if(op==29) return set_interactive(n,a); /* a = bits: 1 click, 2 double-click, 4 hover, 8 press, 16 drag */
    if(op==30) return set_placeholder(n,text,len);
    return set_password(n,a);
  }
  if(op>=33 && op<=36) {
    if(op==33) return tray_set(id,a,b,text,len);
    if(op==34) return tray_set_icon(a,b,text,len);
    if(op==35) { tray_destroy(); return 0; }
    return notify_show(id,text,len);
  }
  if(op==32) { /* open-external: payload = the target (id, a, b unused) */
    char *t=copy_cstr(text,len); if(!t) return -1;
    int rc=open_external(t); free(t); return rc;
  }
  if(op>=20 && op<=28) {
    Node *n=find(id); if(!n) return -1;
    switch(op) {
    case 20: { /* set-image: a=-1 clears, a,b>0 raw RGBA8, otherwise an encoded PNG/JPEG */
      if(n->kind!=10 || !n->widget) return -1;
      void *img=NULL; UINT iw=0, ih=0; unsigned char *pix=NULL;
      if(a==-1) {
        /* cleared */
      } else if(a>0 && b>0) {
        if(a>65535 || b>65535 || (long long)a*b*4!=(long long)len) return -1;
        img=decode_rgba(a,b,text,&pix);
      } else {
        img=decode_encoded(text,len);
      }
      if(img) { gdip.width(img,&iw); gdip.height(img,&ih); }
      dispose_image(n);
      n->gimg=img; n->gpix=pix; n->img_w=(int)iw; n->img_h=(int)ih;
      InvalidateRect(n->widget,NULL,FALSE);
      if(a!=-1) enqueue(18,id,(int)iw,(int)ih,NULL);
      return 0; }
    case 21:
      if(n->kind!=10 || a<0 || a>3 || !n->widget) return -1;
      n->fit=a; InvalidateRect(n->widget,NULL,FALSE); return 0;
    case 22: { /* options joined by newlines; a = how many */
      if(n->kind!=11 || a<0 || !n->widget) return -1;
      char *buf=copy_cstr(text,len); if(!buf) return -1;
      SendMessageW(n->widget,CB_RESETCONTENT,0,0);
      char *p=buf;
      for(int i=0;i<a;i++) {
        char *nl=strchr(p,'\n'); if(nl) *nl=0;
        wchar_t *w=wide((const unsigned char *)p,(int)strlen(p));
        if(w) { SendMessageW(n->widget,CB_ADDSTRING,0,(LPARAM)w); free(w); }
        if(!nl) break;
        p=nl+1;
      }
      free(buf); return 0; }
    case 23:
      if(n->kind!=11 || !n->widget) return -1;
      SendMessageW(n->widget,CB_SETCURSEL,(WPARAM)(a<0 ? -1 : a),0); return 0;
    case 24: {
      if(n->kind!=12 || a<0 || a>10000 || !n->widget) return -1;
      n->indeterminate=b!=0;
      SendMessageW(n->widget,LUNA_PBM_SETPOS,(WPARAM)a,0);
      if(b) { n->sweep=0; if(!sweep_timer) sweep_timer=SetTimer(NULL,0,60,sweep_proc); }
      return 0; }
    case 25:
      if(n->kind!=13 || a<1 || !n->widget) return -1;
      n->ticks=a;
      SendMessageW(n->widget,LUNA_TBM_SETRANGEMIN,FALSE,0);
      SendMessageW(n->widget,LUNA_TBM_SETRANGEMAX,TRUE,a);
      SendMessageW(n->widget,LUNA_TBM_SETLINESIZE,0,a>=1000 ? a/100 : 1);
      SendMessageW(n->widget,LUNA_TBM_SETPAGESIZE,0,a>=10 ? a/10 : 1);
      return 0;
    case 26:
      if(n->kind!=13 || !n->widget) return -1;
      n->last_pos=a;
      SendMessageW(n->widget,LUNA_TBM_SETPOS,TRUE,a); return 0;
    case 27: return set_context_menu(n,text,len);
    case 28: { /* move: order is bookkeeping here (frames are absolute) */
      if(n->parent!=a) return -1;
      if(n->parent<=0) return b==0 ? 0 : -1;
      int siblings=0; for(Node *x=nodes;x;x=x->next) if(!x->dead && x->parent==a) siblings++;
      if(b<0 || b>=siblings) return -1;
      int from=n->index;
      for(Node *x=nodes;x;x=x->next) {
        if(x->dead || x->parent!=a || x==n) continue;
        if(from<b && x->index>from && x->index<=b) x->index--;
        else if(from>b && x->index>=b && x->index<from) x->index++;
      }
      n->index=b;
      for(Node *x=nodes;x;x=x->next) if(!x->dead && (x==n || descendant(x,id))) sync_zorder(x,1);
      return 0; }
    }
  }
  Win *w0=find_win(0);
  HWND owner=w0 ? w0->window : NULL;
  switch(op) {
  case 18: { /* set-visual-style: a=border width*100, payload = encode_visual line */
    Node *n=find(id); if(!n) return -1;
    Vis v; memset(&v,0,sizeof v);
    if(parse_visual(text,len,a,&v)!=0) return -1;
    return apply_visual(n,&v); }
  case 19: { /* set-measure-font: a=size*100 (0 = default), b=weight, payload = family */
    char *f=copy_cstr(text,len); if(!f) return -1;
    mfont_size=a; mfont_weight=b;
    snprintf(mfont_family,sizeof mfont_family,"%s",f);
    free(f); drop_measure_font(); return 0; }
  case 7: { /* open-window */
    if(id<=0) return -1;
    wchar_t *t=wide(text,len); if(!t) return -1;
    Win *w=open_win(id,t,a,b); free(t);
    return w ? 0 : -1; }
  case 8: { /* close-window */
    if(id<=0) return -1;
    Win **pp=&wins;
    while(*pp && (*pp)->id!=id) pp=&(*pp)->next;
    if(!*pp) return -1;
    Win *w=*pp; *pp=w->next;
    /* Destroy the window while its nodes are still known (as luna_windows_close does): the subclassed
     * EDIT controls still see their node while they are torn down. Only then free the nodes. */
    if(w->window) DestroyWindow(w->window);
    remove_nodes_for_window(id);
    if(w->icon) DestroyIcon(w->icon);
    if(w->font) DeleteObject(w->font);
    free(w);
    return 0; }
  case 9: { /* set-title */
    Win *w=find_win(id); if(!w || !w->window) return -1;
    wchar_t *t=wide(text,len); if(!t) return -1;
    int ok=SetWindowTextW(w->window,t); free(t); return ok?0:-1; }
  case 17: { /* set-window-size: a=width, b=height (logical px of the client area) */
    Win *w=find_win(id); if(!w || !w->window || a<=0 || b<=0) return -1;
    RECT frame={0,0,PXS(a,w->scale),PXS(b,w->scale)};
    adjust_for_scale_menu(&frame,WS_OVERLAPPEDWINDOW,w->scale,w->menu!=NULL); /* the menu bar is non-client: the client area stays w x h */
    if(!SetWindowPos(w->window,NULL,0,0,frame.right-frame.left,frame.bottom-frame.top,SWP_NOMOVE|SWP_NOZORDER|SWP_NOACTIVATE)) return -1;
    { RECT c; GetClientRect(w->window,&c); w->width=c.right; w->height=c.bottom; }
    return 0; }
  case 10: { /* set-icon */
    Win *w=find_win(id); if(!w || !w->window) return -1;
    return apply_icon(w,a,b,text,len); }
  case 11: { /* set-menu */
    Win *w=find_win(id); if(!w || !w->window) return -1;
    return apply_menu(w,text,len); }
  case 12: { /* set-clipboard */
    wchar_t *ws=wide(text,len); if(!ws) return -1;
    size_t bytes=(wcslen(ws)+1)*sizeof(wchar_t);
    int opened=0;
    for(int i=0;i<5 && !opened;i++) { opened=OpenClipboard(owner); if(!opened) Sleep(5); }
    if(!opened) { free(ws); return 0; }
    EmptyClipboard();
    HGLOBAL h=GlobalAlloc(GMEM_MOVEABLE,bytes);
    if(h) {
      void *dst=GlobalLock(h);
      if(dst) { memcpy(dst,ws,bytes); GlobalUnlock(h); SetClipboardData(CF_UNICODETEXT,h); }
      else GlobalFree(h);
    }
    CloseClipboard(); free(ws); return 0; }
  case 13: { /* read-clipboard */
    char *out=NULL;
    int opened=0;
    for(int i=0;i<5 && !opened;i++) { opened=OpenClipboard(owner); if(!opened) Sleep(5); }
    if(opened) {
      HANDLE h=GetClipboardData(CF_UNICODETEXT);
      if(h) {
        const wchar_t *ws=(const wchar_t *)GlobalLock(h);
        if(ws) { out=dup_utf8(ws,(int)wcslen(ws),0); GlobalUnlock(h); }
      }
      CloseClipboard();
    }
    enqueue(14,id,0,0,out);
    return 0; }
  case 14: { /* open-file-dialog */
    wchar_t *t=wide(text,len); if(!t) return -1;
    wchar_t file[4096]; file[0]=0;
    OPENFILENAMEW ofn; memset(&ofn,0,sizeof ofn);
    ofn.lStructSize=sizeof ofn; ofn.hwndOwner=owner; ofn.lpstrFile=file; ofn.nMaxFile=4096;
    ofn.lpstrTitle=t; ofn.Flags=OFN_NOCHANGEDIR|OFN_PATHMUSTEXIST|OFN_FILEMUSTEXIST;
    BOOL ok=GetOpenFileNameW(&ofn); free(t);
    char *path=ok ? dup_utf8(file,(int)wcslen(file),0) : NULL;
    enqueue(15,id,ok?1:0,0,path);
    return 0; }
  case 15: { /* save-file-dialog: a=title_len */
    if(a<0 || a>len) return -1;
    wchar_t *t=wide(text,a), *nm=wide(text+a,len-a);
    if(!t || !nm) { free(t); free(nm); return -1; }
    wchar_t file[4096]; file[0]=0;
    wcsncpy(file,nm,4095); file[4095]=0; free(nm);
    OPENFILENAMEW ofn; memset(&ofn,0,sizeof ofn);
    ofn.lStructSize=sizeof ofn; ofn.hwndOwner=owner; ofn.lpstrFile=file; ofn.nMaxFile=4096;
    ofn.lpstrTitle=t; ofn.Flags=OFN_NOCHANGEDIR|OFN_PATHMUSTEXIST|OFN_OVERWRITEPROMPT;
    BOOL ok=GetSaveFileNameW(&ofn); free(t);
    char *path=ok ? dup_utf8(file,(int)wcslen(file),0) : NULL;
    enqueue(15,id,ok?1:0,0,path);
    return 0; }
  case 16: { /* message-dialog: a=confirm, b=title_len */
    if(b<0 || b>len) return -1;
    wchar_t *t=wide(text,b), *m=wide(text+b,len-b);
    if(!t || !m) { free(t); free(m); return -1; }
    int rc=MessageBoxW(owner,m,t,a?(MB_OKCANCEL|MB_ICONQUESTION):(MB_OK|MB_ICONINFORMATION));
    free(t); free(m);
    enqueue(15,id,rc==IDOK ? 1 : 0,0,NULL);
    return 0; }
  }
  return -1;
}

static int descendant(Node *n,int id) { while(n) { if(n->id==id) return 1; n=find(n->parent); } return 0; }
static int has_removed_ancestor(Node *n) {
  for(Node *a=find_raw(n->parent);a;a=find_raw(a->parent)) if(a->dead && a->widget) return 1; /* raw: `find` skips dead nodes */
  return 0;
}
int luna_windows_remove(int id) {
  Node *top=find(id); if(!top) return -1;
  if(top->parent>0) for(Node *x=nodes;x;x=x->next) if(!x->dead && x!=top && x->parent==top->parent && x->index>top->index) x->index--;
  HWND host=any_deco ? host_window(find(top->parent),top->win_id) : NULL; /* decorations painted under it must go too */
  for(Node *n=nodes;n;n=n->next) if(!n->dead && descendant(n,id)) n->dead=1;
  Event **e=&head; tail=NULL;
  while(*e) {
    Event *v=*e; Node *n=NULL;
    if(is_node_event(v->kind) && v->id) for(Node *x=nodes;x;x=x->next) if(x->id==v->id && x->dead) { n=x; break; }
    if(n) { *e=v->next; free(v->text); free(v); } else { tail=v; e=&v->next; }
  }
  for(Node *n=nodes;n;n=n->next) if(n->dead && n->id==focused_id) focused_id=0;
  for(Node *n=nodes;n;n=n->next) if(n->dead && n->widget && !has_removed_ancestor(n)) DestroyWindow(n->widget);
  Node **p=&nodes; while(*p) { Node *n=*p; if(n->dead) { *p=n->next; free_node(n); } else p=&n->next; }
  if(host) RedrawWindow(host,NULL,NULL,RDW_INVALIDATE|RDW_ERASE|RDW_ALLCHILDREN);
  return 0;
}
static Win *next_resized_win(void) {
  for(Win *w=wins;w;w=w->next) if(w->resized) return w;
  return NULL;
}
/* ---- Event loop integration (moonbitlang/core/async ExternalEventLoop) ----
 *
 * The UI stays on the thread that created the windows: `luna_windows_poll` is
 * a single step of the Win32 message loop (PeekMessageW / MsgWaitForMultiple-
 * ObjectsEx), so the async scheduler, which runs on the same thread, can
 * interleave window messages with its own work. Any other thread may call
 * `luna_windows_wakeup`: it sets an interlocked flag and posts a message to a
 * hidden message-only window (HWND_MESSAGE) owned by the loop, which exists
 * before the first application window and after the last one closed. A
 * message posted while poll is not waiting stays in the queue and
 * MWMO_INPUTAVAILABLE makes the next wait return at once. It touches no
 * MoonBit state. */
#define WM_LUNA_WAKE (WM_APP+1)
static HWND wake_hwnd;
static volatile LONG wake_pending;
/* Protocol v10 timers: one WM_TIMER per SetTimer tag on the loop's hidden window, one-shot. */
#define LIVE_TIMERS 256
static int live_timer[LIVE_TIMERS];
static void drop_timer(int tag) { for(int i=0;i<LIVE_TIMERS;i++) if(live_timer[i]==tag) live_timer[i]=0; }
static LRESULT CALLBACK wake_proc(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
  if(msg==WM_TIMER) {
    int tag=(int)wp;
    KillTimer(w,wp); drop_timer(tag);
    enqueue(30,tag,0,0,NULL);
    return 0;
  }
  return DefWindowProcW(w,msg,wp,lp);
}
static int ensure_wake_window(void) {
  if(wake_hwnd) return 0;
  HINSTANCE instance=GetModuleHandleW(NULL);
  WNDCLASSW wc={0}; wc.lpfnWndProc=wake_proc; wc.hInstance=instance; wc.lpszClassName=L"LunaNativeWake";
  if(!RegisterClassW(&wc) && GetLastError()!=ERROR_CLASS_ALREADY_EXISTS) return -1;
  HWND h=CreateWindowExW(0,L"LunaNativeWake",L"",0,0,0,0,0,HWND_MESSAGE,NULL,instance,NULL);
  if(!h) return -1;
  wake_hwnd=h;
  return 0;
}
static int set_tag_timer(int tag,int delay) {
  if(tag<=0 || delay<0 || ensure_wake_window()!=0) return -1;
  int slot=-1;
  for(int i=0;i<LIVE_TIMERS;i++) { if(live_timer[i]==tag) { slot=i; break; } if(slot<0 && !live_timer[i]) slot=i; }
  if(slot<0) return -1;
  if(!SetTimer(wake_hwnd,(UINT_PTR)tag,(UINT)(delay>0 ? delay : 1),NULL)) return -1;
  live_timer[slot]=tag;
  return 0;
}
static void kill_timers(void) {
  for(int i=0;i<LIVE_TIMERS;i++) if(live_timer[i]) { if(wake_hwnd) KillTimer(wake_hwnd,(UINT_PTR)live_timer[i]); live_timer[i]=0; }
}
int luna_windows_loop_init(void) { return ensure_wake_window(); }
void luna_windows_loop_terminate(void) {
  HWND h=wake_hwnd; wake_hwnd=NULL;
  InterlockedExchange(&wake_pending,0);
  if(h) DestroyWindow(h);
}
/* Callable from any thread. Must not touch MoonBit memory. */
void luna_windows_wakeup(void) {
  InterlockedExchange(&wake_pending,1);
  HWND h=wake_hwnd;
  if(h) PostMessageW(h,WM_LUNA_WAKE,0,0);
}
/* ---- Pointer interaction, input extras, file drops, OpenExternal (protocol v8, set ops 29..32) ----
 *
 * A column or row has no window of its own, and a label is a STATIC whose clicks arrive at the label, not at the card
 * behind it. Every pointer message of the thread's message loop (pump_message) is therefore routed by geometry: the
 * innermost (deepest, then topmost) interactive node whose rectangle holds the pointer receives the click, and there is
 * no bubbling to interactive ancestors. A control that handles the mouse itself (button, input, slider ...) is not a
 * "surface": its clicks are left alone, so a button inside a card does not click the card. Hover is geometry too:
 * every hover-tracking node whose rectangle holds the pointer is hovered, which keeps a card hovered while the pointer
 * is over a button inside it. */
#define IA_CLICK 1
#define IA_DOUBLE 2
#define IA_HOVER 4
#define IA_PRESS 8
#define IA_DRAG 16
static int test_inject;   /* tests inject the messages: no real TrackMouseEvent / cursor look-ups, real pointer messages ignored */
static int injecting;     /* set while a test's own message is being handled */
static HWND our_capture;  /* the window this backend captured the mouse on while a press is held */
/* The node's rectangle in screen coordinates, clipped by its host and the scroll panels around it; 0 when empty. */
static int node_screen_rect(Node *n,RECT *out) {
  HWND host=host_window(find(n->parent),n->win_id);
  if(!host || !IsWindowVisible(host)) return 0;
  RECT r; frame_rect(n,&r);
  MapWindowPoints(host,NULL,(POINT *)&r,2);
  RECT c; GetClientRect(host,&c); MapWindowPoints(host,NULL,(POINT *)&c,2);
  if(!IntersectRect(&r,&r,&c)) return 0;
  for(Node *sc=scroll_of(n);sc;sc=scroll_of(sc)) {
    if(!sc->widget) continue;
    GetClientRect(sc->widget,&c); MapWindowPoints(sc->widget,NULL,(POINT *)&c,2);
    if(!IntersectRect(&r,&r,&c)) return 0;
  }
  *out=r;
  return 1;
}
static int rect_has(const RECT *r,POINT p) { return p.x>=r->left && p.x<r->right && p.y>=r->top && p.y<r->bottom; }
/* The topmost interactive node of window `win_id` (with one of `mask`'s bits) under the screen point: the last in
 * paint order (tree pre-order), so a node inside another wins over it, and an overlay that comes after the page (a
 * modal's backdrop) wins over whatever lies below it, however deep that is. */
static Node *pick_target(int win_id,POINT p,int mask) {
  Node *best=NULL;
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || n->win_id!=win_id || !(n->interact&mask)) continue;
    RECT r; if(!node_screen_rect(n,&r) || !rect_has(&r,p)) continue;
    if(!best || z_cmp_nodes(n,best)>0) best=n;
  }
  return best;
}
#define IA_TAKES (IA_CLICK|IA_DOUBLE|IA_PRESS|IA_DRAG)
/* Is `n` hidden from the pointer by `top`, a pointer-taking node painted after it that is not inside it? */
static int covered_by(Node *n,Node *top) { return top && top!=n && z_cmp_nodes(top,n)>0 && !descendant(top,n->id); }
/* Hover is whatever the geometry says; `outside` means the pointer left the window. */
static void hover_update(int win_id,POINT p,int outside) {
  Node *top=outside ? NULL : pick_target(win_id,p,IA_TAKES);
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || n->win_id!=win_id || !(n->interact&IA_HOVER)) continue;
    RECT r; int inside=!outside && node_screen_rect(n,&r) && rect_has(&r,p) && !covered_by(n,top);
    if(inside && !n->hover) { n->hover=1; enqueue(21,n->id,0,0,NULL); }
    else if(!inside && n->hover) { n->hover=0; enqueue(22,n->id,0,0,NULL); }
  }
}
/* Protocol v10: give a node virtual keyboard focus (see vfocus). The top-level window takes the real focus, so a native
 * control that had it reports losing it. */
static void set_vfocus(Node *n) {
  Win *w=find_win(n->win_id); if(!w || !w->window) return;
  vfocus=n->id;
  if(GetFocus()!=w->window) SetFocus(w->window);
  poll_state();
}
/* A press on a focusable container, label or image (the innermost one under the pointer, unless an overlay painted
 * after it takes the pointer) gives it keyboard focus. */
static void focus_click(Win *w,POINT pt) {
  Node *best=NULL;
  for(Node *n=nodes;n;n=n->next) {
    if(n->dead || n->win_id!=w->id || !n->focusable) continue;
    RECT r; if(!node_screen_rect(n,&r) || !rect_has(&r,pt)) continue;
    if(!best || z_cmp_nodes(n,best)>0) best=n;
  }
  if(!best || covered_by(best,pick_target(w->id,pt,IA_TAKES))) return;
  set_vfocus(best);
}
static int consume_release; /* the press was taken from a native control under an overlay: its release is too */
/* A window that is a plain surface for clicks: a window, a scroll panel, a label or an image. */
static int is_surface(HWND h) {
  if(win_for_hwnd(h) || by_panel(h)) return 1;
  Node *n=by_widget(h);
  return n && (n->kind==2 || n->kind==10);
}
/* Called by the message loop for every message before it is dispatched. Returns 1 when a node took a press (the loop
 * then captures the mouse on the window so the release is seen wherever it happens). */
static int mouse_msg(const MSG *m) {
  UINT t=m->message;
  if(t!=WM_MOUSEMOVE && t!=WM_LBUTTONDOWN && t!=WM_LBUTTONDBLCLK && t!=WM_LBUTTONUP && t!=WM_MOUSELEAVE) return 0;
  if(test_inject && !injecting) return 0; /* a test runs with the real pointer somewhere else: the system's own moves (after a capture change, say) are noise */
  HWND root=m->hwnd ? GetAncestor(m->hwnd,GA_ROOT) : NULL;
  Win *w=root ? win_for_hwnd(root) : NULL;
  if(!w) return 0;
  POINT pt={0,0};
  if(t!=WM_MOUSELEAVE) { pt.x=(short)LOWORD(m->lParam); pt.y=(short)HIWORD(m->lParam); ClientToScreen(m->hwnd,&pt); }
  switch(t) {
  case WM_MOUSEMOVE: {
    hover_update(w->id,pt,0);
    /* the primary button is held on a node that wants drags: report the offset from the press, in logical pixels */
    Node *dn=NULL; for(Node *x=nodes;x;x=x->next) if(!x->dead && x->pressed && x->win_id==w->id && (x->interact&IA_DRAG)) { dn=x; break; }
    if(dn) {
      int s=w->scale>0 ? w->scale : 100;
      int dx=MulDiv(pt.x-dn->press_pt.x,100,s), dy=MulDiv(pt.y-dn->press_pt.y,100,s);
      if(dx!=dn->ldx || dy!=dn->ldy) { dn->ldx=dx; dn->ldy=dy; enqueue(27,dn->id,dx,dy,NULL); }
    }
    if(!test_inject) { TRACKMOUSEEVENT te; memset(&te,0,sizeof te); te.cbSize=sizeof te; te.dwFlags=TME_LEAVE; te.hwndTrack=m->hwnd; TrackMouseEvent(&te); }
    return 0; }
  case WM_MOUSELEAVE: {
    /* the pointer may only have moved onto a child window of the same top-level window */
    int outside=1;
    if(!test_inject) {
      POINT cp;
      if(GetCursorPos(&cp)) { HWND h=WindowFromPoint(cp); if(h && GetAncestor(h,GA_ROOT)==w->window) { outside=0; pt=cp; } }
    }
    hover_update(w->id,pt,outside);
    return 0; }
  case WM_LBUTTONDOWN: case WM_LBUTTONDBLCLK: {
    int surface=is_surface(m->hwnd);
    Node *n=NULL; int taken=0;
    if(surface) {
      focus_click(w,pt);
      n=pick_target(w->id,pt,IA_TAKES);
    } else {
      /* a native control: it keeps its click, unless an overlay painted after it (a modal's backdrop) covers the point */
      Node *own=NULL;
      for(HWND h=m->hwnd;h && h!=w->window && !own;h=GetParent(h)) own=by_widget(h);
      Node *top=pick_target(w->id,pt,IA_TAKES);
      if(own && covered_by(own,top)) { n=top; taken=1; }
    }
    if(!n) return 0;
    for(Node *x=nodes;x;x=x->next) x->pressed=0; /* a lost release must not leave a stale press behind */
    n->pressed=1;
    n->press_pt=pt; n->ldx=0; n->ldy=0;
    n->dbl=t==WM_LBUTTONDBLCLK;
    if(n->interact&IA_PRESS) enqueue(23,n->id,0,0,NULL);
    if(taken) consume_release=1;
    return taken ? 2 : 1; }
  case WM_LBUTTONUP: {
    int eat=consume_release; consume_release=0; /* 2: not for the control the press was taken from */
    if(our_capture) { if(GetCapture()==our_capture) ReleaseCapture(); our_capture=NULL; }
    Node *n=NULL; for(Node *x=nodes;x;x=x->next) if(!x->dead && x->pressed && x->win_id==w->id) { n=x; break; }
    if(!n) return eat ? 2 : 0;
    n->pressed=0;
    RECT r; int inside=node_screen_rect(n,&r) && rect_has(&r,pt);
    if(n->interact&IA_PRESS) enqueue(24,n->id,0,0,NULL);
    if(inside) {
      if(n->dbl && (n->interact&IA_DOUBLE)) enqueue(20,n->id,0,0,NULL);
      else if(n->interact&IA_CLICK) enqueue(19,n->id,0,0,NULL);
    }
    n->dbl=0;
    hover_update(w->id,pt,0); /* the pointer may have been dragged off the node while the button was down */
    return eat ? 2 : 0; }
  }
  return 0;
}
static int set_interactive(Node *n,int mask) {
  if(mask<0 || mask>31 || !(n->kind==1 || n->kind==4 || n->kind==6 || n->kind==2 || n->kind==10)) return -1;
  if(mask==n->interact) return 0;
  if(n->hover && !(mask&IA_HOVER)) { n->hover=0; enqueue(22,n->id,0,0,NULL); }
  if(n->pressed && !(mask&(IA_CLICK|IA_DOUBLE|IA_PRESS|IA_DRAG))) n->pressed=0;
  n->interact=mask;
  return 0;
}

/* ---- <Input>: placeholder, password, Enter ---- */
/* The placeholder is painted over the empty field by the EDIT subclass (edit_menu_proc), in the system's grey text
 * colour, so it does not depend on the visual-styles manifest EM_SETCUEBANNER needs. */
static void paint_placeholder(Node *n,HWND w,HDC given) {
  HDC dc=given ? given : GetDC(w); if(!dc) return;
  RECT r; SendMessageW(w,EM_GETRECT,0,(LPARAM)&r);
  HFONT f=(HFONT)SendMessageW(w,WM_GETFONT,0,0);
  HGDIOBJ old=f ? SelectObject(dc,f) : NULL;
  int mode=SetBkMode(dc,TRANSPARENT);
  COLORREF col=SetTextColor(dc,GetSysColor(COLOR_GRAYTEXT));
  DrawTextW(dc,n->placeholder,-1,&r,DT_LEFT|DT_TOP|DT_NOPREFIX|DT_SINGLELINE);
  SetTextColor(dc,col); SetBkMode(dc,mode);
  if(old) SelectObject(dc,old);
  if(!given) ReleaseDC(w,dc);
}
static int ensure_edit_subclass(Node *n) {
  if(!n->widget || (n->kind!=5 && n->kind!=9)) return -1;
  if(n->oldproc) return 0;
  WNDPROC old=(WNDPROC)SetWindowLongPtrW(n->widget,GWLP_WNDPROC,(LONG_PTR)edit_menu_proc);
  if(old && SetPropW(n->widget,EDIT_OLDPROC_PROP,(HANDLE)old)) { n->oldproc=old; return 0; }
  if(old) SetWindowLongPtrW(n->widget,GWLP_WNDPROC,(LONG_PTR)old);
  return -1;
}
static int set_placeholder(Node *n,const unsigned char *text,int len) {
  if(n->kind!=5 || !n->widget) return -1;
  wchar_t *w=wide(text,len); if(!w) return -1;
  if(ensure_edit_subclass(n)!=0) { free(w); return -1; }
  free(n->placeholder); n->placeholder=w;
  InvalidateRect(n->widget,NULL,TRUE);
  return 0;
}
#define LUNA_EM_SETPASSWORDCHAR 0x00CC
#define LUNA_EM_GETPASSWORDCHAR 0x00D2
static int set_password(Node *n,int on) {
  if(n->kind!=5 || !n->widget) return -1;
  n->password=on?1:0;
  SendMessageW(n->widget,LUNA_EM_SETPASSWORDCHAR,(WPARAM)(on ? 0x25CF /* black circle */ : 0),0);
  InvalidateRect(n->widget,NULL,TRUE);
  return 0;
}

/* ---- Files dropped on a window (WM_DROPFILES) ---- */
static void drop_files(Win *w,HDROP drop) {
  UINT count=DragQueryFileW(drop,0xFFFFFFFFu,NULL,0);
  size_t cap=1,used=0; char *joined=calloc(1,1); int found=0;
  for(UINT i=0;i<count && joined;i++) {
    UINT wl=DragQueryFileW(drop,i,NULL,0); if(!wl) continue;
    wchar_t *ws=calloc((size_t)wl+1,sizeof(*ws)); if(!ws) break;
    DragQueryFileW(drop,i,ws,wl+1);
    char *u=dup_utf8(ws,(int)wl,0); free(ws);
    if(!u) continue;
    size_t ul=strlen(u);
    if(ul==0 || strpbrk(u,"\r\n")) { free(u); continue; }
    char *nb=realloc(joined,cap+ul+1);
    if(!nb) { free(u); break; }
    joined=nb; cap+=ul+1;
    if(found) joined[used++]='\n';
    memcpy(joined+used,u,ul); used+=ul; joined[used]=0;
    free(u); found++;
  }
  DragFinish(drop);
  if(found && joined) enqueue(26,w->id,0,0,joined); /* the queue owns the text now */
  else free(joined);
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
static int ext_scheme_is(const char *t,size_t n,const char *name) {
  size_t l=strlen(name);
  if(n!=l) return 0;
  for(size_t i=0;i<l;i++) if(tolower((unsigned char)t[i])!=name[i]) return 0;
  return 1;
}
static int ext_prefix_is(const char *t,const char *prefix) {
  for(;*prefix;t++,prefix++) if(tolower((unsigned char)*t)!=*prefix) return 0;
  return 1;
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
  if(ext_scheme_is(t,i,"http")) return strncmp(t+4,"://",3)==0 && t[7] && t[7]!='/' && t[7]!='?' && t[7]!='#';
  if(ext_scheme_is(t,i,"https")) return strncmp(t+5,"://",3)==0 && t[8] && t[8]!='/' && t[8]!='?' && t[8]!='#';
  if(ext_scheme_is(t,i,"mailto")) return t[7]!=0;
  if(ext_scheme_is(t,i,"file")) return ext_prefix_is(t,"file://") && t[7] && !ext_blocked_ext(t);
  return 0;
}
static char last_external[8200];
static int open_external(const char *target) {
  if(!external_target_ok(target)) return -1;
  snprintf(last_external,sizeof last_external,"%s",target);
  const char *off=getenv("LUNA_DISABLE_EXTERNAL_OPEN");
  if(off && *off && strcmp(off,"0")!=0) return 0; /* tests: validated and recorded, never launched */
  wchar_t *w=wide((const unsigned char *)target,(int)strlen(target)); if(!w) return 0;
  Win *w0=find_win(0);
  ShellExecuteW(w0 ? w0->window : NULL,L"open",w,NULL,NULL,SW_SHOWNORMAL);
  free(w);
  return 0; /* best effort: a missing handler must not close the application */
}
static int ready_now(void) { return closed || head || next_resized_win(); }
static void pump_message(MSG *msg) {
  if(msg->hwnd && msg->hwnd==wake_hwnd) { DispatchMessageW(msg); return; }
  int swallow=0;
  if(msg->message==WM_KEYDOWN || msg->message==WM_SYSKEYDOWN) swallow=key_event(msg);
  int claimed=mouse_msg(msg); /* protocol v8: pointer interaction by geometry, before the control sees the message (2: it never does) */
  HWND dlg=msg->hwnd ? GetAncestor(msg->hwnd,GA_ROOT) : NULL;
  if(!swallow && claimed!=2 && (!dlg || !IsDialogMessageW(dlg,msg))) { TranslateMessage(msg); DispatchMessageW(msg); }
  if(claimed && IsWindow(msg->hwnd)) { SetCapture(msg->hwnd); our_capture=msg->hwnd; }
  poll_state();
}
/* Dispatch every queued message (bounded); returns how many were handled. */
static int drain_messages(void) {
  MSG msg; int handled=0;
  while(!closed && handled<512 && PeekMessageW(&msg,NULL,0,0,PM_REMOVE)) {
    if(msg.message==WM_QUIT) { closed=1; break; }
    handled++; pump_message(&msg);
  }
  return handled;
}
int luna_windows_poll(int timeout_ms) {
  if(ensure_wake_window()!=0) return -1;
  int woken=(int)InterlockedExchange(&wake_pending,0);
  if(ready_now()) return 1;
  int handled=drain_messages();
  if(!handled && !woken && timeout_ms!=0 && !ready_now()) {
    DWORD t=timeout_ms<0 ? INFINITE : (DWORD)timeout_ms;
    DWORD rc=MsgWaitForMultipleObjectsEx(0,NULL,t,QS_ALLINPUT,MWMO_INPUTAVAILABLE);
    if(rc==WAIT_FAILED) return -1;
    drain_messages();
  }
  /* The flag of the wakeup that just woke us. One that races with this line
   * is not lost: its message is still queued and MWMO_INPUTAVAILABLE returns
   * for it on the next wait. */
  InterlockedExchange(&wake_pending,0);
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
int luna_windows_try_next(void) { return ready_now() ? pop_event() : -1; }
int luna_windows_next(void) {
  while(!ready_now()) { if(luna_windows_poll(-1)<0) closed=1; }
  return pop_event();
}
int luna_windows_event_id(void) { return cur.id; }
int luna_windows_event_a(void) { return cur.a; }
int luna_windows_event_b(void) { return cur.b; }
int luna_windows_event_text_len(void) { return cur.text ? (int)strlen(cur.text) : 0; }
int luna_windows_event_text_byte(int index) { return (unsigned char)cur.text[index]; }
int luna_windows_metric(int win_id,int kind) {
  if(kind==3) return detect_dark_theme();
  if(kind==6 || kind==7) { RECT wa; if(!work_area(&wa)) return 0; return MulDiv(kind==6 ? wa.right-wa.left : wa.bottom-wa.top,100,base_scale>0 ? base_scale : 100); }
  Win *w=find_win(win_id);
  if(!w) return kind==2 ? 100 : 0;
  if(kind==0) return MulDiv(w->width,100,w->scale);
  if(kind==1) return MulDiv(w->height,100,w->scale);
  if(kind==2) return w->scale;
  if(kind==4 || kind==5) { int x,y; win_pos(w,&x,&y); return kind==4 ? x : y; }
  return 0;
}
int luna_windows_width(void) { return luna_windows_metric(0,0); }
int luna_windows_height(void) { return luna_windows_metric(0,1); }
int luna_windows_scale(void) { return luna_windows_metric(0,2); }
int luna_windows_frame(int id,int x,int y,int w,int h,int cw,int ch) {
  Node *n=find(id); if(!n || w<0 || h<0) return -1;
  int moved=n->x!=x || n->y!=y || n->w!=w || n->h!=h;
  n->x=x; n->y=y; n->w=w; n->h=h;
  if(n->kind==6) {
    n->content_w=cw; n->content_h=ch;
    place(n);
    int mx,my; scroll_limits(n,&mx,&my);
    if(n->scroll_y>my || n->scroll_x>mx) { n->scroll_x=n->scroll_x>mx?mx:n->scroll_x; n->scroll_y=n->scroll_y>my?my:n->scroll_y; place_children(n); }
    update_scrollbar(n);
  } else place(n);
  if(moved && n->vis && any_deco) invalidate_host(n); /* its painted decoration moved */
  return 0;
}
/* The thumb height of a trackbar as this system draws it (physical px, 0 when it cannot be probed): the control
 * needs at least that much height, or the thumb is clipped. Probed with a hidden trackbar, once per scale. */
static int trackbar_thumb_height(HWND parent,int scale) {
  static int cached_scale, cached_h;
  if(cached_h>0 && cached_scale==scale) return cached_h;
  init_common_controls();
  HWND tb=CreateWindowExW(0,L"msctls_trackbar32",L"",WS_CHILD|0x10/*TBS_NOTICKS*/,0,0,200,100,parent,NULL,GetModuleHandleW(NULL),NULL);
  if(!tb) return 0;
  RECT th; memset(&th,0,sizeof th);
  SendMessageW(tb,WM_USER+25/*TBM_GETTHUMBRECT*/,0,(LPARAM)&th);
  DestroyWindow(tb);
  int h=th.bottom-th.top;
  if(h>0) { cached_scale=scale; cached_h=h; }
  return h>0 ? h : 0;
}
int luna_windows_measure(int kind,const unsigned char *text,int len,int max_width) {
  Win *w0=find_win(0);
  if(!w0 || !w0->window || (kind!=2 && kind!=3 && kind!=5 && kind!=7 && kind!=8 && kind!=11 && kind!=12 && kind!=13)) return -1;
  if(kind==12) { measured_height=16; return 160; } /* a progress bar has no intrinsic size: the system's bar height, default width */
  if(kind==13) {
    int th=trackbar_thumb_height(w0->window,base_scale);
    int hl=th>0 ? logical_ceil(th+PXS(4,base_scale),base_scale) : 32; /* thumb plus a margin so it is never clipped */
    measured_height=hl>24 ? hl : 24; return 160;
  }
  wchar_t *s=wide(text,len); if(!s) return -1;
  HDC dc=GetDC(w0->window); if(!dc) { free(s); return -1; }
  if(!mfont_h) mfont_h=build_font(base_scale,mfont_size,mfont_weight,mfont_family); /* NULL = the default font */
  HFONT use=mfont_h ? mfont_h : font;
  HGDIOBJ old=use ? SelectObject(dc,use) : NULL;
  TEXTMETRICW tm; GetTextMetricsW(dc,&tm);
  RECT r={0,0,0,0}; UINT flags=DT_CALCRECT|DT_NOPREFIX|DT_EXPANDTABS;
  if(kind==2 && max_width>0) { r.right=PX(max_width); flags|=DT_WORDBREAK; }
  if(len>0) DrawTextW(dc,s,-1,&r,flags);
  if(old) SelectObject(dc,old);
  ReleaseDC(w0->window,dc); free(s);
  int text_w=logical_ceil(r.right-r.left,base_scale);
  int text_h=logical_ceil(r.bottom-r.top > tm.tmHeight ? r.bottom-r.top : tm.tmHeight,base_scale);
  if(kind==2) { measured_height=text_h; return text_w; }
  if(kind==3) { measured_height=text_h+8 > 23 ? text_h+8 : 23; return text_w+24; }
  if(kind==7) { measured_height=text_h+4 > 20 ? text_h+4 : 20; return text_w+22; }
  if(kind==8) { measured_height=text_h+8 > 23 ? text_h+8 : 23; return text_w+24; }
  if(kind==11) { /* the closed field: the text (the longest option), its padding, the drop-down button and the edge */
    int chrome=GetSystemMetrics(SM_CXVSCROLL)+4*GetSystemMetrics(SM_CXEDGE)+PXS(8,base_scale);
    measured_height=text_h+8 > 23 ? text_h+8 : 23;
    return text_w+logical_ceil(chrome,base_scale);
  }
  measured_height=text_h+8; return 160;
}
int luna_windows_measure_height(void) { return measured_height; }
/* ---- Test hooks (tests/windows_hardening; not part of the shim ABI) ----
 * luna_windows_debug(id, what): 0 interactive bits, 1 hovered, 2 pressed, 3 the password character (0 = none),
 * 4 placeholder length in bytes (-1 none), 5 the input's window class is an EDIT with a placeholder subclass (1/0).
 * luna_windows_debug_mouse(win, kind, x, y): a pointer message at the logical point (x, y) of the window's client area,
 * delivered to the child window under it through the loop's pump_message, as the system would (kind 1 left press, 2 left release, 4 left double-click
 * press) or fed to the hover tracking directly (0 the pointer moves there, 3 it leaves the window). The first call
 * switches off the real TrackMouseEvent / cursor look-ups: a test runs with the real pointer somewhere else. */
static HWND child_at(HWND top,POINT client,POINT *local) {
  HWND cur=top; POINT p=client;
  for(int depth=0;depth<64;depth++) {
    HWND c=ChildWindowFromPointEx(cur,p,CWP_SKIPINVISIBLE);
    if(!c || c==cur) break;
    POINT o={0,0}; MapWindowPoints(c,cur,&o,1);
    p.x-=o.x; p.y-=o.y; cur=c;
  }
  *local=p; return cur;
}
int luna_windows_debug(int id,int what) {
  Node *n=find(id); if(!n) return -999999;
  switch(what) {
  case 0: return n->interact;
  case 1: return n->hover;
  case 2: return n->pressed;
  case 3: return n->kind==5 && n->widget ? (int)SendMessageW(n->widget,LUNA_EM_GETPASSWORDCHAR,0,0) : -999999;
  case 4: { if(n->kind!=5) return -999999;
    if(!n->placeholder) return -1;
    return WideCharToMultiByte(CP_UTF8,0,n->placeholder,-1,NULL,0,NULL,NULL)-1; }
  case 5: return n->kind==5 && n->oldproc ? 1 : 0;
  }
  return -999999;
}
/* Protocol v10 probes. what: 0 the node is focusable, 1 it holds the virtual focus, 2 it is the node the core is told
 * has focus. */
int luna_windows_debug_focus(int id,int what) {
  Node *n=find(id); if(!n) return -999999;
  switch(what) {
  case 0: return n->focusable;
  case 1: return vfocus==id;
  case 2: return focused_id==id;
  }
  return -999999;
}
/* Window probes. what: 0..3 min width / min height / max width / max height, 4 topmost, 5 visible. */
int luna_windows_debug_window(int win_id,int what) {
  Win *w=find_win(win_id); if(!w || !w->window) return -1;
  switch(what) {
  case 0: return w->minw;
  case 1: return w->minh;
  case 2: return w->maxw;
  case 3: return w->maxh;
  case 4: return (GetWindowLongPtrW(w->window,GWL_EXSTYLE)&WS_EX_TOPMOST) ? 1 : 0;
  case 5: return IsWindowVisible(w->window) ? 1 : 0;
  }
  return -1;
}
/* Run key_event with a synthetic key-down of virtual key `vk` as if node `focused` had keyboard focus: 1 when the key
 * was swallowed, 0 when it is left to the controls. */
int luna_windows_debug_key(int vk,int focused) {
  MSG m; memset(&m,0,sizeof m);
  m.message=WM_KEYDOWN; m.wParam=(WPARAM)vk; m.lParam=1;
  int saved=focused_id; focused_id=focused;
  int r=key_event(&m);
  focused_id=saved;
  return r;
}
int luna_windows_debug_mouse(int win_id,int kind,int x,int y) {
  Win *w=find_win(win_id); if(!w || !w->window) return -1;
  test_inject=1;
  int s=w->scale>0 ? w->scale : 100;
  POINT client={PXS(x,s),PXS(y,s)};
  if(kind==0 || kind==3) {
    POINT screen=client; ClientToScreen(w->window,&screen);
    hover_update(win_id,screen,kind==3);
    return 0;
  }
  UINT msg= kind==1 ? WM_LBUTTONDOWN : kind==2 ? WM_LBUTTONUP : kind==4 ? WM_LBUTTONDBLCLK : kind==5 ? WM_MOUSEMOVE : 0;
  if(!msg) return -1;
  POINT local; HWND target=child_at(w->window,client,&local);
  /* handled at once by the message loop's own routine (a poll returns early while events are queued, so a posted
   * message could sit unhandled): the mouse hook, the control's window procedure and the capture all run */
  MSG m; memset(&m,0,sizeof m);
  m.hwnd=target; m.message=msg; m.wParam=(WPARAM)(kind==2 ? 0 : MK_LBUTTON); m.lParam=MAKELPARAM(local.x,local.y);
  injecting=1; pump_message(&m); injecting=0;
  return 0;
}
/* The node whose own window is at the logical point (a control or a scroll panel), 0 for a plain surface. */
int luna_windows_debug_hit(int win_id,int x,int y) {
  Win *w=find_win(win_id); if(!w || !w->window) return -1;
  int s=w->scale>0 ? w->scale : 100;
  POINT client={PXS(x,s),PXS(y,s)}, local;
  HWND h=child_at(w->window,client,&local);
  Node *n=by_widget(h); if(!n) n=by_panel(h);
  return n ? n->id : 0;
}
/* Enter in an input, through the same key handling the message loop uses. */
int luna_windows_debug_return(int id) {
  Node *n=find(id); if(!n || n->kind!=5 || !n->widget) return -1;
  SetFocus(n->widget);
  MSG m; memset(&m,0,sizeof m);
  m.hwnd=n->widget; m.message=WM_KEYDOWN; m.wParam=VK_RETURN; m.lParam=1;
  key_event(&m);
  return 0;
}
/* DROPFILES is declared in <shlobj.h>, which this file does not include. */
typedef struct { DWORD pFiles; POINT pt; BOOL fNC; BOOL fWide; } LunaDropFiles;
/* Drops the newline separated local paths on a window as a real WM_DROPFILES; how many files it carried, -1 on failure. */
int luna_windows_debug_drop(int win_id,const unsigned char *text,int len) {
  Win *w=find_win(win_id); if(!w || !w->window) return -1;
  wchar_t *ws=wide(text,len); if(!ws) return -1;
  size_t chars=wcslen(ws), files=0;
  for(size_t i=0;i<chars;i++) { if(ws[i]==L'\n') ws[i]=0; }
  size_t bytes=sizeof(LunaDropFiles)+(chars+2)*sizeof(wchar_t);
  HGLOBAL h=GlobalAlloc(GMEM_MOVEABLE|GMEM_ZEROINIT,bytes);
  if(!h) { free(ws); return -1; }
  LunaDropFiles *df=(LunaDropFiles *)GlobalLock(h);
  df->pFiles=sizeof(LunaDropFiles); df->fWide=TRUE;
  wchar_t *dst=(wchar_t *)((char *)df+sizeof(LunaDropFiles));
  for(size_t i=0;i<=chars;i++) dst[i]=ws[i];
  dst[chars+1]=0;
  for(size_t i=0;i<=chars;i++) if(ws[i]==0 && (i==0 || ws[i-1]!=0)) files++;
  GlobalUnlock(h); free(ws);
  SendMessageW(w->window,WM_DROPFILES,(WPARAM)h,0); /* DragFinish frees the handle */
  return (int)files;
}
int luna_windows_debug_drop_registered(int win_id) {
  Win *w=find_win(win_id); if(!w || !w->window) return -1;
  return (GetWindowLongW(w->window,GWL_EXSTYLE)&WS_EX_ACCEPTFILES) ? 1 : 0;
}
/* Sets LUNA_DISABLE_EXTERNAL_OPEN=1 in the CRT environment (a test never launches anything). */
int luna_windows_debug_disable_external_open(void) { return _putenv_s("LUNA_DISABLE_EXTERNAL_OPEN","1")==0 ? 0 : -1; }
int luna_windows_debug_external_ok(const unsigned char *text,int len) {
  char *t=copy_cstr(text,len); if(!t) return 0;
  int ok=external_target_ok(t); free(t); return ok;
}
int luna_windows_debug_last_external_is(const unsigned char *text,int len) {
  return (int)strlen(last_external)==len && memcmp(last_external,text,(size_t)len)==0;
}
int luna_windows_debug_tray(int what,int k) {
  switch(what) {
  case 0: return tray_shown ? 1 : 0;
  case 1: return tray_shown || tray_menu ? tray_menu_items : -1;
  case 2: {
    if(!tray_menu || k<0 || k>=GetMenuItemCount(tray_menu)) return -1;
    UINT mid=GetMenuItemID(tray_menu,k);
    if(mid==0 || mid==(UINT)-1) return -1;
    enqueue(13,(int)mid,0,0,NULL); return 0; }
  case 3: { /* left click, through the window procedure like the shell's message */
    Win *w0=find_win(0); if(!w0 || !w0->window) return -1;
    SendMessageW(w0->window,LUNA_WM_TRAY,LUNA_TRAY_UID,WM_LBUTTONUP); return 0; }
  case 4: return tray_has_image;
  case 5: return notify_count;
  case 6: return notify_shown;
  case 7: return tray_clicks;
  }
  return -1;
}
int luna_windows_debug_tray_title_is(const unsigned char *text,int len) {
  return (tray_shown || tray_menu) && (int)strlen(tray_text)==len && memcmp(tray_text,text,(size_t)len)==0;
}
int luna_windows_debug_last_notify_is(const unsigned char *text,int len) {
  return (int)strlen(last_notify)==len && memcmp(last_notify,text,(size_t)len)==0;
}
void luna_windows_close(void) {
  tray_destroy(); /* NIM_DELETE while window 0 still exists, or the icon would linger until the mouse passes over it */
  while(wins) {
    Win *w=wins; wins=w->next;
    if(w->window) DestroyWindow(w->window);
    if(w->icon) DestroyIcon(w->icon);
    if(w->font) DeleteObject(w->font);
    free(w);
  }
  while(nodes) { Node *n=nodes; nodes=n->next; free_node(n); }
  while(head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(cur.text); memset(&cur,0,sizeof cur);
  focused_id=0; vfocus=0; consume_release=0;
  kill_timers();
  if(font) { DeleteObject(font); font=NULL; }
  drop_measure_font(); free_brushes();
  if(sweep_timer) { KillTimer(NULL,sweep_timer); sweep_timer=0; }
  gdip_close(); /* after the nodes: every bitmap is gone */
  mfont_size=mfont_weight=0; mfont_family[0]=0; any_deco=0;
}
#else
int luna_windows_event_id(void) { return 0; }
int luna_windows_event_a(void) { return 0; }
int luna_windows_event_b(void) { return 0; }
int luna_windows_event_text_len(void) { return 0; }
int luna_windows_event_text_byte(int index) { (void)index; return 0; }
int luna_windows_open(void) { return -1; }
int luna_windows_create(int id,int parent,int index,int kind,const unsigned char *text,int len) { (void)id;(void)parent;(void)index;(void)kind;(void)text;(void)len;return -1; }
int luna_windows_text(int id,const unsigned char *text,int len) { (void)id;(void)text;(void)len;return -1; }
int luna_windows_set(int op,int id,int a,int b,const unsigned char *text,int len) { (void)op;(void)id;(void)a;(void)b;(void)text;(void)len;return -1; }
int luna_windows_remove(int id) { (void)id;return -1; }
int luna_windows_next(void) { return 0; }
int luna_windows_poll(int timeout_ms) { (void)timeout_ms; return -1; }
int luna_windows_try_next(void) { return -1; }
void luna_windows_wakeup(void) {}
int luna_windows_loop_init(void) { return -1; }
void luna_windows_loop_terminate(void) {}
void luna_windows_close(void) {}
int luna_windows_scale(void) { return 100; }
int luna_windows_metric(int win_id,int kind) { (void)win_id; return kind==2 ? 100 : 0; }
int luna_windows_measure(int kind,const unsigned char *text,int len,int max_width) { (void)kind;(void)text;(void)len;(void)max_width;return -1; }
int luna_windows_measure_height(void) { return 0; }
int luna_windows_width(void) { return 0; }
int luna_windows_height(void) { return 0; }
int luna_windows_frame(int id,int x,int y,int w,int h,int cw,int ch) { (void)id;(void)x;(void)y;(void)w;(void)h;(void)cw;(void)ch;return -1; }
int luna_windows_debug(int id,int what) { (void)id;(void)what;return -999999; }
int luna_windows_debug_mouse(int win_id,int kind,int x,int y) { (void)win_id;(void)kind;(void)x;(void)y;return -1; }
int luna_windows_debug_hit(int win_id,int x,int y) { (void)win_id;(void)x;(void)y;return -1; }
int luna_windows_debug_return(int id) { (void)id;return -1; }
int luna_windows_debug_drop(int win_id,const unsigned char *text,int len) { (void)win_id;(void)text;(void)len;return -1; }
int luna_windows_debug_drop_registered(int win_id) { (void)win_id;return -1; }
int luna_windows_debug_tray(int what,int k) { (void)what;(void)k;return -1; }
int luna_windows_debug_focus(int id,int what) { (void)id;(void)what;return -999999; }
int luna_windows_debug_window(int win_id,int what) { (void)win_id;(void)what;return -1; }
int luna_windows_debug_key(int vk,int focused) { (void)vk;(void)focused;return -1; }
int luna_windows_debug_tray_title_is(const unsigned char *text,int len) { (void)text;(void)len;return 0; }
int luna_windows_debug_last_notify_is(const unsigned char *text,int len) { (void)text;(void)len;return 0; }
int luna_windows_debug_disable_external_open(void) { return -1; }
int luna_windows_debug_external_ok(const unsigned char *text,int len) { (void)text;(void)len;return 0; }
int luna_windows_debug_last_external_is(const unsigned char *text,int len) { (void)text;(void)len;return 0; }
#endif
