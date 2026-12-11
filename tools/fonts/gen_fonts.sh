#!/usr/bin/env bash
# Regenerates the LVGL bitmap fonts used by the CES demo UI.
# Requires Node.js (lv_font_conv is fetched through npx).
# Usage: tools/fonts/gen_fonts.sh
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
TTF="$HERE/ttf"
OUT="$HERE/../../source/embedded/src/ces_ui/fonts"
CONV="npx --yes lv_font_conv"

LATIN=(-r 0x20-0x7E -r 0xA0-0xFF -r 0x2010-0x2027 -r 0x2030-0x2033 -r 0x2044 -r 0x20AC -r 0x2122)
CJK=(-r 0x3000-0x30FF -r 0x4E00-0x9FFF -r 0xFF00-0xFFEF)

mkdir -p "$OUT"

# gen <name> <size> <bpp> <font file> [extra args...]
gen() {
    local name=$1 size=$2 bpp=$3 font=$4
    shift 4
    echo "[fonts] $name ($size px, ${bpp} bpp)"
    $CONV --font "$TTF/$font" "$@" --size "$size" --bpp "$bpp" --format lvgl -o "$OUT/$name.c"
}

gen manrope_16 16 4 Manrope.ttf "${LATIN[@]}" --no-compress --lv-fallback lv_font_noto_cjk_16
gen manrope_20 20 4 Manrope.ttf "${LATIN[@]}" --no-compress --lv-fallback lv_font_noto_cjk_22
gen manrope_24 24 4 Manrope.ttf "${LATIN[@]}" --no-compress --lv-fallback lv_font_noto_cjk_22
gen lora_30    30 4 Lora.ttf    "${LATIN[@]}" --no-compress --lv-fallback lv_font_noto_cjk_30
gen lora_42    42 4 Lora.ttf    "${LATIN[@]}" --no-compress --lv-fallback lv_font_noto_cjk_30

# Full CJK coverage for every CJK font. A per-string subset goes stale the
# moment a new UI string is added and renders missing glyphs, so no subsets.
gen noto_cjk_16 16 2 NotoSansCJKsc-Regular.otf "${CJK[@]}"

# Full CJK coverage for AI replies and recognized speech (Chinese, Japanese).
gen noto_cjk_22 22 2 NotoSansCJKsc-Regular.otf "${CJK[@]}"
gen noto_cjk_30 30 2 NotoSansCJKsc-Regular.otf "${CJK[@]}"

# lv_font_conv exports the font under the output basename (e.g. manrope_16);
# the UI references the lv_font_<name> declared in ces_fonts.h, so prefix the
# exported struct.
for name in manrope_16 manrope_20 manrope_24 lora_30 lora_42 noto_cjk_16 noto_cjk_22 noto_cjk_30; do
    perl -pi -e "s/^const lv_font_t ${name} =/const lv_font_t lv_font_${name} =/; s/^lv_font_t ${name} =/lv_font_t lv_font_${name} =/" "$OUT/$name.c"
done

# Huge brace-list bitmaps need hundreds of MB of compiler memory; rewrite them
# as string literals (already shrunk files are skipped by the tool's error).
python3 "$HERE/shrink_bitmap.py" "$OUT"/*.c || true
