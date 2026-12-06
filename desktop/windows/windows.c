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
typedef struct Event { int id; struct Event *next; } Event;
static HWND window;
static Node *nodes;
static Event *head, *tail;
static int closed;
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
static LRESULT CALLBACK proc(HWND w,UINT msg,WPARAM wp,LPARAM lp) {
  switch(msg) {
    case WM_SIZE:
      viewport_width=LOWORD(lp); viewport_height=HIWORD(lp); resized=1;
      /* Sent messages can run inside GetMessage without making it return. */
      PostMessageW(w,WM_APP,0,0); return 0;
    case WM_COMMAND:
      if(HIWORD(wp)==BN_CLICKED && lp) {
        Node *n=nodes; while(n && n->widget!=(HWND)lp) n=n->next;
        if(n && n->kind==3) {
          Event *e=malloc(sizeof(*e)); if(!e) { closed=1; PostThreadMessageW(GetCurrentThreadId(),WM_APP,0,0); return 0; }
          e->id=n->id; e->next=NULL; if(tail) tail->next=e; else head=e; tail=e;
          PostMessageW(w,WM_APP,0,0);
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
  if(!window || id<=0 || index<0 || find(id) || kind<1 || kind>4) return -1;
  Node *p=parent ? find(parent) : NULL;
  if((parent && (!p || (p->kind!=1 && p->kind!=4))) || (!parent && nodes)) return -1;
  int children=0; for(Node *n=nodes;n;n=n->next) if(n->parent==parent) children++;
  if(parent && index!=children) return -1;
  wchar_t *s=wide(text,len); if(!s) return -1;
  Node *n=calloc(1,sizeof(*n)); if(!n) { free(s); return -1; }
  HWND child=NULL;
  if(kind==2 || kind==3) child=CreateWindowExW(0,kind==2?L"STATIC":L"BUTTON",s,WS_CHILD|WS_VISIBLE|(kind==3?WS_TABSTOP|BS_PUSHBUTTON:SS_CENTER),0,0,1,1,window,NULL,GetModuleHandleW(NULL),NULL);
  free(s); if((kind==2 || kind==3) && !child) { free(n); return -1; }
  n->id=id; n->parent=parent; n->index=index; n->kind=kind; n->widget=child; n->next=nodes; nodes=n;
  return 0;
}
int luna_windows_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if(!n || !n->widget) return -1;
  wchar_t *s=wide(text,len); if(!s) return -1;
  int ok=SetWindowTextW(n->widget,s); free(s); return ok?0:-1;
}
static int descendant(Node *n,int id) { while(n) { if(n->id==id) return 1; n=find(n->parent); } return 0; }
int luna_windows_remove(int id) {
  if(!find(id)) return -1;
  for(Node *n=nodes;n;n=n->next) if(descendant(n,id)) n->kind=-n->kind;
  Event **e=&head; tail=NULL;
  while(*e) { Event *v=*e; Node *n=find(v->id); if(n && n->kind<0) { *e=v->next; free(v); } else { tail=v; e=&v->next; } }
  Node **p=&nodes; while(*p) { Node *n=*p; if(n->kind<0) { *p=n->next; if(n->widget) DestroyWindow(n->widget); free(n); } else p=&n->next; }
  return 0;
}
int luna_windows_next(void) {
  MSG msg;
  while(!closed && !head && !resized) { int rc=GetMessageW(&msg,NULL,0,0); if(rc<=0) { closed=1; break; } if(!window || !IsDialogMessageW(window,&msg)) { TranslateMessage(&msg); DispatchMessageW(&msg); } }
  if(closed) return 0;
  if(!head) { resized=0; return -1; }
  Event *e=head; int id=e->id; head=e->next; if(!head) tail=NULL; free(e); return id;
}
int luna_windows_width(void) { return viewport_width; }
int luna_windows_height(void) { return viewport_height; }
int luna_windows_frame(int id,int x,int y,int w,int h) {
  Node *n=find(id); if(!n || w<0 || h<0) return -1;
  return !n->widget || MoveWindow(n->widget,x,y,w,h,TRUE) ? 0 : -1;
}
void luna_windows_close(void) {
  if(window) DestroyWindow(window);
  while(nodes) { Node *n=nodes; nodes=n->next; free(n); }
  while(head) { Event *e=head; head=e->next; free(e); } tail=NULL;
}
#else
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
