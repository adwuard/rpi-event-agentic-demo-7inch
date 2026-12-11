#!/usr/bin/env python3
"""Rewrites a lv_font_conv C file so its glyph bitmap is a string literal.

A brace list of several million hex bytes needs hundreds of MB of compiler memory,
which a Raspberry Pi Zero 2 W does not have. An octal-escaped string literal holds
the same bytes and compiles cheaply. Usage: shrink_bitmap.py <font.c> [...]
"""
import re
import sys

HEAD = "static LV_ATTRIBUTE_LARGE_CONST const uint8_t glyph_bitmap[] = {"
BYTES_PER_LINE = 32


def shrink(path):
    with open(path, encoding="utf-8") as f:
        lines = f.read().split("\n")

    start = next((i for i, l in enumerate(lines) if l.startswith(HEAD)), None)
    if start is None:
        return False
    end = next(i for i in range(start + 1, len(lines)) if lines[i].startswith("};"))

    data = bytearray()
    for line in lines[start + 1:end]:
        data.extend(int(tok, 16) for tok in re.findall(r"0x([0-9a-fA-F]{1,2})", line))

    out = lines[:start]
    out.append("static LV_ATTRIBUTE_LARGE_CONST const uint8_t glyph_bitmap[] =")
    for i in range(0, len(data), BYTES_PER_LINE):
        chunk = data[i:i + BYTES_PER_LINE]
        out.append('    "' + "".join("\\%03o" % b for b in chunk) + '"')
    out.append("    ;")
    out.extend(lines[end + 1:])

    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(out))
    return True


def main():
    for path in sys.argv[1:]:
        if shrink(path):
            print("[fonts] bitmap -> string literal:", path)
        else:
            print("[fonts] no bitmap array found:", path, file=sys.stderr)
            sys.exit(1)


if __name__ == "__main__":
    main()
