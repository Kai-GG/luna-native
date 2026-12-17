#!/usr/bin/env python3
"""Check that the text of a padded pill is inset inside it (GTK end-to-end).

    xwd_inset.py <window id> <x> <y> <w> <h> <pad>

(x, y, w, h) is the node's frame in window coordinates and `pad` its padding in
pixels. The pill colour is sampled from the middle of the top padding row; the
text "ink" is every pixel of the middle part of the frame (away from the
rounded corners) that differs from it. The padding rows at the top and bottom
must hold no ink and the inner box must hold some: text pinned to the top-left
of the outer frame (the padding added to the size but not to the text origin)
fails the top-row check.
"""
import sys

from xwd_pixels import grab, pixel


def main():
    win = sys.argv[1]
    x, y, w, h, pad = (int(v) for v in sys.argv[2:7])
    hdr, data, off = grab(win)
    bg = pixel(hdr, data, off, x + w // 2, y + 1)
    margin = max(pad * 3, 8)  # stay clear of the rounded corners
    top = bottom = inner = 0
    for dy in range(h):
        for dx in range(margin, w - margin):
            p = pixel(hdr, data, off, x + dx, y + dy)
            if p == bg:
                continue
            if dy < pad:
                top += 1
            elif dy >= h - pad:
                bottom += 1
            else:
                inner += 1
    print("bg=%02x%02x%02x top=%d bottom=%d inner=%d" % (bg + (top, bottom, inner)))
    if top or bottom or not inner:
        raise SystemExit(1)


main()
