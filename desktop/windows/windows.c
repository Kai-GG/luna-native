#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#ifdef _MSC_VER
#pragma comment(lib, "user32.lib")
#endif

typedef struct Node { int id, parent, index, kind; HWND widget; struct Node *next; } Node;
typedef struct Event { int id, kind; char *text; struct Event *next; } Event;
static HWND window;
static Node *nodes;
static Event *head, *tail;
static int closed, suppress_change, last_kind;
static char *last_text;
static int viewport_width=360, viewport_height=240, resized;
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
static LRESULT CALLBACK proc(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg) {
    case WM_SIZE:
      viewport_width=LOWORD(lp); viewport_height=HIWORD(lp); resized=1;
      /* Sent messages can run inside GetMessage without making it return. */
      PostMessageW(w,WM_APP,0,0); return 0;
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
  closed=0; window=CreateWindowExW(0,wc.lpszClassName,L"Luna Native",WS_OVERLAPPEDWINDOW,CW_USEDEFAULT,CW_USEDEFAULT,360,240,NULL,NULL,instance,NULL);
  if(!window) return -1;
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
    DWORD style=WS_CHILD|WS_VISIBLE|(kind==2?SS_CENTER:kind==3?(WS_TABSTOP|BS_PUSHBUTTON):(WS_TABSTOP|WS_BORDER|ES_AUTOHSCROLL));
    child=CreateWindowExW(0,cls,s,style,0,0,1,1,window,NULL,GetModuleHandleW(NULL),NULL);
  }
  free(s); if((kind==2 || kind==3 || kind==5) && !child) { free(n); return -1; }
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
int luna_windows_width(void) { return viewport_width; }
int luna_windows_height(void) { return viewport_height; }
int luna_windows_frame(int id,int x,int y,int w,int h) {
  Node *n=find(id); if(!n || w<0 || h<0) return -1;
  return !n->widget || MoveWindow(n->widget,x,y,w,h,TRUE) ? 0 : -1;
}
void luna_windows_close(void) {
  if(window) DestroyWindow(window);
  while(nodes) { Node *n=nodes; nodes=n->next; free(n); }
  while(head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(last_text); last_text=NULL;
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
int luna_windows_width(void) { return 0; }
int luna_windows_height(void) { return 0; }
int luna_windows_frame(int id,int x,int y,int w,int h) { (void)id;(void)x;(void)y;(void)w;(void)h;return -1; }
#endif
