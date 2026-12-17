"""Fungal Caverns tile art (16x16).  Same palette slots as the crypt (st* rock,
fl* earth) - the level's PALETTE turns them into damp cave colours - plus the
shared colours for mushrooms (hp* caps, bn* stems) and glowing fungus (sg*, which
the engine pulses every frame like the shrine crystals)."""
import random
from palette import idx
from tiles import T, blank, put, rect


def _noise_fill(g, rnd, shades, weights):
    for y in range(T):
        for x in range(T):
            put(g, x, y, rnd.choices(shades, weights)[0])


# ---------------------------------------------------------------- floor
def floor(variant, seed):
    """packed earth with pebbles and darker damp patches"""
    rnd = random.Random(seed * 7919 + variant * 37 + 5)
    g = blank()
    _noise_fill(g, rnd, ['fl1', 'fl2', 'fl2', 'fl3'], [3, 5, 3, 2])
    # damp patch
    cx, cy = rnd.randint(2, 13), rnd.randint(2, 13)
    for y in range(T):
        for x in range(T):
            if (x - cx) ** 2 + ((y - cy) * 1.4) ** 2 < 10 + variant * 4 and rnd.random() < 0.8:
                put(g, x, y, 'fl1')
    # pebbles: lit top-left, dark under
    for _ in range(3 + variant % 3):
        x, y = rnd.randint(1, 13), rnd.randint(1, 13)
        put(g, x, y, 'fl4')
        put(g, x + 1, y, 'fl3')
        put(g, x, y + 1, 'fl0')
        put(g, x + 1, y + 1, 'fl0')
        if rnd.random() < 0.4:
            put(g, x + 1, y, 'fl5')
    return g


def pebbles(g, seed):
    rnd = random.Random(seed + 7)
    for _ in range(6):
        x, y = rnd.randint(0, 14), rnd.randint(0, 14)
        put(g, x, y, 'fl4')
        put(g, x, y + 1, 'fl0')


def fungus_patch(g, seed):
    """small glowing caps scattered on the floor (the 'm' tiles)"""
    rnd = random.Random(seed + 99)
    for _ in range(4):
        x, y = rnd.randint(1, 13), rnd.randint(2, 13)
        put(g, x, y, 'sg1')
        put(g, x + 1, y, 'sg2')
        put(g, x, y + 1, 'mo1')
        if rnd.random() < 0.5:
            put(g, x + 1, y - 1, 'sg3')
    for _ in range(10):
        put(g, rnd.randint(0, 15), rnd.randint(0, 15), rnd.choice(['mo1', 'mo2']))


# ---------------------------------------------------------------- rock
def rock_top(n, e, s, w, seed):
    """solid rock seen from above: lumpy, darker in the middle"""
    rnd = random.Random(seed + 11)
    g = blank()
    _noise_fill(g, rnd, ['st2', 'st3', 'st3', 'st4'], [2, 5, 3, 1])
    for _ in range(3):
        cx, cy, r = rnd.randint(2, 13), rnd.randint(2, 13), rnd.randint(2, 4)
        for y in range(T):
            for x in range(T):
                d = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
                if d < r:
                    put(g, x, y, 'st4' if (x - cx) + (y - cy) < 0 else 'st3')
                elif d < r + 0.8:
                    put(g, x, y, 'st1')
    if n:
        for x in range(T):
            put(g, x, 0, 'st5' if rnd.random() < 0.7 else 'st4')
            put(g, x, 1, 'st3')
    if w:
        for y in range(T):
            put(g, 0, y, 'st5' if rnd.random() < 0.7 else 'st4')
    if e:
        for y in range(T):
            put(g, 15, y, 'st0')
    if s:
        for x in range(T):
            put(g, x, 15, 'st3')
            put(g, x, 14, 'st2' if rnd.random() < 0.6 else 'st1')
    return g


def rock_face(seed, cracked=False):
    """the visible face of a cave wall: rounded boulders, dark seams"""
    rnd = random.Random(seed + 23)
    g = blank('st0')
    boulders = []
    y = 0
    while y < T:
        h = rnd.randint(5, 8)
        x = -rnd.randint(0, 5)
        while x < T:
            w = rnd.randint(6, 10)
            boulders.append((x, y, w, h))
            x += w + 1
        y += h + 1
    for (bx, by, bw, bh) in boulders:
        cx, cy = bx + bw / 2.0, by + bh / 2.0
        for yy in range(by, by + bh):
            for xx in range(bx, bx + bw):
                dx, dy = (xx - cx) / (bw / 2.0), (yy - cy) / (bh / 2.0)
                d = dx * dx + dy * dy
                if d < 1.0:
                    lit = -dx - dy
                    c = 'st5' if lit > 0.9 else 'st4' if lit > 0.2 else 'st3' if lit > -0.5 else 'st2'
                    if rnd.random() < 0.08:
                        c = 'st3'
                    put(g, xx, yy, c)
    for x in range(T):                        # ground contact shadow
        put(g, x, 15, 'st0')
        if g[14][x] in (idx('st4'), idx('st5')):
            put(g, x, 14, 'st3')
    if cracked:
        x, yy = rnd.randint(5, 10), 1
        while yy < 15:
            put(g, x, yy, 'st0')
            put(g, x + 1, yy, 'st1')
            x += rnd.choice([-1, 0, 1])
            yy += 1
    return g


def glow_face(seed):
    """rock face with a cluster of glowing fungus (replaces the crypt torch)"""
    g = rock_face(seed)
    for y in range(T):                        # cold light on the rock around it
        for x in range(T):
            d = ((x - 8) ** 2 + (y - 8) ** 2) ** 0.5
            if d < 7 and g[y][x] in (idx('st4'), idx('st5')):
                put(g, x, y, 'ic1' if d > 4 else 'sg1')
    caps = [(5, 6, 3), (10, 5, 2), (8, 10, 3), (12, 10, 2), (4, 11, 2)]
    for (cx, cy, r) in caps:
        put(g, cx, cy + r, 'mo2')             # stalk
        put(g, cx, cy + r - 1, 'mo3')
        for x in range(cx - r, cx + r + 1):
            put(g, x, cy, 'sg2')
        for x in range(cx - r + 1, cx + r):
            put(g, x, cy - 1, 'sg3')
        put(g, cx - r, cy + 1, 'sg1')
        put(g, cx + r, cy + 1, 'sg1')
    return g


def roots_face(seed, mode='top'):
    """rock face with roots hanging from the ceiling (replaces cobwebs)"""
    g = rock_face(seed)
    rnd = random.Random(seed + 5)
    xs = [1, 4, 7, 10, 13] if mode == 'top' else ([1, 3, 5] if mode == 'left' else [10, 12, 14])
    for x0 in xs:
        x, length = x0, rnd.randint(6, 13)
        for y in range(length):
            put(g, x, y, 'wd1')
            if y % 3 == 0:
                put(g, x + 1, y, 'wd2')
            if rnd.random() < 0.25:
                x += rnd.choice([-1, 1])
        put(g, x, length, 'wd0')
    return g


def secret(state):
    """0: rock with a fine crack; 1: revealed (glow in the crack); 2: broken through"""
    if state == 0:
        return rock_face(808, cracked=True)
    if state == 1:
        g = rock_face(808, cracked=True)
        for (x, y) in ((6, 4), (9, 7), (7, 11), (10, 13)):
            put(g, x, y, 'sg1')
        return g
    g = rock_face(808)
    for y in range(3, 16):
        for x in range(4, 12):
            put(g, x, y, 'fl0' if y < 6 else 'fl1')
    for (x, y) in ((3, 15), (4, 14), (11, 15), (12, 14), (5, 15)):
        put(g, x, y, 'st3')
    return g


# ---------------------------------------------------------------- objects
def mushroom(floor_tile, seed):
    """a tall red-capped mushroom (solid, replaces the crypt urn)"""
    g = [row[:] for row in floor_tile]
    shape = [
        "....KKKKKKK.....",
        "..KKrRRXRRrKK...",
        ".KrRRXXRRRRRrK..",
        "KrRRXRRRWRRRRrK.",
        "KrRWRRRRRRRWRrK.",
        "KddrrrrrrrrrddK.",
        ".KKKKbbbbKKKKK..",
        ".....KbbbbK.....",
        ".....KbBbbK.....",
        ".....KbBbbK.....",
        ".....KbBbbK.....",
        "....KbbBbbbK....",
        "...KKKKKKKKKK...",
    ]
    m = {'K': 'fl0', 'r': 'hp2', 'R': 'hp3', 'X': 'hp4', 'W': 'bn3', 'd': 'hp1',
         'b': 'bn2', 'B': 'bn3'}
    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch != '.':
                put(g, x, y + 2, m[ch])
    return g


def boulder(floor_tile, seed):
    """a single rounded boulder (solid, replaces rubble)"""
    g = [row[:] for row in floor_tile]
    rnd = random.Random(seed)
    cx, cy = 7.5, 8.5
    for y in range(T):
        for x in range(T):
            dx, dy = (x - cx) / 7.0, (y - cy) / 6.0
            d = dx * dx + dy * dy
            if d < 1.0:
                lit = -dx - dy
                c = 'st5' if lit > 0.8 else 'st4' if lit > 0.1 else 'st3' if lit > -0.6 else 'st2'
                if rnd.random() < 0.1:
                    c = 'st3'
                put(g, x, y, c)
            elif d < 1.2:
                put(g, x, y, 'st0')
    for x in range(3, 13):
        put(g, x, 15, 'fl0')
    return g
