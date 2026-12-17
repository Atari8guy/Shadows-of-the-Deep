"""Crystal Grotto tile art (16x16, palette indices): caverns of violet stone
shot through with glowing crystal, over a starlit abyss.  The level palette
makes 'st' violet stone, 'fl' dark indigo floor and 'mo' the cyan glow of the
crystals.  Its own pieces: mirrors, the beam's source and its receptor, the
light beam, and bridges of light that only Reveal shows."""
import random
import tiles as TL
from tiles import blank, put, rect, T


def floor(variant, seed):
    """smooth indigo stone with flecks of crystal"""
    rnd = random.Random(seed * 89 + variant * 31)
    g = blank('fl2')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            put(g, x, y, 'fl1' if r < 0.2 else 'fl3' if r < 0.3 else 'fl2')
    for _ in range(1 + variant // 2):               # glints
        x, y = rnd.randint(1, 14), rnd.randint(1, 14)
        put(g, x, y, 'mo1')
        if rnd.random() < 0.4:
            put(g, x, y, 'mo2')
    if variant == 3:                                # a seam
        x, y = rnd.randint(2, 6), 0
        while y < T:
            put(g, x, y, 'fl0')
            put(g, x + 1, y, 'fl4')
            x += rnd.choice((0, 1))
            y += 1
    return g


def shards(g, seed):
    """small crystals growing from the floor"""
    rnd = random.Random(seed)
    for _ in range(2):
        x, y = rnd.randint(2, 12), rnd.randint(5, 13)
        h = rnd.randint(2, 4)
        for i in range(h):
            put(g, x, y - i, 'mo2' if i < h - 1 else 'mo3')
            put(g, x + 1, y - i, 'mo1')
        put(g, x - 1, y, 'fl0')
        put(g, x + 2, y, 'fl0')


def face(seed, cracked=False):
    """violet rock with veins of glowing crystal"""
    rnd = random.Random(seed)
    g = blank('st2')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            put(g, x, y, 'st1' if r < 0.25 else 'st3' if r < 0.42 else 'st2')
    for _ in range(4):                              # strata
        y = rnd.randint(1, 14)
        x = rnd.randint(0, 8)
        for i in range(rnd.randint(4, 8)):
            put(g, x + i, y, 'st4')
            put(g, x + i, y + 1, 'st0')
    x, y = rnd.randint(2, 12), 0                    # a crystal vein
    while y < T and not cracked:
        put(g, x, y, 'mo1')
        if rnd.random() < 0.3:
            put(g, x, y, 'mo2')
        x += rnd.choice((-1, 0, 1))
        x = max(1, min(14, x))
        y += 1
    rect(g, 0, 15, 15, 15, 'st0')
    if cracked:
        x, y = rnd.randint(4, 10), 2
        while y < 15:
            put(g, x, y, 'st0')
            put(g, x + 1, y, 'K')
            x += rnd.choice([-1, 0, 1, 1])
            y += 1
    return g


def cluster_face(seed):
    """a crystal cluster jutting from the wall: the grotto's light"""
    g = face(seed)
    shape = ["....1.....",
             "...121..1.",
             "..12321.21",
             "..12321.21",
             ".1123211..",
             ".1123211..",
             "11233211.1",
             ".1222211..",
             "..11111..."]
    m = {'1': 'mo1', '2': 'mo2', '3': 'mo3'}
    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch != '.':
                put(g, x + 3, y + 4, m[ch])
    put(g, 7, 7, 'W')
    return g


def door(seed):
    g = TL.door(seed)
    base = face(seed + 1)
    for y in range(T):
        for x in (0, 1, 14, 15):
            g[y][x] = base[y][x]
    return g


def column_base(seed):
    """a great crystal column (the grotto's pillars)"""
    g = blank('st0')
    rect(g, 4, 0, 11, 13, 'mo2')
    rect(g, 4, 0, 5, 13, 'mo3')
    rect(g, 10, 0, 11, 13, 'mo1')
    rect(g, 7, 0, 7, 13, 'mo1')
    put(g, 5, 4, 'W')
    rect(g, 2, 13, 13, 15, 'st2')
    rect(g, 2, 13, 13, 13, 'st4')
    return g


def column_top(floor_tile):
    g = [row[:] for row in floor_tile]
    rect(g, 4, 4, 11, 15, 'mo2')                    # the column rises to a point
    rect(g, 5, 2, 10, 3, 'mo2')
    rect(g, 6, 0, 9, 1, 'mo3')
    rect(g, 4, 4, 5, 15, 'mo3')
    rect(g, 10, 4, 11, 15, 'mo1')
    rect(g, 7, 2, 7, 15, 'mo1')
    put(g, 6, 1, 'W')
    return g


def cluster(floor_tile, seed):
    """a free-standing crystal cluster"""
    rnd = random.Random(seed)
    g = [row[:] for row in floor_tile]
    for cx, h in ((4, 8 + rnd.randint(0, 2)), (8, 11), (11, 6 + rnd.randint(0, 2))):
        for i in range(h):
            y = 13 - i
            put(g, cx - 1, y, 'mo1')
            put(g, cx, y, 'mo2' if i < h - 2 else 'mo3')
            put(g, cx + 1, y, 'mo1' if i < h - 1 else 'mo2')
    put(g, 8, 4, 'W')
    rect(g, 2, 14, 13, 14, 'fl0')
    return g


# ---------------------------------------------------------------- abyss and light
def abyss(edge, seed):
    """a drop into a starlit void (Reveal may show a bridge across it)"""
    rnd = random.Random(seed)
    g = blank('K')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            if r < 0.025:
                put(g, x, y, 'pu1')
            elif r < 0.035:
                put(g, x, y, 'mo1')
    if 'top' in edge:
        for y in range(0, 5):
            for x in range(T):
                put(g, x, y, 'st1' if y < 2 else 'st0' if y < 3 else 'K')
        for x in range(T):
            if rnd.random() < 0.3:
                put(g, x, 1, 'mo1')
    if 'left' in edge:
        for y in range(T):
            put(g, 0, y, 'st1')
    if 'right' in edge:
        for y in range(T):
            put(g, 15, y, 'st0')
    if 'bot' in edge:
        for x in range(T):
            put(g, x, 15, 'fl3')
            put(g, x, 14, 'fl1' if x % 3 else 'fl0')
    return g


def light_bridge(edge, seed):
    """a walkway of solid light over the abyss (shown by Reveal)"""
    g = abyss(edge, seed)
    rect(g, 1, 2, 14, 13, 'mo1')
    rect(g, 2, 3, 13, 12, 'mo2')
    for x in range(2, 14, 3):
        rect(g, x, 3, x, 12, 'mo3')
    rect(g, 1, 2, 14, 2, 'W')
    rect(g, 1, 13, 14, 13, 'mo1')
    return g


def mirror(floor_tile, slash):
    """a crystal mirror in a stone frame: '/' or '\\' (bump it to turn it)"""
    g = [row[:] for row in floor_tile]
    rect(g, 2, 12, 13, 14, 'st2')                   # its plinth
    rect(g, 2, 12, 13, 12, 'st4')
    rect(g, 2, 14, 13, 14, 'st0')
    for i in range(12):
        x = 2 + i
        y = (11 - i) if slash else i
        y = max(0, min(11, y))
        for dx in (-1, 0, 1):
            put(g, x + dx, y, 'pu2')
        put(g, x, y, 'mo3')
        if 0 <= y - 1:
            put(g, x, y - 1, 'W' if i % 4 == 0 else 'mo2')
    return g


def emitter(floor_tile):
    """the beam's source: a crystal that blazes with light"""
    g = [row[:] for row in floor_tile]
    rect(g, 3, 11, 12, 14, 'st2')
    rect(g, 3, 11, 12, 11, 'st4')
    rect(g, 6, 2, 9, 10, 'mo2')
    rect(g, 6, 2, 6, 10, 'mo3')
    rect(g, 7, 0, 8, 1, 'mo3')
    rect(g, 7, 4, 8, 7, 'W')
    for (x, y) in ((4, 4), (11, 4), (3, 7), (12, 7), (5, 1), (10, 1)):
        put(g, x, y, 'mo3')
    return g


def receptor(floor_tile, lit):
    """the beam's goal: a ring of crystal on a pedestal; lit, it opens the way"""
    g = [row[:] for row in floor_tile]
    rect(g, 3, 11, 12, 14, 'st2')
    rect(g, 3, 11, 12, 11, 'st4')
    ring = 'mo3' if lit else 'pu1'
    core = 'W' if lit else 'K'
    rect(g, 4, 2, 11, 10, ring)
    rect(g, 5, 3, 10, 9, 'mo2' if lit else 'st0')
    rect(g, 6, 4, 9, 8, core)
    if lit:
        for (x, y) in ((2, 3), (13, 3), (2, 9), (13, 9), (7, 0), (8, 0)):
            put(g, x, y, 'mo3')
    return g


def beam(floor_tile, horiz, vert):
    """the light beam crossing the floor"""
    g = [row[:] for row in floor_tile]
    if horiz:
        rect(g, 0, 6, 15, 9, 'mo1')
        rect(g, 0, 7, 15, 8, 'mo3')
        for x in range(0, 16, 4):
            put(g, x, 7, 'W')
    if vert:
        rect(g, 6, 0, 9, 15, 'mo1')
        rect(g, 7, 0, 8, 15, 'mo3')
        for y in range(2, 16, 4):
            put(g, 7, y, 'W')
    return g
