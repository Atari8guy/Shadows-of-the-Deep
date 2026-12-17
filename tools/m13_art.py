"""The Obsidian Throne (Milestone 13): the Shadow Sorcerer (32x40) in his robes
with a staff of violet fire, his second form - a towering shade of smoke with
crimson eyes - and the coloured wards (36x44 rings) he raises: red (Fire breaks
it), blue (Frost) and gold (Lightning)."""
import math
from palette import idx

SW, SH = 32, 40


def _new(w=SW, h=SH):
    return [[0] * w for _ in range(h)]


def _px(gr, x, y, c):
    if 0 <= y < len(gr) and 0 <= x < len(gr[0]):
        gr[y][x] = idx(c) if c else 0


def _rect(gr, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            _px(gr, x, y, c)


def _orb(gr, cx, cy, r, c1, c2, c3):
    for y in range(cy - r - 1, cy + r + 2):
        for x in range(cx - r - 1, cx + r + 2):
            d = math.hypot(x - cx, y - cy)
            if d <= r + 0.4:
                _px(gr, x, y, c3 if d < r * 0.45 else c2 if d < r * 0.8 else c1)


def sorcerer(bob=0, cast=False):
    """robed and hooded, a staff of violet fire in his right hand"""
    g = _new()
    y0 = 2 + bob
    # the robe: a long cone, deep violet-black, hem in tatters
    for y in range(y0 + 10, 40):
        t = (y - y0 - 10) / 28.0
        half = int(5 + t * 9)
        _rect(g, 16 - half - 1, y, 15 + half + 1, y, 'K')
        _rect(g, 16 - half, y, 15 + half, y, 'pu1')
        _rect(g, 16 - half, y, 16 - half + 1, y, 'st3')
        _rect(g, 13, y, 18, y, 'pu2' if y > y0 + 14 else 'pu1')
    for x in range(3, 29, 3):                        # ragged hem
        _px(g, x, 39, 0)
        _px(g, x + 1, 38, 'K')
    _rect(g, 14, y0 + 14, 17, 38, 'mo1')             # a crimson stole
    _rect(g, 15, y0 + 14, 16, 38, 'mo2')
    # a pointed hood, rounded at the shoulders
    for i, y in enumerate(range(y0 - 2, y0 + 13)):
        half = min(1 + i // 2, 6) if i < 12 else 6 + (i - 11)
        _rect(g, 16 - half - 1, y, 15 + half + 1, y, 'K')
        _rect(g, 16 - half, y, 15 + half, y, 'pu1')
        _px(g, 16 - half, y, 'pu2')
        _px(g, 17 - half, y, 'pu2')
    for i, y in enumerate(range(y0 + 4, y0 + 11)):     # the dark inside the hood
        half = 2 if i in (0, 6) else 3
        _rect(g, 16 - half, y, 15 + half, y, 'K')
    _px(g, 14, y0 + 6, 'W' if cast else 'mo3')        # eyes
    _px(g, 17, y0 + 6, 'W' if cast else 'mo3')
    _rect(g, 15, y0 + 9, 16, y0 + 10, 'st3')          # a grey beard's tip
    # arms and staff
    if cast:                                          # both arms raised, the orb ablaze
        for i in range(9):                            # sleeves, flaring up and out
            _rect(g, 8 - i // 3, y0 + 13 - i, 10 - i // 3, y0 + 13 - i, 'pu1')
            _px(g, 7 - i // 3, y0 + 13 - i, 'K')
            _rect(g, 21 + i // 3, y0 + 13 - i, 23 + i // 3, y0 + 13 - i, 'pu1')
            _px(g, 24 + i // 3, y0 + 13 - i, 'K')
        _rect(g, 25, 0, 25, y0 + 8, 'wd2')
        _orb(g, 25, 3, 3, 'pu2', 'pu3', 'W')
        for (x, y) in ((6, y0 + 2), (4, y0 + 3), (7, y0 + 0)):
            _px(g, x, y, 'pu3')                       # sparks off the left hand
    else:
        for i in range(10):                           # sleeves, hanging wide
            _rect(g, 9 - i // 3, y0 + 13 + i, 11 - i // 4, y0 + 13 + i, 'pu1')
            _px(g, 8 - i // 3, y0 + 13 + i, 'K')
            _rect(g, 20 + i // 4, y0 + 13 + i, 22 + i // 3, y0 + 13 + i, 'pu1')
            _px(g, 23 + i // 3, y0 + 13 + i, 'K')
        _px(g, 7, y0 + 23, 'bn2')
        _px(g, 25, y0 + 21, 'bn2')
        _rect(g, 26, y0 + 3, 26, 39, 'wd2')            # the staff
        _rect(g, 27, y0 + 3, 27, 39, 'wd1')
        _orb(g, 26, y0 + 1, 2, 'pu2', 'pu3', 'W')
    return g


def shade(bob=0, cast=False):
    """the second form: a horned shade of smoke, taller than the hall's doors"""
    g = _new()
    y0 = 1 + bob
    for y in range(y0 + 8, 40):                      # smoke body, widening, wisping
        t = (y - y0 - 8) / 30.0
        half = int(6 + t * 9 + 2 * math.sin(y * 0.9 + bob))
        _rect(g, 16 - half, y, 15 + half, y, 'pu1')     # a violet glow at its edge
        _rect(g, 16 - half + 1, y, 15 + half - 1, y, 'st2')
        _rect(g, 16 - half + 3, y, 15 + half - 3, y, 'st1')
        if y % 3 == 0:
            _px(g, 16 - half + 2, y, 'pu2')
            _px(g, 15 + half - 2, y, 'pu2')
    for x in range(2, 30, 4):
        _px(g, x, 39 - (x % 3), 0)
    for i, hw in enumerate((3, 5, 6, 6, 6, 6, 6, 5, 5, 4, 3)):   # a long skull
        y = y0 + 2 + i
        _rect(g, 16 - hw - 1, y, 15 + hw + 1, y, 'pu1')
        _rect(g, 16 - hw, y, 15 + hw, y, 'st1')
        _px(g, 16 - hw, y, 'st2')
    for i in range(5):                                # horns sweeping up and out
        _px(g, 10 - i, y0 + 3 - i // 2, 'st4')
        _px(g, 21 + i, y0 + 3 - i // 2, 'st4')
        _px(g, 10 - i, y0 + 4 - i // 2, 'K')
        _px(g, 21 + i, y0 + 4 - i // 2, 'K')
    eye = 'W' if cast else 'mo3'
    for (x, y) in ((12, y0 + 6), (13, y0 + 6), (13, y0 + 7), (14, y0 + 7),     # slanted eyes
                   (19, y0 + 6), (18, y0 + 6), (18, y0 + 7), (17, y0 + 7)):
        _px(g, x, y, eye)
    _rect(g, 14, y0 + 10, 17, y0 + 10, 'mo2')         # a red maw
    _px(g, 15, y0 + 11, 'mo1')
    if cast:                                          # claws raised, violet fire between
        for (x0, s) in ((4, 1), (27, -1)):
            for i in range(8):
                _px(g, x0 + s * (i // 3), y0 + 18 - i, 'st2')
                _px(g, x0 + s * (i // 3) + s, y0 + 18 - i, 'K')
        _orb(g, 16, y0 + 22, 3, 'pu1', 'pu2', 'pu3')
    else:
        for (x0, s) in ((5, 1), (26, -1)):            # long arms hanging
            for i in range(14):
                _px(g, x0 + s * (i // 5), y0 + 14 + i, 'st2')
                _px(g, x0 + s * (i // 5) - s, y0 + 14 + i, 'K')
            for k in range(3):
                _px(g, x0 + s * 2 + k * s - s, y0 + 28, 'st4')
    return g


WARD = {'r': ('mo2', 'mo3', 'fa2'), 'b': ('ic1', 'ic2', 'W'), 'g': ('go1', 'go2', 'go3')}


def ward(col, w=36, h=44):
    """an oval ring of light, brightest at its rim, with runes on it"""
    c1, c2, c3 = WARD[col]
    g = [[0] * w for _ in range(h)]
    cx, cy, rx, ry = (w - 1) / 2, (h - 1) / 2, w / 2 - 1, h / 2 - 1
    for y in range(h):
        for x in range(w):
            d = math.hypot((x - cx) / rx, (y - cy) / ry)
            if 0.88 <= d <= 1.0:
                a = math.atan2(y - cy, x - cx)
                rune = int((a + math.pi) / (2 * math.pi) * 16) % 4 == 0
                _px(g, x, y, c3 if d > 0.96 else (c3 if rune else c2) if d > 0.92 else c1)
    return g


def _recol(gr, fn):
    return [[fn(c) for c in row] for row in gr]


def sprites():
    import m12_art
    out = []
    out += [(n, g) for n, g in m12_art.sprites() if n.startswith('knight') or n.startswith('mbolt')]
    s0, s1, sc = sorcerer(0), sorcerer(1), sorcerer(0, True)
    h0, h1, hc = shade(0), shade(1), shade(0, True)
    white = lambda gr: _recol(gr, lambda c: idx('W') if c else 0)
    out += [('sorc0', s0), ('sorc1', s1), ('sorcwhite', white(s0)), ('sorccast', sc),
            ('shade0', h0), ('shade1', h1), ('shadewhite', white(h0)), ('shadecast', hc),
            ('wardr', ward('r')), ('wardb', ward('b')), ('wardg', ward('g'))]
    return out
