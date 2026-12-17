"""Obsidian Fortress tile art (16x16, palette indices): great dressed blocks of
black glass, grey flagstones laid in a strict grid, and a restrained crimson
(banners, braziers' glow, the inlay of the floors).  The level palette makes
'st' near-black obsidian, 'fl' cold grey and 'mo' crimson.
Its own pieces: arrow slits (in a wall face, or the side of a wall), spike
floors (down, trembling, up), and force barriers with their crystal switch."""
import random
import tiles as TL
from tiles import blank, put, rect, T


def floor(variant, seed):
    """square grey flags in a strict grid, polished, a crimson inlay in some"""
    rnd = random.Random(seed * 53 + variant * 7)
    g = blank('fl2')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            put(g, x, y, 'fl1' if r < 0.10 else 'fl3' if r < 0.18 else 'fl2')
    rect(g, 0, 0, 15, 0, 'fl0')                     # joints: a 2x2 grid of flags
    rect(g, 0, 8, 15, 8, 'fl0')
    rect(g, 0, 0, 0, 15, 'fl0')
    rect(g, 8, 0, 8, 15, 'fl0')
    for (x, y) in ((2, 2), (10, 2), (2, 10), (10, 10)):       # polish
        put(g, x, y, 'fl4')
        put(g, x + 1, y, 'fl3')
    if variant == 3:                                # a crimson inlaid lozenge
        for (x, y) in ((4, 2), (3, 3), (5, 3), (2, 4), (6, 4), (3, 5), (5, 5), (4, 6)):
            put(g, x, y, 'mo1')
        put(g, 4, 4, 'mo2')
    return g


def dust(g, seed):
    """the levels' 'moss': a scatter of crimson dust and grit"""
    rnd = random.Random(seed)
    for _ in range(5):
        x, y = rnd.randint(1, 14), rnd.randint(1, 14)
        put(g, x, y, rnd.choice(('mo1', 'mo1', 'fl3', 'fl1')))


def face(seed, cracked=False):
    """great dressed blocks of obsidian, glossy, with a cold sheen"""
    rnd = random.Random(seed)
    g = blank('st1')
    for y in range(T):
        for x in range(T):
            if rnd.random() < 0.1:
                put(g, x, y, 'st2')
    for y in (7, 15):                               # two courses of big blocks
        rect(g, 0, y, 15, y, 'K')
    off = seed % 2 * 5
    for x in (3 + off, 11 + off):
        if x < 16:
            rect(g, x, 0, x, 6, 'K')
    for x in ((7 + off) % 16,):
        rect(g, x, 8, x, 14, 'K')
    for y0 in (0, 8):                               # sheen along each block's top
        rect(g, 0, y0, 15, y0, 'st3')
        for x in range(1, 15, 5):
            put(g, x, y0 + 1, 'st4')
    if cracked:
        x, y = rnd.randint(4, 10), 1
        while y < 15:
            put(g, x, y, 'fl3')
            put(g, x + 1, y, 'K')
            x += rnd.choice([-1, 0, 1, 1])
            y += 1
    return g


def banner_face(seed):
    """a crimson banner hung on the wall, a black sigil on it"""
    g = face(seed)
    rect(g, 4, 0, 11, 0, 'go1')                     # the rod
    rect(g, 4, 1, 11, 12, 'mo1')
    rect(g, 5, 1, 10, 11, 'mo2')
    rect(g, 5, 1, 5, 11, 'mo3')
    for i in range(3):                              # swallow-tail end
        rect(g, 4 + i, 12 + i, 7 - i, 12 + i, 'mo1')
        rect(g, 8 + i, 12 + i, 11 - i, 12 + i, 'mo1')
    for (x, y) in ((7, 4), (8, 4), (6, 5), (9, 5), (7, 6), (8, 6), (7, 7), (8, 7), (7, 8), (8, 8)):
        put(g, x, y, 'K')                           # a black tower sigil
    return g


def brazier_face(seed):
    """an iron cresset in the wall, burning low and red: the fortress's light"""
    g = face(seed)
    rect(g, 4, 9, 11, 11, 'K')
    rect(g, 5, 9, 10, 10, 'st3')
    rect(g, 7, 12, 8, 14, 'K')
    for (x, y, c) in ((6, 8, 'mo2'), (7, 7, 'mo3'), (8, 6, 'fa2'), (9, 8, 'mo2'),
                      (8, 7, 'mo3'), (7, 8, 'fa2'), (6, 7, 'mo1'), (9, 7, 'mo1')):
        put(g, x, y, c)
    return g


def door(seed):
    g = TL.door(seed)
    base = face(seed + 1)
    for y in range(T):
        for x in (0, 1, 14, 15):
            g[y][x] = base[y][x]
    return g


def pillar_base(seed):
    """a squared obsidian column banded in crimson"""
    g = blank('st0')
    rect(g, 2, 0, 13, 13, 'K')
    rect(g, 3, 0, 12, 13, 'st1')
    rect(g, 3, 0, 4, 13, 'st3')
    rect(g, 3, 4, 12, 5, 'mo1')
    put(g, 3, 4, 'mo2')
    rect(g, 1, 12, 14, 15, 'st2')
    rect(g, 1, 12, 14, 12, 'st4')
    return g


def pillar_top(floor_tile):
    g = [row[:] for row in floor_tile]
    rect(g, 2, 2, 13, 15, 'K')
    rect(g, 3, 3, 12, 15, 'st1')
    rect(g, 3, 3, 4, 15, 'st3')
    rect(g, 1, 1, 14, 3, 'st2')                     # a squared capital
    rect(g, 1, 1, 14, 1, 'st4')
    return g


def armour(floor_tile, seed):
    """an empty suit of black armour on a stand (statues and rubble)"""
    g = [row[:] for row in floor_tile]
    rect(g, 4, 14, 11, 15, 'st0')                   # the stand
    rect(g, 6, 1, 9, 5, 'K')                        # helm
    rect(g, 7, 2, 8, 4, 'st3')
    rect(g, 6, 3, 9, 3, 'K')
    put(g, 7, 0, 'mo2')                             # a crimson plume
    put(g, 8, 0, 'mo1')
    rect(g, 4, 6, 11, 11, 'K')                      # cuirass
    rect(g, 5, 6, 10, 10, 'st2')
    rect(g, 5, 6, 6, 10, 'st4')
    rect(g, 6, 12, 7, 14, 'K')                      # legs
    rect(g, 8, 12, 9, 14, 'K')
    if seed % 2:
        rect(g, 12, 2, 12, 13, 'st4')               # a halberd beside it
        rect(g, 11, 2, 13, 3, 'st3')
    return g


def slit_down(seed):
    """a wall face pierced by an arrow slit (it shoots out at the floor)"""
    g = face(100)
    rect(g, 5, 1, 10, 14, 'st4')                    # a dressed stone frame
    rect(g, 5, 1, 10, 1, 'st5')
    rect(g, 6, 2, 9, 13, 'st2')
    rect(g, 7, 2, 8, 13, 'K')                       # the slit, and its cross
    rect(g, 6, 7, 9, 8, 'K')
    put(g, 7, 4, 'mo2')                             # a red glint of an arrowhead
    put(g, 8, 5, 'mo1')
    put(g, 7, 11, 'mo1')
    return g


def slit_side(top_tile, right):
    """the side of a wall pierced by an arrow slit, seen from above"""
    g = [row[:] for row in top_tile]
    x0 = 9 if right else 0
    rect(g, x0, 4, x0 + 6, 11, 'st4')
    rect(g, x0, 4, x0 + 6, 4, 'st5')
    rect(g, x0, 6, x0 + 6, 9, 'K')
    tip = x0 + 5 if right else x0 + 1
    put(g, tip, 7, 'mo2')
    put(g, tip, 8, 'mo1')
    return g


def spikes(state, seed=0):
    """spike floor: 0 down (the holes), 1 trembling (the tips show), 2 up"""
    g = floor(0, seed)
    holes = [(x, y) for y in (3, 7, 11, 15) for x in ((2, 6, 10, 14) if y % 8 == 3 else (4, 8, 12))]
    for (x, y) in holes:
        put(g, x, y, 'K')
        put(g, x - 1, y, 'fl0')
        put(g, x + 1, y, 'fl1')
        if state == 1:
            put(g, x, y - 1, 'st5')
        elif state == 2:
            rect(g, x - 1, y - 1, x + 1, y, 'st3')      # a steel spike, lit on its left
            put(g, x - 1, y - 1, 'st5')
            put(g, x, y - 2, 'st5')
            put(g, x, y - 3, 'W')
            put(g, x + 1, y, 'K')
    return g


BAR_COL = {'c': ('mo1', 'mo2', 'mo3'), 'm': ('pu1', 'pu2', 'pu3')}


def barrier(colour, up):
    """a wall of force (up), or the line where one stands (down): crimson or violet"""
    c1, c2, c3 = BAR_COL[colour]
    g = floor(0, 1)
    if not up:
        rect(g, 0, 7, 15, 8, c1)
        for x in range(1, 16, 4):
            put(g, x, 7, c2)
        return g
    for x in range(T):
        for y in range(T):
            put(g, x, y, c1 if (x + y // 2) % 3 else c2)
    for x in range(1, 16, 3):
        rect(g, x, 0, x, 15, c3)
    rect(g, 0, 0, 15, 0, 'W')
    rect(g, 0, 15, 15, 15, c1)
    return g


def switch(state):
    """the crystal switch on its pedestal: its orb shows which barriers stand"""
    g = floor(0, 2)
    c1, c2, c3 = BAR_COL['c' if state == 0 else 'm']
    rect(g, 4, 11, 11, 14, 'st2')
    rect(g, 4, 11, 11, 11, 'st4')
    rect(g, 6, 9, 9, 10, 'st3')
    for y in range(T):
        for x in range(T):
            d = ((x - 7.5) ** 2 + (y - 5) ** 2) ** 0.5
            if d < 4.3:
                put(g, x, y, c2 if d > 2.5 else c3)
    put(g, 6, 3, 'W')
    return g


def rack(floor_tile, seed):
    """a rack of spears and blades (the fortress's crates)"""
    g = [row[:] for row in floor_tile]
    rect(g, 1, 13, 14, 14, 'wd1')                   # the frame
    rect(g, 1, 4, 14, 4, 'wd2')
    rect(g, 1, 4, 1, 14, 'wd1')
    rect(g, 14, 4, 14, 14, 'wd1')
    for i, x in enumerate((4, 7, 10, 12)):
        rect(g, x, 2, x, 13, 'st5' if i % 2 else 'st4')
        put(g, x, 1, 'W' if (i + seed) % 2 else 'st6')
        put(g, x, 0, 'st5')
    rect(g, 1, 15, 14, 15, 'st0')
    return g


def throne(floor_tile, seed=0):
    """the Obsidian Throne: a tall black seat, its cushion crimson, gold-edged"""
    g = [row[:] for row in floor_tile]
    rect(g, 2, 13, 13, 15, 'st0')                   # the step
    rect(g, 2, 13, 13, 13, 'st3')
    rect(g, 3, 0, 12, 12, 'K')                      # the high back, pointed
    rect(g, 4, 1, 11, 11, 'st2')
    rect(g, 4, 1, 5, 11, 'st4')
    put(g, 3, 0, 0)
    put(g, 12, 0, 0)
    put(g, 7, 0, 'go2')
    put(g, 8, 0, 'go2')
    rect(g, 6, 3, 9, 7, 'mo1')                      # crimson inlay in the back
    rect(g, 7, 4, 8, 6, 'mo2')
    rect(g, 2, 8, 13, 12, 'K')                      # arms and seat
    rect(g, 3, 9, 12, 11, 'st3')
    rect(g, 5, 9, 10, 10, 'mo2')                    # the cushion
    rect(g, 5, 9, 10, 9, 'mo3')
    put(g, 2, 8, 'go2')
    put(g, 13, 8, 'go2')
    return g
