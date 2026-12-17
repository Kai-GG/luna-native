#!/usr/bin/env python3
"""Check pixel colours of an X11 window, using only the standard library.

    xwd_check.py <window id> <x>,<y>=<rrggbb>[:<tolerance>] [...]

Grabs the window once with `xwd -id` (see xwd_pixels.py) and compares each
point (window coordinates) with the expected colour; every channel may differ
by `tolerance` (default 0, 12 is right for JPEG). Prints one line per point and
exits 1 if any differs. Used by tests/gtk-widgets.sh to check what the GTK
image widget really painted.
"""
import importlib.util
import os
import sys

spec = importlib.util.spec_from_file_location(
    "xwd_pixels_lib", os.path.join(os.path.dirname(os.path.abspath(__file__)), "xwd_pixels.py"))
src = open(spec.origin).read().replace("\nmain()\n", "\n")
lib = {}
exec(compile(src, spec.origin, "exec"), lib)


def main():
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    hdr, data, off = lib["grab"](sys.argv[1])
    bad = 0
    for spec in sys.argv[2:]:
        point, want = spec.split("=")
        tol = 0
        if ":" in want:
            want, t = want.split(":")
            tol = int(t)
        x, y = (int(v) for v in point.split(","))
        if not (0 <= x < hdr["width"] and 0 <= y < hdr["height"]):
            print("%s outside the window" % point)
            bad = 1
            continue
        got = lib["pixel"](hdr, data, off, x, y)
        exp = tuple(int(want[i:i + 2], 16) for i in (0, 2, 4))
        ok = all(abs(g - e) <= tol for g, e in zip(got, exp))
        print("%s %s %02x%02x%02x (wanted %s +-%d)" % (point, "ok" if ok else "MISMATCH", *got, want, tol))
        if not ok:
            bad = 1
    sys.exit(bad)


main()
