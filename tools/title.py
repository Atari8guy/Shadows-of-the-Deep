"""The title screen (Milestone 15): tools/title_src.png (Kira at the crypt
mouth) scaled to the 320 x 200 view, with the title and the "Press fire to
start" line set in the story font.  Its own 256-colour palette:
  0          black
  1..TP_IMG  the picture
  TP_T..+3   the title's gold (light to deep), TP_T+4 its shadow
  TP_P..+3   the prompt's gold: the game blinks these four
  TP_N..+3, TP_H..+3  "Normal" and "Hard" (Milestone 19): the game lights the
             chosen one gold and dims the other
Writes build/title.bin (320 x 200, one byte a pixel), build/title_pal.bin
(768 bytes) and build/title.inc."""
import os
from PIL import Image, ImageFilter, ImageEnhance
import story_font as SF

W, H = 320, 200
TP_IMG = 238
TP_N = 239
TP_H = 243
DIFF_Y = 178
PIC_H = 160                     # picture rows; the prompt sits below
PROMPT_Y = 164
TP_T = 247
TP_P = 252
GOLD = [(255, 236, 150), (240, 196, 80), (200, 140, 40), (130, 80, 20)]   # light .. deep
SHADOW = (40, 8, 10)


def _glyph_rows(ch):
    return SF._rows(ch)


def _text_w(t, sc):
    return sum((SF.width(c) + 1) * sc for c in t)


def _draw_text(px, x0, y0, t, sc, base, shadow_i):
    """text in the story font at scale sc: gold ramp at base..base+3 (top to
    bottom), a drop shadow shadow_i (or none)"""
    x = x0
    for ch in t:
        if ch != ' ':
            rows = _glyph_rows(ch)
            if shadow_i is not None:
                for gy, r in enumerate(rows):
                    for gx, c in enumerate(r):
                        if c == 'X':
                            for dy in range(sc):
                                for dx in range(sc):
                                    X, Y = x + gx * sc + dx + sc, y0 + gy * sc + dy + sc
                                    if 0 <= X < W and 0 <= Y < H and px[X, Y] not in range(base, base + 4):
                                        px[X, Y] = shadow_i
            n = len(rows)
            for gy, r in enumerate(rows):
                band = min(3, gy * 4 // max(n, 1))
                for gx, c in enumerate(r):
                    if c == 'X':
                        for dy in range(sc):
                            for dx in range(sc):
                                X, Y = x + gx * sc + dx, y0 + gy * sc + dy
                                if 0 <= X < W and 0 <= Y < H:
                                    px[X, Y] = base + band
        x += (SF.width(ch) + 1) * sc


def build(out_dir, src=os.path.join(os.path.dirname(__file__), 'title_src.png')):
    im = Image.open(src).convert('RGB')
    im = im.resize((W, 172), Image.LANCZOS).crop((0, 6, W, 6 + PIC_H))        # (the bottom rows stay black,
    full = Image.new('RGB', (W, H))                  #  for the prompt: some screens
    full.paste(im, (0, 0))                           #  hide the last lines)
    im = full
    im = ImageEnhance.Contrast(im).enhance(1.08)
    im = im.filter(ImageFilter.UnsharpMask(radius=1, percent=60, threshold=2))
    q = im.quantize(colors=TP_IMG, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    qpal = q.getpalette()[:TP_IMG * 3]
    # indices: picture colours move up one (0 stays black)
    out = Image.new('P', (W, H))
    px = out.load()
    qp = q.load()
    for y in range(H):
        for x in range(W):
            px[x, y] = qp[x, y] + 1
    # darken the bands under the title and the prompt a little, for legibility
    pal = [(0, 0, 0)] + [tuple(qpal[i * 3:i * 3 + 3]) for i in range(TP_IMG)]
    while len(pal) < 256:
        pal.append((0, 0, 0))
    for i, c in enumerate(GOLD):
        pal[TP_T + i] = c
        pal[TP_P + i] = c
    pal[TP_T + 4] = SHADOW
    title = 'Shadows of the Deep'
    sc = 2
    tw = _text_w(title, sc)
    _draw_text(px, (W - tw) // 2, 10, title, sc, TP_T, TP_T + 4)
    prompt = 'Press Fire to Begin'
    pw = _text_w(prompt, 1)
    _draw_text(px, (W - pw) // 2, PROMPT_Y, prompt, 1, TP_P, None)
    # difficulty: "Normal" and "Hard", left / right to choose
    gap = 24
    x0n = (W - (_text_w('Normal', 1) + gap + _text_w('Hard', 1))) // 2
    for t, x0, base in (('Normal', x0n, TP_N), ('Hard', x0n + _text_w('Normal', 1) + gap, TP_H)):
        _draw_text(px, x0, DIFF_Y, t, 1, base, None)
        for i, c in enumerate(GOLD):
            pal[base + i] = c
    data = bytes(px[x, y] for y in range(H) for x in range(W))
    with open(os.path.join(out_dir, 'title.bin'), 'wb') as f:
        f.write(data)
    with open(os.path.join(out_dir, 'title_pal.bin'), 'wb') as f:
        f.write(bytes(c for rgb in pal for c in rgb))
    with open(os.path.join(out_dir, 'title.inc'), 'w') as f:
        f.write('; the title screen (tools/title.py)\n')
        f.write('TP_P = %d\nTP_N = %d\nTP_H = %d\n' % (TP_P, TP_N, TP_H))
        f.write('tp_gold dta %s\n' % ','.join(str(v) for c in GOLD for v in c))
        f.write('tp_dim dta %s\n' % ','.join(str(v // 4) for c in GOLD for v in c))
    prev = Image.new('RGB', (W, H))
    pp = prev.load()
    for y in range(H):
        for x in range(W):
            pp[x, y] = pal[px[x, y]]
    prev.resize((W * 2, int(H * 2.4)), Image.NEAREST).save(os.path.join(out_dir, 'title_preview.png'))
    return len(data)


if __name__ == '__main__':
    import sys
    print(build(sys.argv[1] if len(sys.argv) > 1 else '.'))
