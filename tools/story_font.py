"""Story-page font for Shadows of the Deep: a proportional book hand with
serifed, heavy-stemmed capitals, a lower case, and illuminated initials.

Glyph art: capitals 9 rows (rows 0-8), lower case on an 11-row grid (rows 0-2
ascenders, 3-8 x-height, 9-10 descenders).  Rendered into 8 x 12 cells with a
gold ramp (light at the top, deep at the base) and a black drop shadow.
"""
from palette import idx

CAPS = {
 'A': ["...XX...", "...XX...", "..X.XX..", "..X.XX..", ".X...XX.", ".XXXXXX.", ".X...XX.", "X....XX.", "XX..XXXX"],
 'B': ["XXXXX.", ".XX..X", ".XX..X", ".XX.X.", ".XXXX.", ".XX..X", ".XX..X", ".XX..X", "XXXXX."],
 'C': ["..XXXX", ".XX..X", "XX....", "XX....", "XX....", "XX....", "XX....", ".XX..X", "..XXX."],
 'D': ["XXXX..", ".XX.X.", ".XX..X", ".XX..X", ".XX..X", ".XX..X", ".XX..X", ".XX.X.", "XXXX.."],
 'E': ["XXXXXX", ".XX..X", ".XX...", ".XX.X.", ".XXXX.", ".XX.X.", ".XX...", ".XX..X", "XXXXXX"],
 'F': ["XXXXXX", ".XX..X", ".XX...", ".XX.X.", ".XXXX.", ".XX.X.", ".XX...", ".XX...", "XXXX.."],
 'G': ["..XXXX", ".XX..X", "XX....", "XX....", "XX.XXX", "XX..X.", "XX..X.", ".XX.X.", "..XXX."],
 'H': ["XXX.XXX", ".XX..X.", ".XX..X.", ".XX..X.", ".XXXXX.", ".XX..X.", ".XX..X.", ".XX..X.", "XXX.XXX"],
 'I': ["XXXX", ".XX.", ".XX.", ".XX.", ".XX.", ".XX.", ".XX.", ".XX.", "XXXX"],
 'J': ["..XXXX", "...XX.", "...XX.", "...XX.", "...XX.", "...XX.", "X..XX.", "X..XX.", ".XXX.."],
 'K': ["XXX.XX", ".XX.X.", ".XX.X.", ".XXX..", ".XXX..", ".XX.X.", ".XX.X.", ".XX..X", "XXX.XX"],
 'L': ["XXXX..", ".XX...", ".XX...", ".XX...", ".XX...", ".XX...", ".XX...", ".XX..X", "XXXXXX"],
 'M': ["XX...XX", ".XX.XX.", ".XX.XX.", ".X.X.X.", ".X.X.X.", ".X...X.", ".X...X.", ".X...X.", "XXX.XXX"],
 'N': ["XX..XXX", ".XX..X.", ".XXX.X.", ".X.X.X.", ".X.XXX.", ".X..XX.", ".X..XX.", ".X...X.", "XXX..X."],
 'O': ["..XXX..", ".XX..X.", "XX....X", "XX....X", "XX....X", "XX....X", "XX....X", ".XX..X.", "..XXX.."],
 'P': ["XXXXX.", ".XX..X", ".XX..X", ".XX..X", ".XXXX.", ".XX...", ".XX...", ".XX...", "XXXX.."],
 'Q': ["..XXX..", ".XX..X.", "XX....X", "XX....X", "XX....X", "XX..X.X", "XX...XX", ".XX..X.", "..XXX.X"],
 'R': ["XXXXX.", ".XX..X", ".XX..X", ".XX..X", ".XXXX.", ".XX.X.", ".XX..X", ".XX..X", "XXX.XX"],
 'S': [".XXXX", "XX..X", "XX...", ".XX..", "..XX.", "...XX", "...XX", "X..XX", "XXXX."],
 'T': ["XXXXXX", "X.XX.X", "..XX..", "..XX..", "..XX..", "..XX..", "..XX..", "..XX..", ".XXXX."],
 'U': ["XXX.XXX", ".XX..X.", ".XX..X.", ".XX..X.", ".XX..X.", ".XX..X.", ".XX..X.", ".XX..X.", "..XXX.."],
 'V': ["XXX.XXX", ".XX..X.", ".XX..X.", ".XX..X.", "..XX.X.", "..XX.X.", "..XXX..", "...XX..", "...X..."],
 'W': ["XX....XX", ".XX...X.", ".XX...X.", ".XX.X.X.", ".XX.X.X.", ".XXXXXX.", ".XXX.XX.", ".XX..XX.", ".X....X."],
 'X': ["XXX.XX", ".XX.X.", ".XX.X.", "..XX..", "..XX..", "..XXX.", ".X.XX.", ".X.XX.", "XX.XXX"],
 'Y': ["XXX.XX", ".XX.X.", ".XX.X.", "..XX..", "..XX..", "..XX..", "..XX..", "..XX..", ".XXXX."],
 'Z': ["XXXXXX", "X...XX", "...XX.", "...XX.", "..XX..", ".XX...", ".XX...", "XX...X", "XXXXXX"],
}

_ = ''
LOWER = {
 'a': [_, _, _, ".XXX.", "....X", ".XXXX", "X...X", "X..XX", ".XX.X"],
 'b': ["XX...", ".X...", ".X...", ".XXX.", ".X..X", ".X..X", ".X..X", ".X..X", "X.XX."],
 'c': [_, _, _, ".XXX", "X..X", "X...", "X...", "X..X", ".XX."],
 'd': ["...XX", "....X", "....X", ".XXXX", "X...X", "X...X", "X...X", "X...X", ".XXX.X"],
 'e': [_, _, _, ".XX.", "X..X", "XXXX", "X...", "X..X", ".XX."],
 'f': ["..XX", ".X..", ".X..", "XXX.", ".X..", ".X..", ".X..", ".X..", "XXX."],
 'g': [_, _, _, ".XX.X", "X..X.", "X..X.", ".XX..", "X....", ".XXX.", "X...X", ".XXX."],
 'h': ["XX...", ".X...", ".X...", ".XXX.", ".X..X", ".X..X", ".X..X", ".X..X", "XX.XX"],
 'i': [_, ".X.", _, "XX.", ".X.", ".X.", ".X.", ".X.", "XXX"],
 'j': [_, "..X", _, ".XX", "..X", "..X", "..X", "..X", "..X", "X.X", ".X."],
 'k': ["XX...", ".X...", ".X...", ".X.XX", ".X.X.", ".XX..", ".XX..", ".X.X.", "XX.XX"],
 'l': ["XX.", ".X.", ".X.", ".X.", ".X.", ".X.", ".X.", ".X.", "XXX"],
 'm': [_, _, _, "XXX.XX.", ".X.X..X", ".X.X..X", ".X.X..X", ".X.X..X", "XX.X.XX"],
 'n': [_, _, _, "XXXX.", ".X..X", ".X..X", ".X..X", ".X..X", "XX.XX"],
 'o': [_, _, _, ".XX.", "X..X", "X..X", "X..X", "X..X", ".XX."],
 'p': [_, _, _, "XXXX.", ".X..X", ".X..X", ".X..X", ".X..X", ".XXX.", ".X...", "XXX.."],
 'q': [_, _, _, ".XXXX", "X..X.", "X..X.", "X..X.", "X..X.", ".XXX.", "...X.", "..XXX"],
 'r': [_, _, _, "XX.X", ".XX.", ".X..", ".X..", ".X..", "XXX."],
 's': [_, _, _, ".XXX", "X...", ".XX.", "...X", "X..X", "XXX."],
 't': [_, ".X..", ".X..", "XXXX", ".X..", ".X..", ".X..", ".X.X", "..X."],
 'u': [_, _, _, "XX.XX", ".X..X", ".X..X", ".X..X", ".X.XX", "..X.X"],
 'v': [_, _, _, "XX.XX", "X...X", "X...X", ".X.X.", ".X.X.", "..X.."],
 'w': [_, _, _, "XX...XX", ".X...X.", ".X.X.X.", ".X.X.X.", "..X.X..", "..X.X.."],
 'x': [_, _, _, "XX.XX", ".X.X.", "..X..", "..X..", ".X.X.", "XX.XX"],
 'y': [_, _, _, "XX.XX", ".X..X", ".X..X", ".X..X", "..XXX", "....X", "X..X.", ".XX.."],
 'z': [_, _, _, "XXXX", "X..X", "..X.", ".X..", "X..X", "XXXX"],
}

PUNCT = {
 '.': [_, _, _, _, _, _, _, "XX", "XX"],
 ',': [_, _, _, _, _, _, _, "XX", "XX", ".X", "X."],
 "'": ["XX", ".X", "X."],
 ':': [_, _, _, "XX", "XX", _, _, "XX", "XX"],
 '!': ["XX", "XX", "XX", "XX", "XX", "X.", _, "XX", "XX"],
 '-': [_, _, _, _, _, "XXX"],
 '?': [".XX.", "X..X", "...X", "..X.", ".X..", ".X..", _, ".X..", ".X.."],
 '~': [_, _, _, _, ".X...X", "X.X.X.", "...X.."],     # title flourish
}

# figures, all one width (the credits fill them in while the game runs)
DIGITS = {
 '0': [".XXX.", "XX..X", "XX..X", "XX..X", "XX..X", "XX..X", "XX..X", "XX..X", ".XXX."],
 '1': ["..XX.", ".XXX.", "..XX.", "..XX.", "..XX.", "..XX.", "..XX.", "..XX.", ".XXXX"],
 '2': [".XXX.", "X..XX", "...XX", "...XX", "..XX.", ".XX..", "XX...", "XX..X", "XXXXX"],
 '3': [".XXX.", "X..XX", "...XX", "...XX", "..XX.", "...XX", "...XX", "X..XX", ".XXX."],
 '4': ["...XX", "..XXX", "..XXX", ".X.XX", ".X.XX", "X..XX", "XXXXX", "...XX", "..XXX"],
 '5': ["XXXXX", "XX...", "XX...", "XXXX.", "...XX", "...XX", "...XX", "X..XX", ".XXX."],
 '6': ["..XX.", ".XX..", "XX...", "XXXX.", "XX..X", "XX..X", "XX..X", "XX..X", ".XXX."],
 '7': ["XXXXX", "X..XX", "...XX", "..XX.", "..XX.", "..XX.", ".XX..", ".XX..", ".XX.."],
 '8': [".XXX.", "XX..X", "XX..X", ".XXX.", "XX..X", "XX..X", "XX..X", "XX..X", ".XXX."],
 '9': [".XXX.", "XX..X", "XX..X", "XX..X", ".XXXX", "...XX", "...XX", "..XX.", ".XX.."],
}

ORDER = (' ' + ''.join(sorted(CAPS)) + ''.join(sorted(LOWER)) + ".,':!-?~" + '0123456789')
CELL_W, CELL_H = 8, 12
SPACE_W = 3


def _rows(ch):
    if ch in CAPS:
        return CAPS[ch]
    if ch in LOWER:
        return LOWER[ch]
    if ch in DIGITS:
        return DIGITS[ch]
    return PUNCT[ch]


def width(ch):
    if ch == ' ':
        return SPACE_W
    return max(len(r) for r in _rows(ch))


def _ramp(y):
    return idx('go4') if y <= 1 else idx('go3') if y <= 4 else idx('go2') if y <= 7 else idx('go1')


def glyph_cell(ch):
    """8 x 12 cell: the letter in gold (lit from above) and a drop shadow"""
    g = [[0] * CELL_W for _ in range(CELL_H)]
    if ch == ' ':
        return g
    rows = _rows(ch)
    K = idx('K')
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c == 'X' and x + 1 < CELL_W and y + 1 < CELL_H:
                g[y + 1][x + 1] = K
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c == 'X':
                g[y][x] = _ramp(y)
    return g


def sheet():
    """all glyphs, one 8 x 12 cell after another (blitter step 8)"""
    out = bytearray()
    for ch in ORDER:
        for row in glyph_cell(ch):
            out += bytes(row)
    return bytes(out)


# ---- illuminated initials: a capital at double size on a red ground, gold frame
INIT_W, INIT_H = 26, 26


def initial(ch):
    K = idx('K')
    g = [[idx('hp1')] * INIT_W for _ in range(INIT_H)]
    for y in range(INIT_H):                         # deep red, a little lighter inside
        for x in range(INIT_W):
            if 3 <= x < INIT_W - 3 and 3 <= y < INIT_H - 3:
                g[y][x] = idx('hp2') if (x + y) % 7 else idx('hp1')
    for i in range(INIT_W):                         # gold frame with dark keyline
        for (x, y) in ((i, 0), (i, INIT_H - 1), (0, i), (INIT_W - 1, i)):
            if 0 <= y < INIT_H and 0 <= x < INIT_W:
                g[y][x] = idx('go2')
        for (x, y) in ((i, 1), (i, INIT_H - 2), (1, i), (INIT_W - 2, i)):
            if 1 <= x < INIT_W - 1 and 1 <= y < INIT_H - 1:
                g[y][x] = idx('go4') if (x <= 1 or y <= 1) else idx('go1')
    for (x, y) in ((3, 3), (INIT_W - 4, 3), (3, INIT_H - 4), (INIT_W - 4, INIT_H - 4)):
        g[y][x] = idx('go3')                        # corner studs
    rows = CAPS[ch]
    w = max(len(r) for r in rows)
    ox, oy = (INIT_W - 2 * w) // 2, (INIT_H - 18) // 2
    for y, r in enumerate(rows):                    # shadow first
        for x, c in enumerate(r):
            if c == 'X':
                for dy in (0, 1):
                    for dx in (0, 1):
                        g[oy + 2 * y + dy + 1][ox + 2 * x + dx + 1] = K
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c == 'X':
                for dy in (0, 1):
                    for dx in (0, 1):
                        yy = 2 * y + dy
                        col = idx('go4') if yy < 4 else idx('go3') if yy < 10 else idx('go2') if yy < 15 else idx('go1')
                        g[oy + yy][ox + 2 * x + dx] = col
    return g
