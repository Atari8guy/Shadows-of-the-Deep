"""Sorcerer's Labyrinth tile art (16x16, palette indices): dressed slate under
a purple pall, cut with runes that glow a magical cyan.  The level palette makes
'st' purple-slate stone, 'fl' slate floor and 'mo' the cyan of the runes.
Its own pieces: teleport pads (three pairs), force barriers in two colours and
the crystal switch that swaps them, and walls that aren't really there."""
import random
import tiles as TL
from tiles import blank, put, rect, T
from palette import idx


def floor(variant, seed):
    """slate flags, with a rune cut in some"""
    rnd = random.Random(seed * 37 + variant * 11)
    g = blank('fl2')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            put(g, x, y, 'fl1' if r < 0.18 else 'fl3' if r < 0.28 else 'fl2')
    rect(g, 0, 15, 15, 15, 'fl0')                   # the flags' joints
    rect(g, 15, 0, 15, 15, 'fl0')
    rect(g, 0, 7, 7, 7, 'fl1')
    rect(g, 8, 8, 8, 14, 'fl1')
    if variant == 3:                                # a faint rune
        for (x, y) in ((5, 3), (6, 3), (7, 4), (6, 5), (5, 5), (10, 10), (11, 11), (10, 12)):
            put(g, x, y, 'mo1')
    return g


def runes(g, seed):
    """the levels' 'moss': glowing rune-script on the floor"""
    rnd = random.Random(seed)
    x, y = rnd.randint(2, 9), rnd.randint(3, 11)
    for i in range(5):
        put(g, x + i, y, 'mo1')
        if i % 2:
            put(g, x + i, y - 1, 'mo2')
        else:
            put(g, x + i, y + 1, 'mo1')


def face(seed, cracked=False):
    """dressed purple-slate blocks"""
    rnd = random.Random(seed)
    g = blank('st2')
    for y in range(T):
        for x in range(T):
            if rnd.random() < 0.2:
                put(g, x, y, 'st3' if rnd.random() < 0.6 else 'st1')
    for y in (4, 9, 14):                            # courses
        rect(g, 0, y, 15, y, 'st0')
        rect(g, 0, y - 1, 15, y - 1, 'st3')
    for (x, y0, y1) in ((5, 0, 3), (12, 5, 8), (3, 10, 13), (10, 10, 13)):
        rect(g, x, y0, x, y1, 'st0')
    rect(g, 0, 15, 15, 15, 'st0')
    if cracked:
        x, y = rnd.randint(4, 10), 1
        while y < 15:
            put(g, x, y, 'K')
            x += rnd.choice([-1, 0, 1, 1])
            y += 1
    return g


def rune_face(seed):
    """a great glowing rune set in the wall: the labyrinth's light"""
    g = face(seed)
    pts = ((7, 3), (8, 3), (6, 4), (9, 4), (5, 5), (10, 5), (7, 6), (8, 6), (7, 7), (8, 7),
           (7, 8), (8, 8), (5, 9), (10, 9), (6, 10), (9, 10), (7, 11), (8, 11))
    for (x, y) in pts:
        put(g, x, y, 'mo3')
    for (x, y) in ((7, 4), (8, 4), (7, 10), (8, 10)):
        put(g, x, y, 'mo2')
    return g


def door(seed):
    g = TL.door(seed)
    base = face(seed + 1)
    for y in range(T):
        for x in (0, 1, 14, 15):
            g[y][x] = base[y][x]
    return g


def pillar_base(seed):
    g = blank('st0')
    rect(g, 2, 0, 13, 13, 'K')
    rect(g, 3, 0, 12, 13, 'st2')
    rect(g, 3, 0, 5, 13, 'st4')
    rect(g, 3, 5, 12, 6, 'mo2')                     # a band of runes
    for x in (4, 7, 10):
        put(g, x, 5, 'mo3')
    rect(g, 1, 13, 14, 15, 'st3')
    rect(g, 1, 13, 14, 13, 'st4')
    return g


def pillar_top(floor_tile):
    g = [row[:] for row in floor_tile]
    rect(g, 2, 2, 13, 15, 'K')
    rect(g, 3, 3, 12, 15, 'st2')
    rect(g, 3, 3, 5, 15, 'st4')
    rect(g, 1, 1, 14, 3, 'st3')                     # capital
    rect(g, 1, 1, 14, 1, 'st5')
    return g


def obelisk(floor_tile, seed):
    """a small obelisk of runes (statues and rubble)"""
    g = [row[:] for row in floor_tile]
    rect(g, 5, 1, 10, 14, 'K')
    rect(g, 6, 2, 9, 13, 'st3')
    rect(g, 6, 2, 6, 13, 'st5')
    rect(g, 7, 0, 8, 1, 'K')
    for y in (4, 7, 10):
        put(g, 8, y, 'mo3')
        put(g, 7, y + 1, 'mo2')
    rect(g, 4, 14, 11, 15, 'st1')
    return g


# ---------------------------------------------------------------- the labyrinth's tricks
PAD_COL = {1: ('mo1', 'mo2', 'mo3'), 2: ('pu1', 'pu2', 'pu3'), 3: ('go2', 'go3', 'go4')}


def pad(n):
    """a teleport pad: a ring of light; its twin has the same colour"""
    c1, c2, c3 = PAD_COL[n]
    g = floor(0, 0)
    for y in range(T):
        for x in range(T):
            d = ((x - 7.5) ** 2 + (y - 7.5) ** 2) ** 0.5
            if 5.5 <= d < 7.2:
                put(g, x, y, c2)
            elif 4.5 <= d < 5.5:
                put(g, x, y, c3)
            elif d < 2.5:
                put(g, x, y, c1)
    for (x, y) in ((7, 1), (8, 14), (1, 8), (14, 7)):
        put(g, x, y, 'W')
    return g


BAR_COL = {'c': ('mo1', 'mo2', 'mo3'), 'm': ('pu1', 'pu2', 'pu3')}


def barrier(colour, up):
    """a wall of force (up), or the line where one stands (down)"""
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
    """the crystal switch: its orb shows which barriers stand (strike it to swap)"""
    g = floor(0, 2)
    c1, c2, c3 = BAR_COL['c' if state == 0 else 'm']
    rect(g, 4, 11, 11, 14, 'st2')                   # pedestal
    rect(g, 4, 11, 11, 11, 'st4')
    rect(g, 6, 9, 9, 10, 'st3')
    for y in range(T):
        for x in range(T):
            d = ((x - 7.5) ** 2 + (y - 5) ** 2) ** 0.5
            if d < 4.3:
                put(g, x, y, c2 if d > 2.5 else c3)
    put(g, 6, 3, 'W')
    return g


def revealed(base):
    """a wall that isn't there, shown up by Reveal: a shimmering outline"""
    g = [row[:] for row in base]
    for y in range(T):
        for x in range(T):
            if (x + y) % 2 == 0:
                g[y][x] = idx('fl1')
    for i in range(0, 16, 2):
        for (x, y) in ((i, 0), (i, 15), (0, i), (15, i)):
            put(g, x, y, 'mo3')
    return g
