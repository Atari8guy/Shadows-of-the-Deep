"""Burning Depths tile art (16x16, palette indices): black basalt, ash floors,
rivers of lava.  The level palette makes 'st' near-black stone, 'fl' grey ash
and 'mo' the orange of embers.  'fa' and 'go' (fire and gold) are global."""
import random
import tiles as TL
from tiles import blank, put, rect, T


def floor(variant, seed):
    """ash and cinders over black stone, with a few embers"""
    rnd = random.Random(seed * 71 + variant * 13)
    g = blank('fl1')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            put(g, x, y, 'fl0' if r < 0.22 else 'fl2' if r < 0.38 else 'fl1')
    for _ in range(variant // 2 + 1):
        x, y = rnd.randint(1, 14), rnd.randint(1, 14)
        put(g, x, y, 'mo1')
    if variant == 3:                                # a glowing crack
        x, y = rnd.randint(3, 10), 0
        while y < T:
            put(g, x, y, 'mo1')
            if rnd.random() < 0.3:
                put(g, x, y, 'mo2')
            x += rnd.choice((-1, 0, 1, 1))
            x = max(1, min(14, x))
            y += 1
    return g


def cinders(g, seed):
    """scattered glowing cinders (the levels' 'moss')"""
    rnd = random.Random(seed)
    for _ in range(6):
        x, y = rnd.randint(1, 14), rnd.randint(1, 14)
        put(g, x, y, rnd.choice(('mo1', 'mo1', 'mo2', 'mo3')))


def face(seed, cracked=False):
    """black basalt, columnar, with seams of fire"""
    rnd = random.Random(seed)
    g = blank('st1')
    for x0 in range(0, 16, 4):                      # basalt columns
        for y in range(T):
            put(g, x0, y, 'st0')
            put(g, x0 + 1, y, 'st2' if rnd.random() < 0.7 else 'st3')
    for y in range(T):
        for x in range(T):
            if rnd.random() < 0.12:
                put(g, x, y, 'st2')
    if not cracked:
        x, y = rnd.randint(2, 12), 2
        while y < 14:
            put(g, x, y, 'mo1')
            x += rnd.choice((-1, 0, 1))
            x = max(1, min(14, x))
            y += 1
    rect(g, 0, 15, 15, 15, 'st0')
    if cracked:
        x, y = rnd.randint(4, 10), 2
        while y < 15:
            put(g, x, y, 'K')
            put(g, x + 1, y, 'st0')
            x += rnd.choice([-1, 0, 1, 1])
            y += 1
    return g


def fissure_face(seed):
    """a fissure of molten rock in the wall: the depths' light"""
    g = face(seed)
    x = 7
    for y in range(2, 15):
        w = 1 if y < 4 or y > 12 else 2
        rect(g, x - w, y, x + w, y, 'mo2')
        put(g, x, y, 'fa2')
        if 5 < y < 11:
            put(g, x, y, 'fa1')
        x += (0, 1, 0, -1)[y % 4]
    return g


def door(seed):
    g = TL.door(seed)
    base = face(seed + 1)
    for y in range(T):
        for x in (0, 1, 14, 15):
            g[y][x] = base[y][x]
    return g


def obsidian_base(seed):
    """an obsidian pillar, glossy black catching the glow"""
    g = blank('st0')
    rect(g, 2, 0, 13, 13, 'K')
    rect(g, 3, 0, 12, 13, 'st1')
    rect(g, 4, 0, 5, 13, 'st3')
    rect(g, 10, 0, 10, 13, 'mo1')
    put(g, 4, 3, 'st5')
    rect(g, 1, 13, 14, 15, 'st2')
    rect(g, 1, 13, 14, 13, 'st3')
    return g


def obsidian_top(floor_tile):
    g = [row[:] for row in floor_tile]
    rect(g, 2, 3, 13, 15, 'K')
    rect(g, 3, 4, 12, 15, 'st1')
    rect(g, 4, 4, 5, 15, 'st3')
    rect(g, 10, 4, 10, 15, 'mo1')
    rect(g, 3, 2, 12, 3, 'st2')                     # a jagged, broken top
    for x in (3, 6, 9, 12):
        put(g, x, 1, 'st2')
    return g


def boulder(floor_tile, seed):
    """black volcanic rock (statues and rubble)"""
    rnd = random.Random(seed)
    g = [row[:] for row in floor_tile]
    rect(g, 2, 5, 13, 14, 'K')
    rect(g, 3, 4, 12, 13, 'st1')
    rect(g, 4, 4, 8, 7, 'st3')
    for _ in range(5):
        put(g, rnd.randint(4, 11), rnd.randint(6, 12), 'st0')
    put(g, rnd.randint(5, 10), 12, 'mo1')
    rect(g, 3, 14, 12, 14, 'fl0')
    return g


# ---------------------------------------------------------------- lava
def lava(edge, seed):
    """molten rock: bright, with drifting crust"""
    rnd = random.Random(seed * 5 + 1)
    g = blank('fa3')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            if r < 0.28:
                put(g, x, y, 'fa2')
            elif r < 0.34:
                put(g, x, y, 'fa1')
    for _ in range(3):                              # crust plates
        x, y = rnd.randint(0, 12), rnd.randint(0, 13)
        rect(g, x, y, x + rnd.randint(1, 3), y + 1, 'r')
        put(g, x, y, 'd')
    if 'top' in edge:                               # the rock lip it lies under
        for x in range(T):
            put(g, x, 0, 'st0')
            put(g, x, 1, 'st1')
            put(g, x, 2, 'd' if x % 3 else 'r')
    if 'left' in edge:
        for y in range(T):
            put(g, 0, y, 'st0')
    if 'right' in edge:
        for y in range(T):
            put(g, 15, y, 'st0')
    if 'bot' in edge:
        for x in range(T):
            put(g, x, 15, 'fl0')
    return g


def lavafall(edge, seed, flow):
    """fast-flowing lava: streaked, too quick to cool"""
    g = lava(edge, seed)
    rnd = random.Random(seed + 40)
    for _ in range(6):
        x, y = rnd.randint(0, 15), rnd.randint(0, 11)
        for i in range(4):
            if flow in (0, 1):                      # streaks along the flow
                put(g, x, y + i, 'fa1')
            else:
                put(g, min(15, x + i), y, 'fa1')
    return g


def crust(cracked):
    """Frost's work: the lava cooled over to black rock (for a while).  It
    still glows at its rim and through its seams, so it reads as lava with a
    lid on it; cracked, the seams blaze just before it melts back"""
    rnd = random.Random(7)
    g = blank('st1')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            if r < 0.25:
                put(g, x, y, 'st0')
            elif r < 0.37:
                put(g, x, y, 'st2')
    for i in range(T):                              # the glowing rim
        for (x, y) in ((i, 0), (i, 15), (0, i), (15, i)):
            put(g, x, y, 'fa3' if (i + x) % 3 else 'r')
    seam = 'fa2' if cracked else 'r'
    rnd = random.Random(16)
    for _ in range(3 if cracked else 2):            # seams of fire through it
        x, y = rnd.randint(3, 12), 1
        while y < 15:
            put(g, x, y, seam)
            if cracked and rnd.random() < 0.3:
                put(g, x, y, 'fa1')
            x += rnd.choice([-1, 0, 1])
            x = max(1, min(14, x))
            y += 1
    for (x, y) in ((4, 4), (11, 9), (7, 12)):
        put(g, x, y, 'ic2')                         # a little rime from the frost
    return g


def sunk_block():
    """a block pushed into the lava: a cooled stone step"""
    g = lava('', 9)
    rect(g, 1, 1, 14, 14, 'st0')
    rect(g, 2, 2, 13, 13, 'st2')
    rect(g, 2, 2, 13, 3, 'st3')
    for x in (4, 9, 12):
        put(g, x, 8, 'r')
    return g


def crumble(lava_tile, seed, cracked=False):
    """a slab of stone over the lava: it holds you once"""
    rnd = random.Random(seed)
    g = [row[:] for row in lava_tile]
    rect(g, 1, 2, 14, 13, 'K')
    rect(g, 2, 2, 13, 12, 'st3')
    rect(g, 2, 2, 13, 3, 'st4')
    rect(g, 2, 12, 13, 12, 'st1')
    for _ in range(3 if not cracked else 7):
        x, y = rnd.randint(3, 12), 4
        while y < 12:
            put(g, x, y, 'st0' if not cracked else 'fa3')
            x += rnd.choice((-1, 0, 1))
            x = max(3, min(12, x))
            y += 1
    return g


def magma(seed):
    """the floor turned molten (a lava tide): it burns as you cross"""
    rnd = random.Random(seed + 60)
    g = blank('r')
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            if r < 0.3:
                put(g, x, y, 'fa3')
            elif r < 0.38:
                put(g, x, y, 'fa2')
            elif r < 0.5:
                put(g, x, y, 'd')
    for (x, y) in ((4, 5), (11, 10), (8, 2)):       # bubbles
        put(g, x, y, 'fa1')
    return g
