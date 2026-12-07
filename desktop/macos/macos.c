#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#ifdef __APPLE__
#include <dlfcn.h>
#include <pthread.h>
extern int pthread_main_np(void);
typedef void *Id;
typedef void *Sel;
typedef struct { double x,y; } Point;
typedef struct { double width,height; } Size;
typedef struct { Point origin; Size size; } Rect;
typedef struct Node { int id,parent,index,kind; Id view; struct Node *next; } Node;
typedef struct Event { int id,kind; char *text; struct Event *next; } Event;
static void *appkit,*objc;
static Id app,window,content,target,delegate,pool;
static Node *nodes;
static Event *head,*tail;
static int closed, suppress_change, last_kind;
static char *last_text;
static int class_registered;
static Id probe_label,probe_button,probe_entry;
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
static Node *find(int id) { for(Node *n=nodes;n;n=n->next) if(n->id==id) return n; return NULL; }
#define MSG0(obj,name) ((Id (*)(Id,Sel))send_msg)(obj,selector(name))
#define VOID0(obj,name) ((void (*)(Id,Sel))send_msg)(obj,selector(name))
#define VOID1(obj,name,arg) ((void (*)(Id,Sel,Id))send_msg)(obj,selector(name),arg)
static Id str(const unsigned char *s,int len) {
  if(len<0 || memchr(s,0,(size_t)len)) return NULL;
  Id cls=get_class("NSString");
  return ((Id (*)(Id,Sel,const void *,unsigned long,unsigned long))send_msg)(cls,selector("stringWithBytes:length:encoding:"),s,(unsigned long)len,4);
}
static void enqueue(int id,int kind,const char *text) {
  Event *e=calloc(1,sizeof(*e)); if(!e) { closed=1; return; }
  if(text) { size_t len=strlen(text); e->text=malloc(len+1); if(!e->text) { free(e); closed=1; return; } memcpy(e->text,text,len+1); }
  e->id=id; e->kind=kind; if(tail) tail->next=e; else head=e; tail=e;
}
static void on_click(Id self,Sel sel,Id sender) {
  (void)self;(void)sel;
  long id=((long (*)(Id,Sel))send_msg)(sender,selector("tag"));
  enqueue((int)id,1,NULL);
}
static void on_change(Id self,Sel sel,Id note) {
  (void)self;(void)sel;
  if(suppress_change) return;
  Id view=MSG0(note,"object"); Node *n=nodes;
  while(n && n->view!=view) n=n->next;
  if(!n || n->kind!=5) return;
  Id value=MSG0(view,"stringValue");
  const char *text=((const char *(*)(Id,Sel))send_msg)(value,selector("UTF8String"));
  if(!text) { closed=1; return; }
  enqueue(n->id,2,text);
}
static void on_close(Id self,Sel sel,Id note) { (void)self;(void)sel;(void)note; closed=1; }
static void on_resize(Id self,Sel sel,Id note) {
  (void)self;(void)sel;(void)note; if(!content) return;
  Rect r;
#if defined(__x86_64__)
  ((void (*)(Rect *,Id,Sel))send_stret)(&r,content,selector("bounds"));
#else
  r=((Rect (*)(Id,Sel))send_msg)(content,selector("bounds"));
#endif
  int w=(int)r.size.width, h=(int)r.size.height;
  if(w!=viewport_width || h!=viewport_height) { viewport_width=w; viewport_height=h; resized=1; }
}
static void on_backing(Id self,Sel sel,Id note) { (void)self;(void)sel;(void)note; resized=1; }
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
  pool=MSG0(MSG0(get_class("NSAutoreleasePool"),"alloc"),"init");
  Id cls=allocate_class(get_class("NSObject"),"LunaNativePrototypeTarget",0); if(!cls) goto fail;
  if(!add_method(cls,selector("lunaClick:"),(void *)on_click,"v@:@") || !add_method(cls,selector("controlTextDidChange:"),(void *)on_change,"v@:@") || !add_method(cls,selector("windowWillClose:"),(void *)on_close,"v@:@") || !add_method(cls,selector("windowDidResize:"),(void *)on_resize,"v@:@") || !add_method(cls,selector("windowDidChangeBackingProperties:"),(void *)on_backing,"v@:@")) goto fail;
  register_class(cls); class_registered=1; target=MSG0(MSG0(cls,"alloc"),"init"); delegate=target;
  app=MSG0(get_class("NSApplication"),"sharedApplication");
  ((int (*)(Id,Sel,long))send_msg)(app,selector("setActivationPolicy:"),0);
  VOID0(app,"finishLaunching");
  Rect r={{100,100},{360,240}};
  window=((Id (*)(Id,Sel,Rect,unsigned long,unsigned long,int))send_msg)(MSG0(get_class("NSWindow"),"alloc"),selector("initWithContentRect:styleMask:backing:defer:"),r,15UL,2UL,0);
  if(!window) goto fail;
  ((void (*)(Id,Sel,int))send_msg)(window,selector("setReleasedWhenClosed:"),0);
  VOID1(window,"setDelegate:",delegate); content=MSG0(window,"contentView");
  Id title=str((const unsigned char *)"Luna Native",11); VOID1(window,"setTitle:",title);
  VOID1(window,"makeKeyAndOrderFront:",NULL);
  ((void (*)(Id,Sel,int))send_msg)(app,selector("activateIgnoringOtherApps:"),1);
  closed=0; return 0;
fail:
  if(window) { VOID0(window,"release"); window=NULL; }
  if(target) { VOID0(target,"release"); target=NULL; delegate=NULL; }
  if(pool) { VOID0(pool,"drain"); pool=NULL; }
  if(!class_registered) {
    if(appkit) dlclose(appkit);
    if(objc) dlclose(objc);
    appkit=NULL; objc=NULL;
  }
  return -1;
}
int luna_macos_create(int id,int parent,int index,int kind,const unsigned char *text,int len) {
  if(!window || id<=0 || index<0 || find(id) || kind<1 || kind>5) return -1;
  Node *p=parent?find(parent):NULL;
  if((parent && (!p || (p->kind!=1 && p->kind!=4))) || (!parent && nodes)) return -1;
  int count=0; for(Node *n=nodes;n;n=n->next) if(n->parent==parent) count++;
  if(parent && index!=count) return -1;
  Id s=str(text,len); if(!s) return -1;
  Node *n=calloc(1,sizeof(*n)); if(!n) return -1;
  Id view=NULL;
  if(kind==2) {
    view=((Id (*)(Id,Sel,Id))send_msg)(get_class("NSTextField"),selector("wrappingLabelWithString:"),s);
    if(view) ((void (*)(Id,Sel,int))send_msg)(view,selector("setSelectable:"),0);
  }
  if(kind==3) {
    view=((Id (*)(Id,Sel,Id,Id,Sel))send_msg)(get_class("NSButton"),selector("buttonWithTitle:target:action:"),s,target,selector("lunaClick:"));
    if(view) ((void (*)(Id,Sel,long))send_msg)(view,selector("setTag:"),(long)id);
  }
  if(kind==5) {
    Rect frame={{0,0},{1,1}};
    view=((Id (*)(Id,Sel,Rect))send_msg)(MSG0(get_class("NSTextField"),"alloc"),selector("initWithFrame:"),frame);
    if(view) { VOID1(view,"setStringValue:",s); VOID1(view,"setDelegate:",target); }
  }
  if((kind==2 || kind==3 || kind==5) && !view) { free(n); return -1; }
  n->id=id;n->parent=parent;n->index=index;n->kind=kind;n->view=view;n->next=nodes;nodes=n;
  if(view) { VOID1(content,"addSubview:",view); if(kind==5) VOID0(view,"release"); }
  return 0;
}
int luna_macos_text(int id,const unsigned char *text,int len) {
  Node *n=find(id); if(!n || !n->view) return -1;
  Id s=str(text,len); if(!s) return -1;
  suppress_change=1; VOID1(n->view,n->kind==3?"setTitle:":"setStringValue:",s); suppress_change=0; return 0;
}
static int descendant(Node *n,int id) { while(n) { if(n->id==id) return 1; n=find(n->parent); } return 0; }
int luna_macos_remove(int id) {
  if(!find(id)) return -1;
  for(Node *n=nodes;n;n=n->next) if(descendant(n,id)) n->kind=-n->kind;
  Event **e=&head; tail=NULL;
  while(*e) { Event *v=*e; Node *n=find(v->id); if(n && n->kind<0) { *e=v->next; free(v->text); free(v); } else { tail=v; e=&v->next; } }
  Node **p=&nodes; while(*p) { Node *n=*p; if(n->kind<0) { *p=n->next; if(n->view) { if(n->kind==-5) VOID1(n->view,"setDelegate:",NULL); VOID0(n->view,"removeFromSuperview"); } free(n); } else p=&n->next; }
  return 0;
}
int luna_macos_next(void) {
  Id *mode=(Id *)dlsym(appkit,"NSDefaultRunLoopMode");
  if(!mode || !*mode) return 0;
  while(!closed && !head && !resized) {
    Id date=MSG0(get_class("NSDate"),"distantFuture");
    Id event=((Id (*)(Id,Sel,unsigned long,Id,Id,int))send_msg)(app,selector("nextEventMatchingMask:untilDate:inMode:dequeue:"),~0UL,date,*mode,1);
    if(event) VOID1(app,"sendEvent:",event);
    VOID0(pool,"drain");
    pool=MSG0(MSG0(get_class("NSAutoreleasePool"),"alloc"),"init");
  }
  free(last_text); last_text=NULL; last_kind=0;
  if(closed) return 0;
  if(!head) { resized=0; return -1; }
  Event *e=head; int id=e->id; head=e->next; if(!head) tail=NULL;
  last_kind=e->kind; last_text=e->text; free(e); return id;
}
int luna_macos_event_kind(void) { return last_kind; }
int luna_macos_event_text_len(void) { return last_text ? (int)strlen(last_text) : 0; }
int luna_macos_event_text_byte(int index) { return (unsigned char)last_text[index]; }
int luna_macos_scale(void) {
  if(!window) return 100;
  double f=((double (*)(Id,Sel))send_msg)(window,selector("backingScaleFactor"));
  int p=(int)(f*100.0+0.5);
  return p>0?p:100;
}
static int ceil_px(double v) { int i=(int)v; return v>(double)i ? i+1 : i; }
/* Preferred size from AppKit's own cell metrics (CoreText underneath): label 2,
   button 3, input 5. Returns the width; luna_macos_measure_height() the height. */
int luna_macos_measure(int kind,const unsigned char *text,int len,int max_width) {
  if(!window || (kind!=2 && kind!=3 && kind!=5)) return -1;
  Id s=str(text,len); if(!s) return -1;
  Id *slot=kind==2?&probe_label:kind==3?&probe_button:&probe_entry;
  if(!*slot) {
    Id view=NULL;
    if(kind==2) view=((Id (*)(Id,Sel,Id))send_msg)(get_class("NSTextField"),selector("wrappingLabelWithString:"),s);
    else if(kind==3) view=((Id (*)(Id,Sel,Id,Id,Sel))send_msg)(get_class("NSButton"),selector("buttonWithTitle:target:action:"),s,NULL,NULL);
    else { Rect f={{0,0},{1,1}}; view=((Id (*)(Id,Sel,Rect))send_msg)(MSG0(get_class("NSTextField"),"alloc"),selector("initWithFrame:"),f); }
    if(!view) return -1;
    if(kind!=5) MSG0(view,"retain");
    *slot=view;
  }
  Id view=*slot;
  VOID1(view,kind==3?"setTitle:":"setStringValue:",s);
  Id cell=MSG0(view,"cell"); if(!cell) return -1;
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
int luna_macos_frame(int id,int x,int y,int w,int h) {
  Node *n=find(id); if(!n || w<0 || h<0) return -1;
  if(n->view) { Rect r={{x,viewport_height-y-h},{w,h}}; ((void (*)(Id,Sel,Rect))send_msg)(n->view,selector("setFrame:"),r); }
  return 0;
}
void luna_macos_close(void) {
  while(nodes) { Node *n=nodes; nodes=n->next; if(n->kind==5 && n->view) VOID1(n->view,"setDelegate:",NULL); free(n); }
  while(head) { Event *e=head; head=e->next; free(e->text); free(e); } tail=NULL;
  free(last_text); last_text=NULL;
  probe_label=probe_button=probe_entry=NULL;
  if(window) { VOID1(window,"setDelegate:",NULL); VOID0(window,"close"); VOID0(window,"release"); window=NULL; }
  if(target) { VOID0(target,"release"); target=NULL; delegate=NULL; }
  if(pool) { VOID0(pool,"drain"); pool=NULL; }
  /* Objective-C classes are process-global; retain loaded libraries. */
}
#else
int luna_macos_event_kind(void) { return 0; }
int luna_macos_event_text_len(void) { return 0; }
int luna_macos_event_text_byte(int index) { (void)index; return 0; }
int luna_macos_open(void) { return -1; }
int luna_macos_create(int id,int parent,int index,int kind,const unsigned char *text,int len) { (void)id;(void)parent;(void)index;(void)kind;(void)text;(void)len;return -1; }
int luna_macos_text(int id,const unsigned char *text,int len) { (void)id;(void)text;(void)len;return -1; }
int luna_macos_remove(int id) { (void)id;return -1; }
int luna_macos_next(void) { return 0; }
void luna_macos_close(void) {}
int luna_macos_scale(void) { return 100; }
int luna_macos_measure(int kind,const unsigned char *text,int len,int max_width) { (void)kind;(void)text;(void)len;(void)max_width;return -1; }
int luna_macos_measure_height(void) { return 0; }
int luna_macos_width(void) { return 0; }
int luna_macos_height(void) { return 0; }
int luna_macos_frame(int id,int x,int y,int w,int h) { (void)id;(void)x;(void)y;(void)w;(void)h;return -1; }
#endif
