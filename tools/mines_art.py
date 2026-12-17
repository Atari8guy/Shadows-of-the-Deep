"""Abandoned Mines tile art (16x16, palette indices): tunnels hewn from dark
rock, shored with timber, with rails, mine carts, chasms, steam vents and ore.
The level palette makes 'st' charcoal-brown rock, 'fl' packed earth and 'mo'
rust-orange ore."""
import random
import tiles as TL
from tiles import blank, put, rect, T
from palette import idx


def floor(variant, seed):
    """packed earth and gravel"""
    rnd = random.Random(seed * 97 + variant * 13)
    g = blank('fl2')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            put(g, x, y, 'fl1' if r < 0.22 else 'fl3' if r < 0.34 else 'fl0' if r < 0.38 else 'fl2')
    for _ in range(3 + variant):                    # pebbles
        x, y = rnd.randint(1, 14), rnd.randint(1, 14)
        put(g, x, y, 'fl4')
        put(g, x + 1, y + 1, 'fl0')
    if variant == 3:                                # a rut
        y = rnd.randint(4, 11)
        for x in range(T):
            put(g, x, y, 'fl1')
            if rnd.random() < 0.4:
                put(g, x, y + 1, 'fl0')
    return g


def ore(g, seed):
    """rust-orange ore glinting in the rock / earth"""
    rnd = random.Random(seed)
    for _ in range(4):
        x, y = rnd.randint(2, 13), rnd.randint(2, 13)
        put(g, x, y, 'mo2')
        put(g, x + 1, y, 'mo1')
        if rnd.random() < 0.5:
            put(g, x, y - 1, 'mo3')


def face(seed, cracked=False):
    """rough-hewn rock, shored with a timber frame"""
    rnd = random.Random(seed)
    g = blank('st2')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            put(g, x, y, 'st1' if r < 0.25 else 'st3' if r < 0.45 else 'st0' if r < 0.5 else 'st2')
    for _ in range(5):                              # facets of hewn rock
        x, y = rnd.randint(0, 13), rnd.randint(1, 13)
        for i in range(rnd.randint(2, 4)):
            put(g, x + i, y, 'st4')
            put(g, x + i, y + 1, 'st1')
    if seed % 3 == 0:                               # a timber post
        x0 = 6 + seed % 4
        rect(g, x0, 0, x0 + 2, 15, 'wd2')
        rect(g, x0, 0, x0, 15, 'wd3')
        rect(g, x0 + 2, 0, x0 + 2, 15, 'wd1')
        for y in (3, 11):
            put(g, x0 + 1, y, 'ir2')
    rect(g, 0, 0, 15, 2, 'wd2')                     # the crossbeam
    rect(g, 0, 0, 15, 0, 'wd3')
    rect(g, 0, 2, 15, 2, 'wd1')
    rect(g, 0, 3, 15, 3, 'st0')
    for x in (3, 12):
        put(g, x, 1, 'ir2')
    if cracked:
        x, y = rnd.randint(4, 10), 4
        while y < 15:
            put(g, x, y, 'st0')
            put(g, x + 1, y, 'st1')
            x += rnd.choice([-1, 0, 1, 1])
            y += 1
    return g


def ore_face(seed):
    g = face(seed)
    ore(g, seed + 5)
    return g


def lamp_face(seed):
    """an oil lantern hung on the crossbeam"""
    g = face(seed)
    rect(g, 7, 3, 8, 4, 'ir1')
    rect(g, 5, 5, 10, 12, 'ir1')
    rect(g, 6, 6, 9, 11, 'fa1')
    rect(g, 7, 7, 8, 10, 'fa2')
    put(g, 7, 8, 'fa3')
    put(g, 8, 9, 'fa3')
    rect(g, 5, 12, 10, 12, 'ir2')
    return g


def door(seed):
    g = TL.door(seed)
    base = face(seed + 1)
    for y in range(T):
        for x in (0, 1, 14, 15):
            g[y][x] = base[y][x]
    for x in range(T):
        for y in range(3):
            g[y][x] = base[y][x]
    return g


def post_base(seed):
    """a timber prop (the mines' columns)"""
    g = blank('st0')
    rect(g, 4, 0, 11, 13, 'wd2')
    rect(g, 4, 0, 5, 13, 'wd3')
    rect(g, 10, 0, 11, 13, 'wd1')
    for y in (2, 9):
        rect(g, 4, y, 11, y, 'ir1')
        put(g, 7, y, 'ir3')
    rect(g, 2, 13, 13, 15, 'st2')
    rect(g, 2, 13, 13, 13, 'st4')
    return g


def post_top(floor_tile):
    g = [row[:] for row in floor_tile]
    rect(g, 0, 2, 15, 5, 'wd2')                     # a cap beam
    rect(g, 0, 2, 15, 2, 'wd3')
    rect(g, 0, 5, 15, 5, 'wd0')
    rect(g, 4, 6, 11, 15, 'wd2')
    rect(g, 4, 6, 5, 15, 'wd3')
    rect(g, 10, 6, 11, 15, 'wd1')
    put(g, 7, 3, 'ir3')
    return g


# ---------------------------------------------------------------- chasm, rails, carts
def chasm(edge, seed):
    """a shaft dropping into blackness (carts and blocks fall in and fill it)"""
    rnd = random.Random(seed)
    g = blank('K')
    for y in range(T):
        for x in range(T):
            if rnd.random() < 0.06:
                put(g, x, y, 'st0')
    if 'top' in edge:                               # the far wall of the shaft
        for y in range(0, 6):
            for x in range(T):
                put(g, x, y, 'st1' if y < 2 else 'st0' if y < 4 else 'K')
        for x in range(T):
            if rnd.random() < 0.3:
                put(g, x, 2, 'st2')
    if 'left' in edge:
        for y in range(T):
            put(g, 0, y, 'st1')
    if 'right' in edge:
        for y in range(T):
            put(g, 15, y, 'st0')
    if 'bot' in edge:                               # the lip on the near side
        for x in range(T):
            put(g, x, 15, 'fl3')
            put(g, x, 14, 'fl1' if x % 3 else 'fl0')
    return g


def rails(floor_tile, horiz):
    """a pair of iron rails on wooden sleepers"""
    g = [row[:] for row in floor_tile]
    for i in range(0, 16, 4):                       # sleepers
        for j in range(2, 14):
            if horiz:
                put(g, i + 1, j, 'wd1')
                put(g, i + 2, j, 'wd2')
            else:
                put(g, j, i + 1, 'wd1')
                put(g, j, i + 2, 'wd2')
    for k in range(T):
        for r in (4, 11):
            if horiz:
                put(g, k, r, 'ir3')
                put(g, k, r + 1, 'ir1')
            else:
                put(g, r, k, 'ir3')
                put(g, r + 1, k, 'ir1')
    return g


def cart(floor_tile, horiz):
    """a mine cart full of ore, on its rails"""
    g = rails(floor_tile, horiz)
    rect(g, 1, 3, 14, 13, 'K')
    rect(g, 2, 4, 13, 12, 'wd2')                    # timber body
    rect(g, 2, 4, 13, 5, 'wd3')
    rect(g, 2, 11, 13, 12, 'wd1')
    for x in (2, 13):
        rect(g, x, 4, x, 12, 'ir2')                 # iron bands
    rect(g, 2, 8, 13, 8, 'ir1')
    for (x, y) in ((4, 5), (6, 6), (9, 5), (11, 6), (7, 4), (5, 7), (10, 7)):
        put(g, x, y, 'mo2')                         # ore heaped in it
        put(g, x + 1, y, 'mo1')
    rect(g, 0, 14, 3, 15, 'K')                      # wheels
    rect(g, 12, 14, 15, 15, 'K')
    put(g, 1, 14, 'ir2')
    put(g, 13, 14, 'ir2')
    return g


def cart_pit():
    """a cart wedged in the shaft: you can walk over it"""
    g = chasm('', 3)
    rect(g, 1, 1, 14, 14, 'K')
    rect(g, 2, 2, 13, 13, 'wd1')
    rect(g, 2, 2, 13, 3, 'wd2')
    for x in (2, 13):
        rect(g, x, 2, x, 13, 'ir1')
    for (x, y) in ((5, 6), (8, 8), (10, 5), (6, 10)):
        put(g, x, y, 'mo1')
    return g


def block_pit():
    """a stone block jammed in the shaft"""
    g = chasm('', 4)
    rect(g, 2, 2, 13, 13, 'st3')
    rect(g, 2, 2, 13, 2, 'st5')
    rect(g, 2, 2, 2, 13, 'st4')
    rect(g, 13, 2, 13, 13, 'st1')
    rect(g, 2, 13, 13, 13, 'st1')
    return g


def vent(floor_tile, seed):
    """an iron grate over a steam vent (it scalds when it blows)"""
    g = [row[:] for row in floor_tile]
    rect(g, 2, 3, 13, 13, 'K')
    rect(g, 3, 4, 12, 12, 'ir1')
    for x in range(4, 12, 2):
        rect(g, x, 4, x, 12, 'K')
    rect(g, 3, 4, 12, 4, 'ir3')
    put(g, 7, 13, 'mo1')                            # rust stain
    put(g, 8, 13, 'mo1')
    return g


def crate(floor_tile, seed):
    g = [row[:] for row in floor_tile]
    rect(g, 1, 4, 14, 15, 'K')
    rect(g, 2, 5, 13, 14, 'wd2')
    rect(g, 2, 5, 13, 5, 'wd3')
    for i in range(10):
        put(g, 3 + i, 6 + i if 6 + i < 15 else 14, 'wd1')
    rect(g, 2, 14, 13, 14, 'wd0')
    for (x, y) in ((2, 5), (13, 5), (2, 14), (13, 14)):
        put(g, x, y, 'ir2')
    return g


def barrel(floor_tile, seed):
    g = [row[:] for row in floor_tile]
    for y in range(4, 16):
        w = 5 if y in (4, 15) else 6
        for x in range(8 - w, 8 + w):
            put(g, x, y, 'wd3' if x < 6 else 'wd2' if x < 10 else 'wd1')
    for y in (6, 12):
        rect(g, 3, y, 12, y, 'ir1')
    rect(g, 4, 4, 11, 4, 'wd0')
    return g
