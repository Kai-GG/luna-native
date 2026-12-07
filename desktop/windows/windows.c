/* Win32 backend: exports the luna_windows_* shim ABI described in
 * docs/host-protocol.md. Element kinds: 1 column, 2 label, 3 button, 4 row,
 * 5 input, 6 scroll, 7 checkbox, 8 toggle, 9 textarea. Event kinds: 0 closed,
 * 1 resized, 2 pressed, 3 text, 4 toggled, 5 focus, 6 selection, 7 scrolled,
 * 8 key. (9, composition, is not produced on Windows: the EDIT control keeps
 * its IME composition to itself.) */
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <stdio.h>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#ifdef _MSC_VER
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#endif

typedef struct Node {
  int id, parent, index, kind, dead;
  HWND widget;         /* NULL for column and row */
  HWND panel;          /* scroll: the clipping window children live in */
  int x, y, w, h;      /* last logical frame, relative to the content origin */
  int scroll_x, scroll_y, content_w, content_h; /* scroll: physical offset, logical extent */
  int sel_start, sel_end;
  struct Node *next;
} Node;
typedef struct Event { int kind, id, a, b; char *text; struct Event *next; } Event;
static HWND window;
static Node *nodes;
static Event *head, *tail;
static Event cur;
static int closed, suppress_change, focused_id;
static int viewport_width=360, viewport_height=240, resized; /* viewport in physical pixels */
static int scale=100, forced_scale, measured_height;           /* display scale in percent */
static HFONT font;
static int class_registered;
#define PX(v) MulDiv((v),scale,100)
static int logical_ceil(int px) { return (int)(((long long)px*100+scale-1)/scale); }
static Node *find(int id) { for (Node *n=nodes;n;n=n->next) if(!n->dead && n->id==id) return n; return NULL; }
static Node *by_widget(HWND w) { for (Node *n=nodes;n;n=n->next) if(!n->dead && n->widget==w) return n; return NULL; }
static Node *by_panel(HWND w) { for (Node *n=nodes;n;n=n->next) if(!n->dead && n->panel==w) return n; return NULL; }
static wchar_t *wide(const unsigned char *s,int len) {
  if (len<0 || memchr(s,0,(size_t)len)) return NULL;
  int count=len ? MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,(const char *)s,len,NULL,0) : 0;
  if (len && !count) return NULL;
  /* Multi-line text is stored with CRLF line breaks. */
  wchar_t *p=calloc((size_t)count*2+1,sizeof(wchar_t)); if(!p) return NULL;
  if(count && !MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,(const char *)s,len,p,count)) { free(p); return NULL; }
  return p;
}
static void wake(void) { if(window) PostMessageW(window,WM_APP,0,0); else PostThreadMessageW(GetCurrentThreadId(),WM_APP,0,0); }
static void enqueue(int kind,int id,int a,int b,char *text) {
  Event *e=calloc(1,sizeof(*e));
  if(!e) { free(text); closed=1; wake(); return; }
  e->kind=kind; e->id=id; e->a=a; e->b=b; e->text=text;
  if(tail) tail->next=e; else head=e; tail=e;
  wake();
}
static char *dup_utf8(const wchar_t *text,int len,int multiline) {
  /* Drop the CR of every CRLF pair for multi-line text. */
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
/* Selection offsets in the core are UTF-16 units of the text with LF line
   breaks; a multi-line EDIT counts CRLF as two units. */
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

typedef BOOL (WINAPI *SetDpiContextFn)(HANDLE);
typedef UINT (WINAPI *GetDpiFn)(HWND);
typedef UINT (WINAPI *GetSysDpiFn)(void);
typedef BOOL (WINAPI *AdjustForDpiFn)(LPRECT,DWORD,BOOL,DWORD,UINT);
static void make_font(void) {
  NONCLIENTMETRICSW ncm; memset(&ncm,0,sizeof(ncm)); ncm.cbSize=sizeof(ncm);
  LOGFONTW lf; memset(&lf,0,sizeof(lf));
  if(SystemParametersInfoW(SPI_GETNONCLIENTMETRICS,sizeof(ncm),&ncm,0)) lf=ncm.lfMessageFont;
  else wcscpy(lf.lfFaceName,L"Segoe UI");
  lf.lfHeight=-MulDiv(12,scale,100); /* 9 pt at 96 dpi, in the current scale */
  lf.lfWidth=0;
  HFONT next=CreateFontIndirectW(&lf);
  if(!next) return;
  HFONT old=font; font=next;
  for(Node *n=nodes;n;n=n->next) if(n->widget) SendMessageW(n->widget,WM_SETFONT,(WPARAM)font,TRUE);
  if(old) DeleteObject(old);
}
static void init_scale(void) {
  const char *force=getenv("LUNA_FORCE_SCALE"); /* test hook: pretend the display has this scale */
  if(force && atoi(force)>=50 && atoi(force)<=500) { forced_scale=atoi(force); scale=forced_scale; }
  HMODULE user=GetModuleHandleW(L"user32.dll");
  SetDpiContextFn set_ctx=user ? (SetDpiContextFn)GetProcAddress(user,"SetProcessDpiAwarenessContext") : NULL;
  /* DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2 is -4; fall back to system awareness. */
  if(set_ctx) set_ctx((HANDLE)(INT_PTR)-4); else SetProcessDPIAware();
  if(!forced_scale) {
    GetSysDpiFn sys=user ? (GetSysDpiFn)GetProcAddress(user,"GetDpiForSystem") : NULL;
    UINT dpi=sys ? sys() : 96;
    scale=(int)(dpi*100/96);
  }
}
static void adjust_for_scale(RECT *r,DWORD style) {
  HMODULE user=GetModuleHandleW(L"user32.dll");
  AdjustForDpiFn adj=user ? (AdjustForDpiFn)GetProcAddress(user,"AdjustWindowRectExForDpi") : NULL;
  if(adj) adj(r,style,FALSE,0,(UINT)(scale*96/100)); else AdjustWindowRectEx(r,style,FALSE,0);
}

static int logical_from_wide_sel(Node *n,int px) {
  if(n->kind!=9) return px;
  int len=0; wchar_t *t=edit_wide(n->widget,&len); if(!t) return px;
  int l=logical_from_edit(t,len,px); free(t); return l;
}
/* Map the focus window to a node and report changes; selections of the focused
   edit are polled too, since EDIT has no selection notification. */
static void poll_state(void) {
  HWND f=GetFocus();
  Node *fn=f ? by_widget(f) : NULL;
  int id=fn ? fn->id : 0;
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
/* Position `n` in its parent window, shifted by the parent scroll offset. */
static void place(Node *n) {
  if(!n->widget) return;
  Node *p=find(n->parent); while(p && p->kind!=6) p=find(p->parent);
  int ox=p ? p->scroll_x : 0, oy=p ? p->scroll_y : 0;
  /* Convert both edges, so neighbouring frames stay adjacent at fractional scales. */
  int x0=PX(n->x)-ox, y0=PX(n->y)-oy, x1=PX(n->x+n->w)-ox, y1=PX(n->y+n->h)-oy;
  MoveWindow(n->widget,x0,y0,x1-x0,y1-y0,TRUE);
}
static void place_children(Node *scroll) {
  for(Node *c=nodes;c;c=c->next) {
    if(c->dead) continue;
    Node *p=find(c->parent); while(p && p->kind!=6) p=find(p->parent);
    if(p==scroll) place(c);
  }
}
static void scroll_limits(Node *n,int *max_x,int *max_y) {
  RECT c; GetClientRect(n->widget,&c);
  int cw=PX(n->content_w), ch=PX(n->content_h);
  *max_x=cw>c.right ? cw-c.right : 0; *max_y=ch>c.bottom ? ch-c.bottom : 0;
}
static void update_scrollbar(Node *n) {
  SCROLLINFO si; memset(&si,0,sizeof si); si.cbSize=sizeof si; si.fMask=SIF_RANGE|SIF_PAGE|SIF_POS;
  RECT c; GetClientRect(n->widget,&c);
  si.nMin=0; si.nMax=PX(n->content_h)>0 ? PX(n->content_h)-1 : 0; si.nPage=(UINT)c.bottom; si.nPos=n->scroll_y;
  SetScrollInfo(n->widget,SB_VERT,&si,TRUE);
}
static void scroll_to(Node *n,int x,int y,int report) {
  int mx,my; scroll_limits(n,&mx,&my);
  if(x<0) x=0; if(x>mx) x=mx; if(y<0) y=0; if(y>my) y=my;
  if(x==n->scroll_x && y==n->scroll_y) return;
  n->scroll_x=x; n->scroll_y=y;
  place_children(n); update_scrollbar(n);
  if(report) enqueue(7,n->id,MulDiv(x,100,scale),MulDiv(y,100,scale),NULL);
}
static int key_event(const MSG *m) {
  int swallow=0, mods=0; char name[16]={0};
  int vk=(int)m->wParam;
  if(GetKeyState(VK_SHIFT)&0x8000) mods|=1;
  if(GetKeyState(VK_CONTROL)&0x8000) mods|=2|16;
  if(GetKeyState(VK_MENU)&0x8000) mods|=4;
  if((GetKeyState(VK_LWIN)|GetKeyState(VK_RWIN))&0x8000) mods|=8;
  if(vk==VK_TAB) { strcpy(name,"Tab"); swallow=1; }
  else if(vk==VK_RETURN) strcpy(name,"Enter");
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
  if(!lp) return;
  Node *n=by_widget((HWND)lp); if(!n) return;
  WORD code=HIWORD(wp);
  if(n->kind==3 && code==BN_CLICKED) enqueue(2,n->id,0,0,NULL);
  else if((n->kind==7 || n->kind==8) && code==BN_CLICKED) {
    if(!suppress_change) enqueue(4,n->id,SendMessageW(n->widget,BM_GETCHECK,0,0)==BST_CHECKED,0,NULL);
  } else if((n->kind==5 || n->kind==9) && code==EN_CHANGE && !suppress_change) {
    char *text=edit_text(n->widget,n->kind==9);
    if(!text) { closed=1; wake(); }
    else enqueue(3,n->id,0,0,text);
  }
}
static void handle_wheel(WPARAM wp,LPARAM lp) {
  POINT pt={(short)LOWORD(lp),(short)HIWORD(lp)};
  HWND h=WindowFromPoint(pt);
  /* A multi-line EDIT scrolls itself; otherwise the nearest scroll panel under the cursor. */
  while(h && h!=window) {
    Node *n=by_panel(h);
    if(n) { scroll_to(n,n->scroll_x,n->scroll_y-MulDiv((short)HIWORD(wp),PX(48),WHEEL_DELTA),1); return; }
    h=GetParent(h);
  }
}
static LRESULT CALLBACK panel_proc(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg) {
    case WM_COMMAND: handle_command(wp,lp); return 0;
    case WM_VSCROLL: {
      Node *n=by_panel(w); if(!n) return 0;
      SCROLLINFO si; memset(&si,0,sizeof si); si.cbSize=sizeof si; si.fMask=SIF_ALL; GetScrollInfo(w,SB_VERT,&si);
      int y=n->scroll_y, line=PX(24);
      switch(LOWORD(wp)) {
        case SB_LINEUP: y-=line; break; case SB_LINEDOWN: y+=line; break;
        case SB_PAGEUP: y-=(int)si.nPage; break; case SB_PAGEDOWN: y+=(int)si.nPage; break;
        case SB_TOP: y=0; break; case SB_BOTTOM: y=si.nMax; break;
        case SB_THUMBTRACK: case SB_THUMBPOSITION: y=si.nTrackPos; break;
      }
      scroll_to(n,n->scroll_x,y,1); return 0; }
    case WM_MOUSEWHEEL: handle_wheel(wp,lp); return 0;
  }
  return DefWindowProcW(w,msg,wp,lp);
}
static LRESULT CALLBACK proc(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg) {
    case WM_SIZE:
      viewport_width=LOWORD(lp); viewport_height=HIWORD(lp); resized=1;
      /* Sent messages can run inside GetMessage without making it return. */
      PostMessageW(w,WM_APP,0,0); return 0;
    case WM_DPICHANGED:
      if(!forced_scale) {
        RECT *r=(RECT *)lp; scale=(int)(HIWORD(wp)*100/96);
        make_font();
        SetWindowPos(w,NULL,r->left,r->top,r->right-r->left,r->bottom-r->top,SWP_NOZORDER|SWP_NOACTIVATE);
        resized=1; PostMessageW(w,WM_APP,0,0);
      }
      return 0;
    case WM_COMMAND: handle_command(wp,lp); return 0;
    case WM_MOUSEWHEEL: handle_wheel(wp,lp); return 0;
    case WM_DESTROY: window=NULL; closed=1; PostThreadMessageW(GetCurrentThreadId(),WM_APP,0,0); return 0;
  }
  return DefWindowProcW(w,msg,wp,lp);
}
int luna_windows_open(void) {
  if(window || nodes) return -1;
  HINSTANCE instance=GetModuleHandleW(NULL);
  WNDCLASSW wc={0}; wc.lpfnWndProc=proc; wc.hInstance=instance; wc.lpszClassName=L"LunaNativePrototype"; wc.hCursor=LoadCursor(NULL,IDC_ARROW); wc.hbrBackground=(HBRUSH)(COLOR_WINDOW+1);
  if(!RegisterClassW(&wc) && GetLastError()!=ERROR_CLASS_ALREADY_EXISTS) return -1;
  WNDCLASSW pc={0}; pc.lpfnWndProc=panel_proc; pc.hInstance=instance; pc.lpszClassName=L"LunaNativeScroll"; pc.hCursor=LoadCursor(NULL,IDC_ARROW); pc.hbrBackground=(HBRUSH)(COLOR_WINDOW+1);
  if(!RegisterClassW(&pc) && GetLastError()!=ERROR_CLASS_ALREADY_EXISTS) return -1;
  class_registered=1;
  init_scale();
  RECT frame={0,0,PX(360),PX(240)}; adjust_for_scale(&frame,WS_OVERLAPPEDWINDOW);
  closed=0; window=CreateWindowExW(0,wc.lpszClassName,L"Luna Native",WS_OVERLAPPEDWINDOW,CW_USEDEFAULT,CW_USEDEFAULT,frame.right-frame.left,frame.bottom-frame.top,NULL,NULL,instance,NULL);
  if(!window) return -1;
  if(!forced_scale) {
    HMODULE user=GetModuleHandleW(L"user32.dll");
    GetDpiFn get=user ? (GetDpiFn)GetProcAddress(user,"GetDpiForWindow") : NULL;
    if(get) { UINT dpi=get(window); if(dpi) scale=(int)(dpi*100/96); }
  }
  make_font();
  { RECT c; GetClientRect(window,&c); viewport_width=c.right; viewport_height=c.bottom; }
  ShowWindow(window,SW_SHOW); UpdateWindow(window); return 0;
}
/* The window children of `p` are created in: the nearest scroll panel, else the main window. */
static HWND host_window(Node *p) {
  while(p) { if(p->kind==6) return p->widget; p=find(p->parent); }
  return window;
}
int luna_windows_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
  if(!window || id<=0 || index<0 || find(id) || kind<1 || kind>9) return -1;
  Node *p=parent ? find(parent) : NULL;
  if((parent && (!p || (p->kind!=1 && p->kind!=4 && p->kind!=6))) || (!parent && nodes)) return -1;
  int children=0; for(Node *n=nodes;n;n=n->next) if(!n->dead && n->parent==parent) children++;
  if(parent && index!=children) return -1;
  wchar_t *raw=wide(text,len); if(!raw) return -1;
  wchar_t *s=kind==9 ? to_crlf(raw) : raw; if(kind==9) free(raw);
  if(!s) return -1;
  Node *n=calloc(1,sizeof(*n)); if(!n) { free(s); return -1; }
  HWND child=NULL, owner=host_window(p);
  HINSTANCE inst=GetModuleHandleW(NULL);
  switch(kind) {
  case 2: child=CreateWindowExW(0,L"STATIC",s,WS_CHILD|WS_VISIBLE|SS_LEFT|SS_NOPREFIX,0,0,1,1,owner,NULL,inst,NULL); break;
  case 3: child=CreateWindowExW(0,L"BUTTON",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|BS_PUSHBUTTON,0,0,1,1,owner,NULL,inst,NULL); break;
  case 5: child=CreateWindowExW(0,L"EDIT",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|WS_BORDER|ES_AUTOHSCROLL,0,0,1,1,owner,NULL,inst,NULL); break;
  case 7: child=CreateWindowExW(0,L"BUTTON",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|BS_AUTOCHECKBOX,0,0,1,1,owner,NULL,inst,NULL); break;
  case 8: child=CreateWindowExW(0,L"BUTTON",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|BS_AUTOCHECKBOX|BS_PUSHLIKE,0,0,1,1,owner,NULL,inst,NULL); break;
  case 9: child=CreateWindowExW(0,L"EDIT",s,WS_CHILD|WS_VISIBLE|WS_TABSTOP|WS_BORDER|WS_VSCROLL|ES_MULTILINE|ES_AUTOVSCROLL|ES_WANTRETURN,0,0,1,1,owner,NULL,inst,NULL); break;
  case 6: child=CreateWindowExW(0,L"LunaNativeScroll",L"",WS_CHILD|WS_VISIBLE|WS_CLIPCHILDREN|WS_VSCROLL,0,0,1,1,owner,NULL,inst,NULL); break;
  }
  free(s);
  if((kind!=1 && kind!=4) && !child) { free(n); return -1; }
  if(child && kind!=6 && font) SendMessageW(child,WM_SETFONT,(WPARAM)font,TRUE);
  n->id=id; n->parent=parent; n->index=index; n->kind=kind; n->widget=child;
  if(kind==6) n->panel=child;
  n->next=nodes; nodes=n;
  return 0;
}
int luna_windows_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if(!n || !n->widget || n->kind==6) return -1;
  wchar_t *raw=wide(text,len); if(!raw) return -1;
  wchar_t *s=n->kind==9 ? to_crlf(raw) : raw; if(n->kind==9) free(raw);
  if(!s) return -1;
  suppress_change=1; int ok=SetWindowTextW(n->widget,s); suppress_change=0; free(s); return ok?0:-1;
}
/* op 1 checked, 2 enabled, 3 focus, 4 selection, 5 scroll-to */
int luna_windows_set(int op,int id,int a,int b,const unsigned char *text,int len) {
  (void)text;(void)len;
  Node *n=find(id); if(!n || !n->widget) return -1;
  switch(op) {
  case 1:
    if(n->kind!=7 && n->kind!=8) return -1;
    suppress_change=1; SendMessageW(n->widget,BM_SETCHECK,a?BST_CHECKED:BST_UNCHECKED,0); suppress_change=0; return 0;
  case 2:
    if(n->kind==6) return -1;
    EnableWindow(n->widget,a?TRUE:FALSE); return 0;
  case 3:
    if(n->kind==2 || n->kind==6) return -1;
    SetFocus(n->widget); poll_state(); return 0;
  case 4: {
    if(n->kind!=5 && n->kind!=9) return -1;
    int s=a<b?a:b, e=a<b?b:a;
    if(n->kind==9) {
      int tl=0; wchar_t *t=edit_wide(n->widget,&tl); if(!t) return -1;
      s=edit_from_logical(t,tl,s); e=edit_from_logical(t,tl,e); free(t);
    }
    SendMessageW(n->widget,EM_SETSEL,(WPARAM)s,(LPARAM)e); poll_state(); return 0; }
  case 5:
    if(n->kind!=6) return -1;
    scroll_to(n,PX(a),PX(b),0); return 0;
  }
  return -1;
}
static int descendant(Node *n,int id) { while(n) { if(n->id==id) return 1; n=find(n->parent); } return 0; }
static int has_removed_ancestor(Node *n) {
  for(Node *a=find(n->parent);a;a=find(a->parent)) if(a->dead && a->widget) return 1;
  return 0;
}
int luna_windows_remove(int id) {
  if(!find(id)) return -1;
  for(Node *n=nodes;n;n=n->next) if(!n->dead && descendant(n,id)) n->dead=1;
  Event **e=&head; tail=NULL;
  while(*e) {
    Event *v=*e; Node *n=NULL;
    if(v->id) for(Node *x=nodes;x;x=x->next) if(x->id==v->id && x->dead) { n=x; break; }
    if(n) { *e=v->next; free(v->text); free(v); } else { tail=v; e=&v->next; }
  }
  for(Node *n=nodes;n;n=n->next) if(n->dead && n->id==focused_id) focused_id=0;
  /* Destroying a scroll panel destroys the windows inside it. */
  for(Node *n=nodes;n;n=n->next) if(n->dead && n->widget && !has_removed_ancestor(n)) DestroyWindow(n->widget);
  Node **p=&nodes; while(*p) { Node *n=*p; if(n->dead) { *p=n->next; free(n); } else p=&n->next; }
  return 0;
}
int luna_windows_next(void) {
  MSG msg;
  while(!closed && !head && !resized) {
    int rc=GetMessageW(&msg,NULL,0,0); if(rc<=0) { closed=1; break; }
    int swallow=0;
    if(msg.message==WM_KEYDOWN || msg.message==WM_SYSKEYDOWN) swallow=key_event(&msg);
    if(!swallow && (!window || !IsDialogMessageW(window,&msg))) { TranslateMessage(&msg); DispatchMessageW(&msg); }
    poll_state();
  }
  free(cur.text); memset(&cur,0,sizeof cur);
  if(closed) return 0;
  if(!head) { resized=0; cur.kind=1; return 1; }
  Event *e=head; head=e->next; if(!head) tail=NULL;
  cur=*e; cur.next=NULL; free(e); return cur.kind;
}
int luna_windows_event_id(void) { return cur.id; }
int luna_windows_event_a(void) { return cur.a; }
int luna_windows_event_b(void) { return cur.b; }
int luna_windows_event_text_len(void) { return cur.text ? (int)strlen(cur.text) : 0; }
int luna_windows_event_text_byte(int index) { return (unsigned char)cur.text[index]; }
/* The core works in logical pixels; Win32 works in physical ones. */
int luna_windows_width(void) { return MulDiv(viewport_width,100,scale); }
int luna_windows_height(void) { return MulDiv(viewport_height,100,scale); }
int luna_windows_scale(void) { return scale; }
int luna_windows_frame(int id,int x,int y,int w,int h,int cw,int ch) {
  Node *n=find(id); if(!n || w<0 || h<0) return -1;
  n->x=x; n->y=y; n->w=w; n->h=h;
  if(n->kind==6) {
    n->content_w=cw; n->content_h=ch;
    place(n);
    int mx,my; scroll_limits(n,&mx,&my);
    if(n->scroll_y>my || n->scroll_x>mx) { n->scroll_x=n->scroll_x>mx?mx:n->scroll_x; n->scroll_y=n->scroll_y>my?my:n->scroll_y; place_children(n); }
    update_scrollbar(n);
  } else place(n);
  return 0;
}
/* Preferred size from GDI text metrics: label 2, button 3, input 5, checkbox 7,
   toggle 8. Returns the width in logical pixels; luna_windows_measure_height()
   the height. */
int luna_windows_measure(int kind,const unsigned char *text,int len,int max_width) {
  if(!window || (kind!=2 && kind!=3 && kind!=5 && kind!=7 && kind!=8)) return -1;
  wchar_t *s=wide(text,len); if(!s) return -1;
  HDC dc=GetDC(window); if(!dc) { free(s); return -1; }
  HGDIOBJ old=font ? SelectObject(dc,font) : NULL;
  TEXTMETRICW tm; GetTextMetricsW(dc,&tm);
  RECT r={0,0,0,0}; UINT flags=DT_CALCRECT|DT_NOPREFIX|DT_EXPANDTABS;
  if(kind==2 && max_width>0) { r.right=PX(max_width); flags|=DT_WORDBREAK; }
  if(len>0) DrawTextW(dc,s,-1,&r,flags);
  if(old) SelectObject(dc,old);
  ReleaseDC(window,dc); free(s);
  int text_w=logical_ceil(r.right-r.left);
  int text_h=logical_ceil(r.bottom-r.top > tm.tmHeight ? r.bottom-r.top : tm.tmHeight);
  if(kind==2) { measured_height=text_h; return text_w; }
  if(kind==3) { measured_height=text_h+8 > 23 ? text_h+8 : 23; return text_w+24; }
  if(kind==7) { measured_height=text_h+4 > 20 ? text_h+4 : 20; return text_w+22; }
  if(kind==8) { measured_height=text_h+8 > 23 ? text_h+8 : 23; return text_w+24; }
  measured_height=text_h+8; return 160;
}
int luna_windows_measure_height(void) { return measured_height; }
void luna_windows_close(void) {
  if(window) DestroyWindow(window);
  while(nodes) { Node *n=nodes; nodes=n->next; free(n); }
  while(head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(cur.text); memset(&cur,0,sizeof cur);
  focused_id=0;
  if(font) { DeleteObject(font); font=NULL; }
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
void luna_windows_close(void) {}
int luna_windows_scale(void) { return 100; }
int luna_windows_measure(int kind,const unsigned char *text,int len,int max_width) { (void)kind;(void)text;(void)len;(void)max_width;return -1; }
int luna_windows_measure_height(void) { return 0; }
int luna_windows_width(void) { return 0; }
int luna_windows_height(void) { return 0; }
int luna_windows_frame(int id,int x,int y,int w,int h,int cw,int ch) { (void)id;(void)x;(void)y;(void)w;(void)h;(void)cw;(void)ch;return -1; }
#endif
