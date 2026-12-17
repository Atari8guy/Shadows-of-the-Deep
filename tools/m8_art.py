"""Abandoned Mines creatures (Milestone 8a): the Cave Bat and the Mine Golem.
16x24 cells.  The golem is drawn in the level's rock and ore colours (st*, mo*),
so it is made of the mine it lives in."""
from palette import idx
from m6_art import tinted

KEY = {'.': 0, 'K': idx('K'), 'a': idx('st1'), 'b': idx('st2'), 'c': idx('st3'), 'd': idx('st4'),
       'e': idx('st5'), 'o': idx('mo1'), 'O': idx('mo2'), 'Q': idx('mo3'), 'r': idx('hp3'),
       'R': idx('hp4'), 'p': idx('pu1'), 'P': idx('pu2'), 'q': idx('pu3'), 'w': idx('bn3')}


def g(rows):
    rows = [r for r in rows.strip('\n').split('\n') if r]
    assert len(rows) == 24, len(rows)
    for r in rows:
        assert len(r) == 16, (len(r), r)
    return [[KEY[c] for c in r] for r in rows]


def mirror(gr):
    return [list(reversed(r)) for r in gr]


E = "................\n"

# ---------------------------------------------------------------- Cave Bat
BAT_A = E * 3 + """
K..............K
KK............KK
KpK..........KpK
KPpK..K..K..KpPK
KPPpKKpKKpKKpPPK
.KPPpKpppppKpPK.
.KqPPKpRpRpKPPK.
..KqPKpppppKPK..
...KKKKpwpKKK...
.......KKK......
"""+E*11
BAT_B = E * 3 + """
................
......K..K......
.....KpKKpK.....
..KKKKpppppKKKK.
.KPPpKpRpRpKpPPK
KPPPpKpppppKpPPK
KqPpKKKpwpKKKpPK
Kq.KK..KKK..KKqK
K..............K
................
"""+E*11
BAT_DEAD = E * 19 + """
......KKKK......
...KKKpppPKKK...
..KPPKpRpKpPPK..
...KKKKKKKKKK...
"""+E*1

# ---------------------------------------------------------------- Mine Golem
GO_DOWN = """
................
................
.....KKKKKK.....
....KdeddcbK....
...KdedddccbK...
...KdKOKKOKbK...
...KcdddddcbK...
..KKKcbbbcbKKK..
.KdeKKKKKKKKedK.
KdedcdOdcddcdcbK
KedcKdcQOdcKdcbK
KdcbKcddcccKcbaK
KcbaKbcOccbKbaK.
.KKKKbbcbbaKKKK.
.KdcKKKKKKKKdcK.
.KcbK......KcbK.
....KdcK.KdcK...
....KcbK.KcbK...
...KdcbK.KdcbK..
...KcbaK.KcbaK..
..KdccbK.KdccbK.
..KKKKKK.KKKKKK.
................
................
"""
GO_UP = """
................
................
.....KKKKKK.....
....KdeddcbK....
...KdedddccbK...
...KdeddcccbK...
...KcdddddcbK...
..KKKcbbbcbKKK..
.KdeKKKKKKKKedK.
KdedcdddcddcdcbK
KedcKdcccdcKdcbK
KdcbKcddOccKcbaK
KcbaKbccccbKbaK.
.KKKKbbcbbaKKKK.
.KdcKKKKKKKKdcK.
.KcbK......KcbK.
....KdcK.KdcK...
....KcbK.KcbK...
...KdcbK.KdcbK..
...KcbaK.KcbaK..
..KdccbK.KdccbK.
..KKKKKK.KKKKKK.
................
................
"""
GO_LEFT = """
................
................
....KKKKKK......
...KdeddcbK.....
..KdeddddccK....
..KOKdddccbK....
..KdddddcbbK....
...KKcbbbbK.....
..KdeKKKKKKK....
.KdedcdOdcdeK...
KedcKdcQOdcdcK..
KdcKKcddcccbcK..
KcbaKbcOccbbaK..
.KKKbbbcbbaKK...
...KKKKKKKKK....
....KdcK.KdcK...
....KcbK.KcbK...
...KdcbK.KdcbK..
...KcbaK.KcbaK..
..KdccbK.KdccbK.
..KKKKKK.KKKKKK.
................
................
................
"""
GO_LEFT_B = """
................
................
....KKKKKK......
...KdeddcbK.....
..KdeddddccK....
..KOKdddccbK....
..KdddddcbbK....
...KKcbbbbK.....
..KdeKKKKKKK....
.KdedcdOdcdeK...
KedcKdcQOdcdcK..
KdcKKcddcccbcK..
KcbaKbcOccbbaK..
.KKKbbbcbbaKK...
...KKKKKKKKK....
.....KdcKdcK....
.....KcbKcbK....
.....KdcKdcK....
....KdcbKcbK....
....KcbaKbaK....
...KdccbdccbK...
...KKKKKKKKKK...
................
................
"""
GO_DEAD = E * 16 + """
................
....KKK..KKK....
..KKdcbKKdcbK...
.KdcbaKdOcbaKK..
KdcOcbKcbbaKdcK.
KKKKKKKKKKKKKKK.
................
................
"""


def bat_frames():
    a, b = g(BAT_A), g(BAT_B)
    return [a, b, a, b, a, b, mirror(a), mirror(b)]


def golem_frames():
    def lift(gr, c0, c1):
        out = [row[:] for row in gr]
        for y in range(15, 24):
            for x in range(c0, c1 + 1):
                out[y - 1][x] = gr[y][x]
        for x in range(c0, c1 + 1):
            out[23][x] = 0
        return out
    d, u = g(GO_DOWN), g(GO_UP)
    l, lb = g(GO_LEFT), g(GO_LEFT_B)
    return [d, lift(d, 2, 7), u, lift(u, 9, 14), l, lb, mirror(l), mirror(lb)]


def sprites():
    out = []
    bt = bat_frames()
    out += [('bat%d' % i, f) for i, f in enumerate(bt)] + tinted(bt, 'bat')
    out.append(('batdead', g(BAT_DEAD)))
    go = golem_frames()
    out += [('golem%d' % i, f) for i, f in enumerate(go)] + tinted(go, 'golem')
    out.append(('golemdead', g(GO_DEAD)))
    return out


def steam(frame):
    """16 x 24 steam: 0/1 the full plume (two flickers), 2 the warning wisp"""
    import random
    rnd = random.Random(301 + frame * 17)
    gr = [[0] * 16 for _ in range(24)]
    n, top = (150, 0) if frame < 2 else (40, 14)
    cols = [idx('bn2'), idx('bn3'), idx('W')]
    for _ in range(n):
        y = rnd.uniform(top, 23.9)
        spread = 2 + (23 - y) * (0.28 if frame < 2 else 0.12)
        x = rnd.gauss(8, spread / 1.6)
        xi, yi = int(x), int(y)
        if 0 <= xi < 16 and 0 <= yi < 24:
            gr[yi][xi] = cols[min(2, int(rnd.random() * 2 + (y - top) / (24 - top)))]
    return gr


_old_sprites = sprites


def sprites():
    return _old_sprites() + [('steam0', steam(0)), ('steam1', steam(1)), ('steam2', steam(2))]


# ------------------------------------------------------------------ the Iron Guardian
IW, IH = 32, 40


def _ig_base(step):
    """the Iron Guardian, 32 x 40: a hulking riveted automaton with a furnace
    in its chest and coals for eyes.  step 0/1: which leg is lifted"""
    P = idx
    gr = [[0] * IW for _ in range(IH)]

    def px(x, y, c):
        if 0 <= x < IW and 0 <= y < IH:
            gr[y][x] = P(c)

    def rect(x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                px(x, y, c)

    def sym(x0, y0, x1, y1, c):            # a rectangle and its mirror
        rect(x0, y0, x1, y1, c)
        rect(IW - 1 - x1, y0, IW - 1 - x0, y1, c)

    # legs (drawn first: the body overlaps their tops)
    for side, lift in ((0, step == 0), (1, step == 1)):
        x0 = 8 if side == 0 else 18
        dy = -2 if lift else 0
        rect(x0 - 1, 28 + dy, x0 + 6, 39 + dy, 'K')
        rect(x0, 29 + dy, x0 + 5, 38 + dy, 'ir1')
        rect(x0 + 1, 29 + dy, x0 + 2, 36 + dy, 'ir2')
        rect(x0, 33 + dy, x0 + 5, 33 + dy, 'K')              # knee plate seam
        rect(x0 - 1, 37 + dy, x0 + 6, 38 + dy, 'ir2')        # boot
        rect(x0 - 1, 37 + dy, x0 + 6, 37 + dy, 'ir3')
    # torso
    rect(6, 10, 25, 29, 'K')
    rect(7, 11, 24, 28, 'ir1')
    rect(8, 11, 15, 27, 'ir2')
    rect(8, 11, 10, 25, 'ir3')
    rect(7, 26, 24, 28, 'ir1')                               # belt
    rect(7, 26, 24, 26, 'K')
    rect(14, 27, 17, 28, 'am4')                              # buckle
    # the furnace grille in its chest
    rect(11, 15, 20, 22, 'K')
    rect(12, 16, 19, 21, 'fa3')
    rect(13, 17, 18, 20, 'fa2')
    rect(14, 18, 17, 19, 'fa1')
    for x in (13, 15, 17, 19):
        rect(x, 16, x, 21, 'K')
    # pauldrons
    sym(1, 9, 9, 15, 'K')
    sym(2, 10, 8, 14, 'ir2')
    sym(2, 10, 7, 11, 'ir3')
    sym(2, 14, 8, 14, 'ir1')
    # arms and great iron fists
    sym(1, 15, 6, 26, 'K')
    sym(2, 16, 5, 25, 'ir1')
    sym(2, 16, 3, 24, 'ir2')
    sym(0, 24, 7, 31, 'K')
    sym(1, 25, 6, 30, 'ir2')
    sym(1, 25, 3, 27, 'ir3')
    sym(1, 30, 6, 30, 'ir1')
    # head: a squat helm sunk between the shoulders
    rect(10, 1, 21, 11, 'K')
    rect(11, 2, 20, 10, 'ir2')
    rect(11, 2, 14, 9, 'ir3')
    rect(11, 2, 20, 2, 'cw2')
    rect(15, 2, 16, 10, 'ir1')                               # crest ridge
    rect(11, 6, 20, 7, 'K')                                  # visor slit
    rect(12, 6, 14, 6, 'fa2')
    rect(17, 6, 19, 6, 'fa2')
    px(13, 6, 'fa1')
    px(18, 6, 'fa1')
    rect(12, 7, 19, 7, 'fa3')
    # rivets
    for (x, y) in ((8, 13), (23, 13), (8, 24), (23, 24), (4, 12), (27, 12), (12, 9), (19, 9)):
        px(x, y, 'bn2')
    return gr


def _ig_recolor(gr, mapping):
    names = {idx(k): v for k, v in mapping.items()}
    return [[idx(names[c]) if c in names else c for c in row] for row in gr]


def iron_guardian():
    a, b = _ig_base(0), _ig_base(1)
    white = _ig_recolor(a, {'ir1': 'cw2', 'ir2': 'W', 'ir3': 'W', 'K': 'cw1',
                            'fa3': 'W', 'fa2': 'W', 'am4': 'W', 'bn2': 'W'})
    red = _ig_recolor(a, {'ir1': 'd', 'ir2': 'r', 'ir3': 'R', 'cw2': 'X', 'fa3': 'X', 'fa2': 'fa1'})
    blue = _ig_recolor(a, {'ir1': 'ic1', 'ir2': 'ic2', 'ir3': 'ic3', 'cw2': 'W',
                           'fa3': 'ic2', 'fa2': 'ic3', 'fa1': 'W'})
    import random
    rnd = random.Random(77)                 # lightning crawling over the plates
    for _ in range(5):
        x, y = rnd.randrange(4, 28), rnd.randrange(4, 30)
        for _ in range(7):
            if 0 <= x < IW and 0 <= y < IH and blue[y][x]:
                blue[y][x] = idx('W')
            x += rnd.choice((-1, 0, 1))
            y += 1
    return [('iron0', a), ('iron1', b), ('ironwhite', white), ('ironred', red), ('ironblue', blue)]


_old_sprites2 = sprites


def sprites():
    return _old_sprites2() + iron_guardian()
