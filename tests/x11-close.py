#!/usr/bin/env python3
"""Ask an X11 window to close the way a window manager does: send it a
WM_DELETE_WINDOW client message (xdotool 3.20160805 only has windowclose,
which destroys the X window under the toolkit's feet). Usage: x11-close.py <window-id>"""
import ctypes, sys

x11 = ctypes.CDLL("libX11.so.6")
x11.XOpenDisplay.restype = ctypes.c_void_p
x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
x11.XInternAtom.restype = ctypes.c_ulong
x11.XInternAtom.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
x11.XSendEvent.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_int, ctypes.c_long, ctypes.c_void_p]
x11.XFlush.argtypes = [ctypes.c_void_p]


class ClientMessage(ctypes.Structure):
    _fields_ = [("type", ctypes.c_int), ("serial", ctypes.c_ulong), ("send_event", ctypes.c_int),
                ("display", ctypes.c_void_p), ("window", ctypes.c_ulong), ("message_type", ctypes.c_ulong),
                ("format", ctypes.c_int), ("data", ctypes.c_long * 5)]


class XEvent(ctypes.Union):
    _fields_ = [("client", ClientMessage), ("pad", ctypes.c_long * 24)]


dpy = x11.XOpenDisplay(None)
if not dpy:
    sys.exit("cannot open the display")
window = int(sys.argv[1], 0)
ev = XEvent()
ev.client.type = 33  # ClientMessage
ev.client.display = dpy
ev.client.window = window
ev.client.message_type = x11.XInternAtom(dpy, b"WM_PROTOCOLS", 0)
ev.client.format = 32
ev.client.data[0] = x11.XInternAtom(dpy, b"WM_DELETE_WINDOW", 0)
x11.XSendEvent(dpy, window, 0, 0, ctypes.byref(ev))
x11.XFlush(dpy)
