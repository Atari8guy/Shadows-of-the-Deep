"""Sunken Ruins tile art (16x16, palette indices): the drowned city.

Masonry is the crypt's craft in the ruins' colours (the level palette makes the
stone slate-blue and the moss sea-green), plus big worn slabs, water-stained
walls, still water, rushing channels, bridges, ice, levers and statues.
"""
import random
import tiles as TL
from tiles import blank, put, rect, T
from palette import idx


# ---------------------------------------------------------------- floor / walls
def floor(variant, seed):
    """large worn slabs (two per tile), damp"""
    rnd = random.Random(seed * 131 + variant * 17)
    g = blank()
    layouts = [[(0, 0, 15, 7), (0, 8, 15, 15)], [(0, 0, 7, 15), (8, 0, 15, 15)],
               [(0, 0, 11, 9), (12, 0, 15, 9), (0, 10, 15, 15)], [(0, 0, 15, 15)]]
    for (x0, y0, x1, y1) in layouts[variant % 4]:
        base = rnd.choice(['fl2', 'fl2', 'fl3', 'fl1'])
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                r = rnd.random()
                put(g, x, y, 'fl1' if r < 0.12 else 'fl4' if r < 0.17 else base)
        for x in range(x0, x1 + 1):
            put(g, x, y0, 'fl4')
            put(g, x, y1, 'fl0')
        for y in range(y0, y1 + 1):
            put(g, x0, y, 'fl3' if g[y][x0] != idx('fl0') else 'fl0')
            put(g, x1, y, 'fl0')
    return g


def algae(g, seed, amount=0.5):
    """sea-green growth creeping along the slab seams"""
    rnd = random.Random(seed)
    for y in range(T):
        for x in range(T):
            c = g[y][x]
            if c in (idx('fl0'), idx('fl1')) and rnd.random() < amount:
                put(g, x, y, 'mo2' if rnd.random() < 0.6 else 'mo1')
                if rnd.random() < 0.3:
                    put(g, x, y - 1, 'mo3')


def puddle(g, seed):
    """a shallow pool of standing water on the slabs"""
    rnd = random.Random(seed)
    cx, cy = rnd.randint(5, 10), rnd.randint(5, 10)
    rx, ry = rnd.uniform(3, 5.5), rnd.uniform(2, 3.5)
    for y in range(T):
        for x in range(T):
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            if d < 1:
                put(g, x, y, 'wa3' if d > 0.6 else 'wa2')
    put(g, cx - 1, cy - 1, 'wa5')
    put(g, cx, cy - 1, 'wa4')


def face(seed, cracked=False):
    """water-stained wall: big ashlar blocks, a tide line, algae at the foot"""
    rnd = random.Random(seed)
    g = blank('st0')
    for course, (y0, y1) in enumerate(((0, 4), (5, 9), (10, 15))):
        off = (course * 5) % 8
        for bx in range(-1, 3):
            x0 = bx * 9 + off
            shade = rnd.choice(['st3', 'st3', 'st2', 'st4'])
            for y in range(y0 + 1, y1 + 1):
                for x in range(x0 + 1, x0 + 9):
                    if 0 <= x < T:
                        r = rnd.random()
                        put(g, x, y, 'st2' if r < 0.1 else 'st4' if r < 0.15 else shade)
            for x in range(x0 + 1, x0 + 9):
                if 0 <= x < T:
                    put(g, x, y0 + 1, 'st5' if shade == 'st4' else 'st4')
    tide = 9 + rnd.randint(0, 1)
    for x in range(T):                              # tide line: darker below
        for y in range(tide, T):
            c = g[y][x]
            dark = {idx('st4'): 'st3', idx('st5'): 'st3', idx('st3'): 'st2', idx('st2'): 'st1'}
            if c in dark:
                put(g, x, y, dark[c])
        put(g, x, tide, 'mo1' if rnd.random() < 0.5 else 'st1')
    for x in range(T):                              # algae at the foot, drips
        h = rnd.choice([1, 1, 2, 3])
        for y in range(T - h, T):
            put(g, x, y, 'mo2' if y < 15 else 'mo1')
        if rnd.random() < 0.15:
            for y in range(tide - 3, tide):
                put(g, x, y, 'st1')
    if cracked:
        x, y = rnd.randint(4, 10), 1
        while y < 15:
            put(g, x, y, 'st0')
            x += rnd.choice([-1, 0, 1, 1])
            y += 1
    return g


def weed_face(seed, mode):
    """hanging weed instead of cobwebs"""
    g = face(seed)
    rnd = random.Random(seed + 9)
    xs = range(0, 8) if mode == 'left' else range(8, 16) if mode == 'right' else range(T)
    for x in xs:
        if rnd.random() < 0.55:
            ln = rnd.randint(2, 8)
            for y in range(0, ln):
                put(g, x, y, 'mo3' if y < ln - 1 else 'mo2')
    return g


def lamp_face(seed):
    """a lantern of pale sea-glass in a wall niche (the ruins' torch)"""
    g = face(seed)
    rect(g, 5, 2, 10, 10, 'st0')
    rect(g, 6, 3, 9, 9, 'wa1')
    flame = ["..33..", ".3213.", ".3113.", "..33.."]
    for fy, row in enumerate(flame):
        for fx, ch in enumerate(row):
            if ch != '.':
                put(g, 5 + fx, 4 + fy, {'1': 'sg3', '2': 'sg2', '3': 'sg1'}[ch])
    rect(g, 4, 11, 11, 11, 'st5')
    return g


def door(seed):
    g = TL.door(seed)
    base = face(seed)
    for y in range(T):                              # keep the stained stone round it
        for x in (0, 1, 14, 15):
            g[y][x] = base[y][x]
    return g


# ---------------------------------------------------------------- water
def _ripples(g, rnd, light, dark, n=5):
    for _ in range(n):
        x, y = rnd.randint(0, 12), rnd.randint(2, 14)
        ln = rnd.randint(2, 4)
        for i in range(ln):
            put(g, x + i, y, light)
        put(g, x + ln, y, dark)


def _lip(g, edge, deep):
    """the bank's edge where it meets the water: shadow under it, a wet sheen"""
    if 'top' in edge:
        for x in range(T):
            put(g, x, 0, 'wa0')
            put(g, x, 1, 'wa0' if x % 5 else 'wa1')
            put(g, x, 2, deep)
    if 'left' in edge:
        for y in range(T):
            put(g, 0, y, 'wa0')
            put(g, 1, y, 'wa1')
    if 'right' in edge:
        for y in range(T):
            put(g, 15, y, 'wa1')
    if 'bot' in edge:
        for x in range(T):
            put(g, x, 15, 'wa4')
            put(g, x, 14, 'wa3' if x % 3 else 'wa4')


def water(edge, seed):
    """still, deep water (Frost freezes it, blocks sink into it)"""
    rnd = random.Random(seed)
    g = blank('wa2')
    for y in range(T):
        for x in range(T):
            if rnd.random() < 0.18:
                put(g, x, y, 'wa1')
    _ripples(g, rnd, 'wa3', 'wa1', 4)
    if rnd.random() < 0.5:
        put(g, rnd.randint(2, 13), rnd.randint(3, 13), 'wa5')
    _lip(g, edge, 'wa1')
    return g


def rapids(edge, seed, vertical=False):
    """rushing water in a channel: too fast to freeze or fill"""
    rnd = random.Random(seed + 77)
    g = blank('wa3')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            if r < 0.25:
                put(g, x, y, 'wa2')
            elif r < 0.33:
                put(g, x, y, 'wa4')
    for _ in range(6):                              # foam streaks along the flow
        x, y = rnd.randint(0, 15), rnd.randint(0, 15)
        ln = rnd.randint(3, 6)
        for i in range(ln):
            if vertical:
                put(g, x + (1 if i > ln // 2 else 0), (y + i) % T, 'wa6' if i == 0 else 'wa5')
            else:
                put(g, (x + i) % T, y + (1 if i > ln // 2 else 0), 'wa6' if i == 0 else 'wa5')
    _lip(g, edge, 'wa2')
    return g


def planks(g, dark=False, vertical=False):
    """a timber deck laid over whatever is in g"""
    cols = ['wd1', 'wd2', 'wd2', 'wd3'] if not dark else ['wd0', 'wd1', 'wd1', 'wd2']
    for i in range(4):
        c = cols[i % 4]
        for j in range(T):
            for k in range(1, 4):
                if vertical:
                    put(g, 1 + i * 4 + k - 1, j, c)
                else:
                    put(g, j, i * 4 + k - 1, c)
        for j in range(T):
            if vertical:
                put(g, i * 4, j, 'wd0')
            else:
                put(g, j, i * 4 + 3, 'wd0')
    for j in (2, 13):                               # iron nails
        for i in range(4):
            if vertical:
                put(g, i * 4 + 2, j, 'ir3')
            else:
                put(g, j, i * 4 + 1, 'ir3')
    return g


def bridge(under, vertical=False):
    """a fixed timber bridge"""
    return planks([row[:] for row in under], vertical=vertical)


def drawbridge(under, lowered, vertical=False):
    """lowered: a dark timber deck with iron straps; raised: the channel, with
    the hinge posts showing where the bridge will land"""
    g = [row[:] for row in under]
    if lowered:
        planks(g, dark=True, vertical=vertical)
        for j in range(T):
            if vertical:
                put(g, 0, j, 'ir1')
                put(g, 15, j, 'ir1')
            else:
                put(g, j, 0, 'ir1')
                put(g, j, 15, 'ir1')
        return g
    for (x, y) in ((1, 1), (14, 1), (1, 14), (14, 14)):     # chain posts in the water
        rect(g, x - 1, y - 1, x, y, 'ir1')
        put(g, x - 1, y - 1, 'ir3')
    return g


def sunk_block():
    """a stone block sunk into the water: its top is a stepping stone"""
    g = water('', 5)
    rect(g, 2, 2, 13, 13, 'st3')
    rect(g, 2, 2, 13, 2, 'st5')
    rect(g, 2, 3, 13, 3, 'st4')
    rect(g, 2, 2, 2, 13, 'st4')
    rect(g, 13, 2, 13, 13, 'st2')
    rect(g, 2, 13, 13, 13, 'st1')
    for x in range(1, 15):                          # water lapping round it
        put(g, x, 14, 'wa4' if x % 2 else 'wa5')
    for (x, y) in ((5, 6), (6, 6), (9, 9), (10, 9), (4, 10)):
        put(g, x, y, 'mo2')
    return g


def ice(cracked):
    """Frost's ice on still water"""
    rnd = random.Random(3 if not cracked else 4)
    g = blank('ic2')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            if r < 0.2:
                put(g, x, y, 'ic3')
            elif r < 0.3:
                put(g, x, y, 'ic1')
    for x in range(T):
        put(g, x, 0, 'ic3')
        put(g, x, 15, 'ic1')
    for (x, y) in ((3, 4), (4, 4), (5, 5), (10, 10), (11, 10)):
        put(g, x, y, 'W')
    if cracked:                                     # about to give way
        rnd = random.Random(11)
        for _ in range(3):
            x, y = rnd.randint(2, 13), 0
            while y < T:
                put(g, x, y, 'wa2')
                x += rnd.choice([-1, 0, 1])
                y += 1
    return g


# ---------------------------------------------------------------- objects
def lever(floor_tile, pulled):
    """a stone post with an iron lever: walk into it to pull"""
    g = [row[:] for row in floor_tile]
    rect(g, 4, 9, 11, 15, 'st2')
    rect(g, 4, 9, 11, 9, 'st5')
    rect(g, 4, 10, 4, 15, 'st4')
    rect(g, 11, 10, 11, 15, 'st1')
    rect(g, 6, 11, 9, 12, 'st0')                    # the slot
    if pulled:                                      # handle down to the right
        pts = [(8, 11), (9, 10), (10, 9), (11, 8), (12, 7), (13, 6)]
        knob = (13, 5)
    else:                                           # handle up to the left
        pts = [(7, 11), (7, 10), (6, 9), (6, 8), (5, 7), (5, 6), (4, 5), (4, 4)]
        knob = (4, 3)
    for (x, y) in pts:
        put(g, x, y, 'ir2')
        put(g, x + 1, y, 'ir1')
    rect(g, knob[0] - 1, knob[1] - 1, knob[0], knob[1], 'hp3' if not pulled else 'he2')
    put(g, knob[0] - 1, knob[1] - 1, 'hp4' if not pulled else 'W')
    return g


def statue(floor_tile, seed):
    """the stump of a drowned king's statue"""
    g = [row[:] for row in floor_tile]
    rect(g, 2, 9, 13, 15, 'st2')
    rect(g, 2, 9, 13, 9, 'st4')
    rect(g, 3, 1, 12, 9, 'st3')
    shades = ['st2', 'st3', 'st4', 'st5', 'st5', 'st4', 'st4', 'st3', 'st3', 'st2']
    for y in range(2, 9):
        for i, c in enumerate(shades):
            put(g, 3 + i, y, c)
    rnd = random.Random(seed)
    for x in range(3, 13):                          # broken top
        for y in range(1, 1 + rnd.randint(0, 3)):
            put(g, x, y, floor_tile[y][x])
    for (x, y) in ((4, 6), (5, 7), (9, 4), (10, 8)):
        put(g, x, y, 'mo2')
    rect(g, 2, 15, 13, 15, 'st0')
    return g


def weed(floor_tile, seed):
    """a tangle of beached weed"""
    g = [row[:] for row in floor_tile]
    rnd = random.Random(seed)
    for _ in range(20):
        x, y = rnd.randint(2, 13), rnd.randint(3, 13)
        put(g, x, y, rnd.choice(['mo2', 'mo3', 'mo1']))
        put(g, x + 1, y + 1, 'mo1')
    return g
