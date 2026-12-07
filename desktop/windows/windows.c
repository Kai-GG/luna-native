#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#ifdef _MSC_VER
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#endif

typedef struct Node { int id, parent, index, kind; HWND widget; struct Node *next; } Node;
typedef struct Event { int id, kind; char *text; struct Event *next; } Event;
static HWND window;
static Node *nodes;
static Event *head, *tail;
static int closed, suppress_change, last_kind;
static char *last_text;
static int viewport_width=360, viewport_height=240, resized; /* viewport in physical pixels */
static int scale=100, forced_scale, measured_height;           /* display scale in percent */
static HFONT font;
#define PX(v) MulDiv((v),scale,100)
static int logical_ceil(int px) { return (int)(((long long)px*100+scale-1)/scale); }
static Node *find(int id) { for (Node *n=nodes;n;n=n->next) if(n->id==id) return n; return NULL; }
static wchar_t *wide(const unsigned char *s,int len) {
  if (len<0 || memchr(s,0,(size_t)len)) return NULL;
  int count=len ? MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,(const char *)s,len,NULL,0) : 0;
  if (len && !count) return NULL;
  wchar_t *p=calloc((size_t)count+1,sizeof(wchar_t)); if(!p) return NULL;
  if(count && !MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,(const char *)s,len,p,count)) { free(p); return NULL; }
  return p;
}
static void enqueue(int id,int kind,char *text) {
  Event *e=calloc(1,sizeof(*e));
  if(!e) { free(text); closed=1; PostThreadMessageW(GetCurrentThreadId(),WM_APP,0,0); return; }
  e->id=id; e->kind=kind; e->text=text;
  if(tail) tail->next=e; else head=e; tail=e;
  PostMessageW(window,WM_APP,0,0);
}
static char *edit_text(HWND widget) {
  int len=GetWindowTextLengthW(widget);
  wchar_t *text=calloc((size_t)len+1,sizeof(*text)); if(!text) return NULL;
  int got=GetWindowTextW(widget,text,len+1);
  if(got!=len) { free(text); return NULL; }
  int size=len ? WideCharToMultiByte(CP_UTF8,0,text,len,NULL,0,NULL,NULL) : 0;
  if(len && !size) { free(text); return NULL; }
  char *out=malloc((size_t)size+1); if(!out) { free(text); return NULL; }
  if(size && !WideCharToMultiByte(CP_UTF8,0,text,len,out,size,NULL,NULL)) { free(text); free(out); return NULL; }
  out[size]=0; free(text); return out;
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
    case WM_COMMAND:
      if(lp) {
        Node *n=nodes; while(n && n->widget!=(HWND)lp) n=n->next;
        if(n && n->kind==3 && HIWORD(wp)==BN_CLICKED) enqueue(n->id,1,NULL);
        else if(n && n->kind==5 && HIWORD(wp)==EN_CHANGE && !suppress_change) {
          char *text=edit_text(n->widget);
          if(!text) { closed=1; PostThreadMessageW(GetCurrentThreadId(),WM_APP,0,0); }
          else enqueue(n->id,2,text);
        }
      } return 0;
    case WM_DESTROY: window=NULL; closed=1; PostThreadMessageW(GetCurrentThreadId(),WM_APP,0,0); return 0;
  }
  return DefWindowProcW(w,msg,wp,lp);
}
int luna_windows_open(void) {
  if(window || nodes) return -1;
  HINSTANCE instance=GetModuleHandleW(NULL);
  WNDCLASSW wc={0}; wc.lpfnWndProc=proc; wc.hInstance=instance; wc.lpszClassName=L"LunaNativePrototype"; wc.hCursor=LoadCursor(NULL,IDC_ARROW); wc.hbrBackground=(HBRUSH)(COLOR_WINDOW+1);
  if(!RegisterClassW(&wc) && GetLastError()!=ERROR_CLASS_ALREADY_EXISTS) return -1;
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
int luna_windows_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
  if(!window || id<=0 || index<0 || find(id) || kind<1 || kind>5) return -1;
  Node *p=parent ? find(parent) : NULL;
  if((parent && (!p || (p->kind!=1 && p->kind!=4))) || (!parent && nodes)) return -1;
  int children=0; for(Node *n=nodes;n;n=n->next) if(n->parent==parent) children++;
  if(parent && index!=children) return -1;
  wchar_t *s=wide(text,len); if(!s) return -1;
  Node *n=calloc(1,sizeof(*n)); if(!n) { free(s); return -1; }
  HWND child=NULL;
  if(kind==2 || kind==3 || kind==5) {
    const wchar_t *cls=kind==2?L"STATIC":kind==3?L"BUTTON":L"EDIT";
    DWORD style=WS_CHILD|WS_VISIBLE|(kind==2?(SS_LEFT|SS_NOPREFIX):kind==3?(WS_TABSTOP|BS_PUSHBUTTON):(WS_TABSTOP|WS_BORDER|ES_AUTOHSCROLL));
    child=CreateWindowExW(0,cls,s,style,0,0,1,1,window,NULL,GetModuleHandleW(NULL),NULL);
  }
  free(s); if((kind==2 || kind==3 || kind==5) && !child) { free(n); return -1; }
  if(child && font) SendMessageW(child,WM_SETFONT,(WPARAM)font,TRUE);
  n->id=id; n->parent=parent; n->index=index; n->kind=kind; n->widget=child; n->next=nodes; nodes=n;
  return 0;
}
int luna_windows_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if(!n || !n->widget) return -1;
  wchar_t *s=wide(text,len); if(!s) return -1;
  suppress_change=1; int ok=SetWindowTextW(n->widget,s); suppress_change=0; free(s); return ok?0:-1;
}
static int descendant(Node *n,int id) { while(n) { if(n->id==id) return 1; n=find(n->parent); } return 0; }
int luna_windows_remove(int id) {
  if(!find(id)) return -1;
  for(Node *n=nodes;n;n=n->next) if(descendant(n,id)) n->kind=-n->kind;
  Event **e=&head; tail=NULL;
  while(*e) { Event *v=*e; Node *n=find(v->id); if(n && n->kind<0) { *e=v->next; free(v->text); free(v); } else { tail=v; e=&v->next; } }
  Node **p=&nodes; while(*p) { Node *n=*p; if(n->kind<0) { *p=n->next; if(n->widget) DestroyWindow(n->widget); free(n); } else p=&n->next; }
  return 0;
}
int luna_windows_next(void) {
  MSG msg;
  while(!closed && !head && !resized) { int rc=GetMessageW(&msg,NULL,0,0); if(rc<=0) { closed=1; break; } if(!window || !IsDialogMessageW(window,&msg)) { TranslateMessage(&msg); DispatchMessageW(&msg); } }
  free(last_text); last_text=NULL; last_kind=0;
  if(closed) return 0;
  if(!head) { resized=0; return -1; }
  Event *e=head; int id=e->id; head=e->next; if(!head) tail=NULL;
  last_kind=e->kind; last_text=e->text; free(e); return id;
}
int luna_windows_event_kind(void) { return last_kind; }
int luna_windows_event_text_len(void) { return last_text ? (int)strlen(last_text) : 0; }
int luna_windows_event_text_byte(int index) { return (unsigned char)last_text[index]; }
/* The core works in logical pixels; Win32 works in physical ones. */
int luna_windows_width(void) { return MulDiv(viewport_width,100,scale); }
int luna_windows_height(void) { return MulDiv(viewport_height,100,scale); }
int luna_windows_scale(void) { return scale; }
int luna_windows_frame(int id,int x,int y,int w,int h) {
  Node *n=find(id); if(!n || w<0 || h<0) return -1;
  /* Convert both edges, so neighbouring frames stay adjacent at fractional scales. */
  int x0=PX(x), y0=PX(y), x1=PX(x+w), y1=PX(y+h);
  return !n->widget || MoveWindow(n->widget,x0,y0,x1-x0,y1-y0,TRUE) ? 0 : -1;
}
/* Preferred size from GDI text metrics: label 2, button 3, input 5. Returns the
   width in logical pixels; luna_windows_measure_height() the height. */
int luna_windows_measure(int kind,const unsigned char *text,int len,int max_width) {
  if(!window || (kind!=2 && kind!=3 && kind!=5)) return -1;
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
  measured_height=text_h+8; return 160;
}
int luna_windows_measure_height(void) { return measured_height; }
void luna_windows_close(void) {
  if(window) DestroyWindow(window);
  while(nodes) { Node *n=nodes; nodes=n->next; free(n); }
  while(head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(last_text); last_text=NULL;
  if(font) { DeleteObject(font); font=NULL; }
}
#else
int luna_windows_event_kind(void) { return 0; }
int luna_windows_event_text_len(void) { return 0; }
int luna_windows_event_text_byte(int index) { (void)index; return 0; }
int luna_windows_open(void) { return -1; }
int luna_windows_create(int id,int parent,int index,int kind,const unsigned char *text,int len) { (void)id;(void)parent;(void)index;(void)kind;(void)text;(void)len;return -1; }
int luna_windows_text(int id,const unsigned char *text,int len) { (void)id;(void)text;(void)len;return -1; }
int luna_windows_remove(int id) { (void)id;return -1; }
int luna_windows_next(void) { return 0; }
void luna_windows_close(void) {}
int luna_windows_scale(void) { return 100; }
int luna_windows_measure(int kind,const unsigned char *text,int len,int max_width) { (void)kind;(void)text;(void)len;(void)max_width;return -1; }
int luna_windows_measure_height(void) { return 0; }
int luna_windows_width(void) { return 0; }
int luna_windows_height(void) { return 0; }
int luna_windows_frame(int id,int x,int y,int w,int h) { (void)id;(void)x;(void)y;(void)w;(void)h;return -1; }
#endif
