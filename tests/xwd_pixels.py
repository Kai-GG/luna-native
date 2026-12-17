#!/usr/bin/env python3
"""Print pixel colours of an X11 window, using only the standard library.

    xwd_pixels.py <window id> <x>,<y> [<x>,<y> ...]

Grabs the window with `xwd -id` (package x11-apps / xwd) and prints one line
per point, `x,y rrggbb`, in window coordinates. Used by tests/gtk-tsx.sh to
check what GTK really painted (background colours, borders, radius corners).
"""
import struct
import subprocess
import sys


def grab(win):
    data = subprocess.run(["xwd", "-silent", "-id", win], check=True, capture_output=True).stdout
    names = ("header_size file_version pixmap_format pixmap_depth width height xoffset byte_order "
             "bitmap_unit bitmap_bit_order bitmap_pad bits_per_pixel bytes_per_line visual_class "
             "red_mask green_mask blue_mask bits_per_rgb colormap_entries ncolors window_width "
             "window_height window_x window_y border").split()
    hdr = dict(zip(names, struct.unpack(">25I", data[:100])))
    off = hdr["header_size"] + hdr["ncolors"] * 12
    return hdr, data, off


def pixel(hdr, data, off, x, y):
    bpp = hdr["bits_per_pixel"]
    if bpp not in (24, 32):
        raise SystemExit("unsupported XWD depth: %d bpp" % bpp)
    step = bpp // 8
    pos = off + y * hdr["bytes_per_line"] + x * step
    raw = data[pos:pos + step]
    value = int.from_bytes(raw, "little" if hdr["byte_order"] == 0 else "big")

    def chan(mask):
        shift = (mask & -mask).bit_length() - 1
        bits = bin(mask).count("1")
        v = (value & mask) >> shift
        return v * 255 // ((1 << bits) - 1)

    return chan(hdr["red_mask"]), chan(hdr["green_mask"]), chan(hdr["blue_mask"])


def main():
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    hdr, data, off = grab(sys.argv[1])
    for spec in sys.argv[2:]:
        x, y = (int(v) for v in spec.split(","))
        if not (0 <= x < hdr["width"] and 0 <= y < hdr["height"]):
            print("%d,%d outside" % (x, y))
            continue
        print("%d,%d %02x%02x%02x" % ((x, y) + pixel(hdr, data, off, x, y)))


if __name__ == "__main__":
    main()
