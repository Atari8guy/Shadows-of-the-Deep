"""Procedural Forgotten Crypt tile art (16x16, palette indices).

Tiles are built on demand from a key tuple and de-duplicated by the map
compiler, so new combinations (floor variant + shadow + object) cost nothing
to author.
"""
import random
from palette import idx

T = 16


def blank(c=0):
    if isinstance(c, str):
        c = idx(c)
    return [[c] * T for _ in range(T)]


def put(g, x, y, name):
    if 0 <= x < T and 0 <= y < T:
        g[y][x] = idx(name) if isinstance(name, str) else name


def rect(g, x0, y0, x1, y1, name):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            put(g, x, y, name)


# ---------------------------------------------------------------- floor
FLOOR_SHADES = ['fl1', 'fl2', 'fl3', 'fl4']


def floor(variant, seed):
    rnd = random.Random(seed * 7919 + variant * 31)
    g = blank()
    # flagstone layout: variant picks a slab arrangement
    layouts = [
        [(0, 0, 7, 7), (8, 0, 15, 7), (0, 8, 9, 15), (10, 8, 15, 15)],
        [(0, 0, 10, 6), (11, 0, 15, 6), (0, 7, 5, 15), (6, 7, 15, 15)],
        [(0, 0, 5, 9), (6, 0, 15, 9), (0, 10, 15, 15)],
        [(0, 0, 15, 7), (0, 8, 7, 15), (8, 8, 15, 15)],
    ]
    slabs = layouts[variant % 4]
    for (x0, y0, x1, y1) in slabs:
        base = rnd.choice([1, 2, 2, 3])
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                c = base
                r = rnd.random()
                if r < 0.10:
                    c = max(1, base - 1)
                elif r < 0.16:
                    c = min(4, base + 1)
                put(g, x, y, FLOOR_SHADES[c - 1] if c > 0 else 'fl0')
        # bevel: lit top/left, dark bottom/right, mortar gap
        for x in range(x0, x1 + 1):
            put(g, x, y0, 'fl4' if base >= 2 else 'fl3')
            put(g, x, y1, 'fl0')
        for y in range(y0, y1 + 1):
            put(g, x0, y, 'fl3' if base >= 2 else 'fl2')
            put(g, x1, y, 'fl0')
        put(g, x0, y0, 'fl5')
    return g


def crack(g, seed):
    rnd = random.Random(seed)
    x, y = rnd.randint(3, 12), rnd.randint(2, 5)
    for _ in range(9):
        put(g, x, y, 'fl0')
        put(g, x + 1, y, 'fl2')
        x += rnd.choice([-1, 0, 1])
        y += 1
        if y > 14:
            break


def moss(g, seed, amount=0.45):
    rnd = random.Random(seed + 99)
    cx, cy = rnd.randint(4, 11), rnd.randint(4, 11)
    for y in range(T):
        for x in range(T):
            d = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
            p = amount * max(0, 1 - d / 9.0) * 1.8
            if rnd.random() < p:
                put(g, x, y, rnd.choice(['mo1', 'mo2', 'mo2', 'mo3']))


def shadow(g, kind):
    """Darken floor under walls: 'top' (wall face to the north), 'left'."""
    dark = {idx('fl5'): 'fl3', idx('fl4'): 'fl2', idx('fl3'): 'fl1', idx('fl2'): 'fl1',
            idx('fl1'): 'fl0', idx('mo3'): 'mo2', idx('mo2'): 'mo1', idx('mo1'): 'fl0'}

    def dim(x, y, twice):
        c = g[y][x]
        if c in dark:
            v = dark[c]
            if twice and idx(v) in dark:
                v = dark[idx(v)]
            put(g, x, y, v)
    if 'top' in kind:
        for x in range(T):
            dim(x, 0, True)
            dim(x, 1, True)
            dim(x, 2, False)
            if x % 2 == 0:
                dim(x, 3, False)
    if 'left' in kind:
        for y in range(T):
            dim(0, y, True)
            dim(1, y, False)
            if y % 2 == 0:
                dim(2, y, False)


# ---------------------------------------------------------------- walls
def wall_top(n, e, s, w, seed):
    """Wall seen from above. n/e/s/w True when that neighbour is open floor."""
    rnd = random.Random(seed)
    g = blank()
    for y in range(T):
        for x in range(T):
            r = rnd.random()
            put(g, x, y, 'st1' if r < 0.55 else ('st2' if r < 0.9 else 'st0'))
    # faint block seams on the top surface
    for x in range(T):
        if rnd.random() < 0.7:
            put(g, x, 7, 'st0')
    for y in range(0, 7):
        put(g, 9, y, 'st0')
    for y in range(8, 16):
        put(g, 4, y, 'st0')
    # rims where the wall meets open floor (light from top-left)
    if n:
        for x in range(T):
            put(g, x, 0, 'st4')
            put(g, x, 1, 'st3')
    if w:
        for y in range(T):
            put(g, 0, y, 'st4')
            put(g, 1, y, 'st3')
    if e:
        for y in range(T):
            put(g, 15, y, 'st0')
            put(g, 14, y, 'st2')
    if s:
        # the face tile below carries the edge; draw a crisp lip
        for x in range(T):
            put(g, x, 15, 'st3')
            put(g, x, 14, 'st2')
    return g


def bricks(seed, cracked=False):
    rnd = random.Random(seed)
    g = blank('st0')
    # courses of 4 rows; bricks 8 wide, offset every other course
    for course in range(4):
        y0 = course * 4
        off = 0 if course % 2 == 0 else 4
        for bx in range(-1, 3):
            x0 = bx * 8 + off
            shade = rnd.choice(['st3', 'st3', 'st4', 'st2'])
            for y in range(y0, y0 + 3):
                for x in range(x0, x0 + 7):
                    if 0 <= x < T:
                        c = shade
                        r = rnd.random()
                        if r < 0.12:
                            c = 'st2'
                        elif r < 0.18:
                            c = 'st4' if shade != 'st4' else 'st5'
                        put(g, x, y, c)
            for x in range(x0, x0 + 7):
                if 0 <= x < T:
                    put(g, x, y0, 'st5' if shade == 'st4' else 'st4')
                    put(g, x, y0 + 2, 'st2')
    # darken lower part (ambient occlusion near the floor)
    for x in range(T):
        if g[15][x] != idx('st0'):
            pass
        put(g, x, 15, 'st0')
        if g[14][x] in (idx('st4'), idx('st5')):
            put(g, x, 14, 'st3')
    if cracked:
        x, y = rnd.randint(4, 10), 1
        while y < 15:
            put(g, x, y, 'st0')
            x += rnd.choice([-1, 0, 1, 1])
            y += 1
    return g


def torch(seed):
    g = bricks(seed)
    # warm glow on the bricks around the torch
    for y in range(T):
        for x in range(T):
            d = ((x - 7.5) ** 2 + (y - 4) ** 2) ** 0.5
            c = g[y][x]
            if d < 7.5 and c in (idx('st3'), idx('st4'), idx('st5')):
                put(g, x, y, 'am3' if d < 5 else 'am2')
            elif d < 7.5 and c == idx('st2'):
                put(g, x, y, 'am1')
    # iron bracket
    rect(g, 6, 9, 9, 10, 'ir2')
    rect(g, 7, 11, 8, 13, 'ir1')
    put(g, 6, 9, 'ir3')
    # torch head (wood) and flame (animated palette entries)
    rect(g, 7, 6, 8, 8, 'wd2')
    put(g, 7, 6, 'wd3')
    flame = [
        "...3....",
        "..323...",
        "..3213..",
        ".32113..",
        ".321123.",
        "..3223..",
    ]
    for fy, row in enumerate(flame):
        for fx, ch in enumerate(row):
            if ch != '.':
                put(g, 4 + fx, fy, {'1': 'fa1', '2': 'fa2', '3': 'fa3'}[ch])
    return g


def cobweb(seed, mode='top'):
    """mode 'left'/'right': web in that top corner; 'top': draped across the top."""
    g = bricks(seed)
    if mode == 'top':
        def swag(x0, x1, depth, col):
            prev = None
            for x in range(x0, x1 + 1):
                t = (x - x0) / float(x1 - x0)
                y = int(round(depth * 4 * t * (1 - t)))
                if prev is not None and abs(y - prev) > 1:
                    step = 1 if y > prev else -1
                    for yy in range(prev + step, y, step):
                        put(g, x - (1 if step > 0 else 0), yy, col)
                put(g, x, y, col)
                prev = y
        for x in range(T):
            put(g, x, 0, 'cw1')
        swag(0, 15, 6, 'cw1')                 # long outer swag
        for y in range(1, 6):                 # radial threads
            put(g, 4, y, 'cw1')
            put(g, 11, y, 'cw1')
        swag(0, 8, 3, 'cw2')                  # two bright inner swags
        swag(8, 15, 3, 'cw2')
        put(g, 8, 7, 'cw1')                   # a drip below the middle
        put(g, 8, 8, 'cw2')
        return g
    for a in range(0, 11):
        for t in range(0, 12):
            x = int(t * (a / 10.0))
            y = int(t * (1 - a / 10.0))
            if x + y < 11:
                put(g, x, y, 'cw1')
    for r in (4, 7, 10):
        for x in range(0, r + 1):
            put(g, x, r - x, 'cw2')
    if mode == 'right':
        g = [list(reversed(row)) for row in g]
        # re-apply the brick lighting direction under the mirrored web
        base = bricks(seed)
        for y in range(T):
            for x in range(T):
                if g[y][x] not in (idx('cw1'), idx('cw2')):
                    g[y][x] = base[y][x]
    return g


def door(seed):
    g = bricks(seed)
    # arched wooden door with iron bands
    for y in range(2, 16):
        for x in range(3, 13):
            put(g, x, y, 'wd1' if (x % 3) else 'wd0')
    for x in range(5, 11):
        put(g, x, 1, 'st4')
    for x in (4, 11):
        put(g, x, 2, 'st4')
    rect(g, 3, 5, 12, 5, 'ir1')
    rect(g, 3, 11, 12, 11, 'ir1')
    for x in range(3, 13):
        put(g, x, 4, 'wd2') if x % 3 else None
    put(g, 10, 8, 'go2')
    put(g, 10, 9, 'go1')
    for y in range(2, 16):
        put(g, 2, y, 'st5')
        put(g, 13, y, 'st2')
    return g


# ---------------------------------------------------------------- objects
def pillar_base(seed):
    g = blank('st0')
    # cylinder shading across x
    shades = ['st1', 'st2', 'st3', 'st4', 'st5', 'st6', 'st5', 'st4', 'st4', 'st3', 'st3',
              'st2', 'st2', 'st1']
    for y in range(0, 12):
        for i, c in enumerate(shades):
            put(g, 1 + i, y, c)
    # plinth
    rect(g, 0, 12, 15, 15, 'st2')
    rect(g, 0, 12, 15, 12, 'st5')
    rect(g, 0, 13, 15, 13, 'st4')
    rect(g, 0, 15, 15, 15, 'st0')
    put(g, 0, 12, 'st6')
    return g


def pillar_top(floor_tile):
    g = [row[:] for row in floor_tile]
    shades = ['st1', 'st2', 'st3', 'st4', 'st5', 'st6', 'st5', 'st4', 'st4', 'st3', 'st3',
              'st2', 'st2', 'st1']
    for y in range(4, 16):
        for i, c in enumerate(shades):
            put(g, 1 + i, y, c)
    # capital
    rect(g, 0, 1, 15, 3, 'st4')
    rect(g, 0, 1, 15, 1, 'st6')
    rect(g, 0, 3, 15, 3, 'st2')
    rect(g, 0, 0, 15, 0, 'st0')
    # flutes
    for y in range(5, 16):
        put(g, 5, y, 'st4')
        put(g, 9, y, 'st2')
    return g


def sarcophagus(half, seed):
    g = blank('st0')
    rnd = random.Random(seed)
    for y in range(1, 15):
        for x in range(T):
            put(g, x, y, 'st4' if rnd.random() < 0.85 else 'st3')
    if half == 0:
        for y in range(1, 15):
            put(g, 0, y, 'st0')
            put(g, 1, y, 'st6')
    else:
        for y in range(1, 15):
            put(g, 15, y, 'st0')
            put(g, 14, y, 'st2')
    for x in range(T):
        put(g, x, 1, 'st6')
        put(g, x, 2, 'st5')
        put(g, x, 13, 'st2')
        put(g, x, 14, 'st1')
    # carved gold band and a cross across the seam
    for x in range(T):
        put(g, x, 7, 'go2' if half else 'go2')
        put(g, x, 8, 'go1')
    if half == 1:
        for y in range(3, 13):
            put(g, 2, y, 'go3')
            put(g, 3, y, 'go1')
    else:
        for y in range(4, 12):
            put(g, 6, y, 'st5')
        rect(g, 4, 6, 8, 6, 'st5')
    return g


def urn(floor_tile):
    g = [row[:] for row in floor_tile]
    shape = [
        "....KKKKKK....",
        "...K434443K...",
        "....K2222K....",
        "...K233332K...",
        "..K23443332K..",
        ".K2344443332K.",
        ".K2344443332K.",
        ".K2334433322K.",
        ".K2333333221K.",
        "..K23333221K..",
        "...K222211K...",
        "....K1111K....",
        "...KKKKKKKK...",
    ]
    m = {'1': 'po1', '2': 'po2', '3': 'po3', '4': 'po4', 'K': 'fl0'}
    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch != '.':
                put(g, x + 1, y + 2, m[ch])
    # contact shadow
    for x in range(3, 13):
        put(g, x, 15, 'fl0')
    return g


def bones(floor_tile, seed):
    g = [row[:] for row in floor_tile]
    rnd = random.Random(seed)
    for _ in range(3):
        x, y = rnd.randint(2, 10), rnd.randint(2, 12)
        horiz = rnd.random() < 0.5
        for i in range(5):
            xx, yy = (x + i, y) if horiz else (x + i // 2, y + i)
            put(g, xx, yy, 'bn2')
            put(g, xx, yy + 1, 'bn0')
        put(g, x - 1, y, 'bn3')
        put(g, x - 1, y - 1, 'bn3')
    return g


def skull(floor_tile):
    g = [row[:] for row in floor_tile]
    shape = [
        "..KKKKK..",
        ".K23332K.",
        "K2333332K",
        "K3333333K",
        "K3KK3KK3K",
        "K3KK3KK3K",
        ".K33K33K.",
        "..K2222K.",
        "..K2K2K..",
        "...KKK...",
    ]
    m = {'1': 'bn0', '2': 'bn1', '3': 'bn2', 'K': 'fl0'}
    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch != '.':
                put(g, x + 4, y + 3, m[ch])
    rect(g, 5, 7, 6, 8, 'fl0')
    rect(g, 9, 7, 10, 8, 'fl0')
    return g


def rubble(floor_tile, seed):
    g = [row[:] for row in floor_tile]
    rnd = random.Random(seed)
    rocks = [(3, 6, 5), (9, 5, 4), (6, 10, 5), (11, 11, 3), (2, 12, 3)]
    for (cx, cy, r) in rocks:
        for y in range(cy - r, cy + r + 1):
            for x in range(cx - r, cx + r + 1):
                d = ((x - cx) ** 2 + ((y - cy) * 1.3) ** 2) ** 0.5
                if d < r - 0.5:
                    lit = (x - cx) + (y - cy) < -1
                    c = 'st5' if lit else ('st3' if d < r - 1.5 else 'st2')
                    if rnd.random() < 0.15:
                        c = 'st4'
                    put(g, x, y, c)
                elif d < r + 0.3:
                    put(g, x, y, 'st0')
    return g


def stairs():
    g = blank('fl0')
    steps = ['st5', 'st4', 'st3', 'st2', 'st1']
    for i, c in enumerate(steps):
        y0 = 1 + i * 3
        rect(g, 1, y0, 14, y0 + 1, c)
        rect(g, 1, y0 + 2, 14, y0 + 2, 'st0')
    rect(g, 0, 0, 0, 15, 'st3')
    rect(g, 15, 0, 15, 15, 'st1')
    rect(g, 0, 0, 15, 0, 'st4')
    return g


def upstairs():
    """a stair climbing back to the level above: steps lit from above"""
    g = blank('fl0')
    steps = ['st1', 'st2', 'st3', 'st4', 'st6']
    for i, c in enumerate(steps):
        y0 = 1 + i * 3
        rect(g, 1 + (4 - i), y0, 14 - (4 - i), y0 + 1, c)
        rect(g, 1 + (4 - i), y0 + 2, 14 - (4 - i), y0 + 2, 'st0')
    rect(g, 0, 0, 0, 15, 'st3')
    rect(g, 15, 0, 15, 15, 'st1')
    rect(g, 0, 15, 15, 15, 'st4')
    return g


def void():
    return blank(0)


def door_open(seed):
    """The doorway once the door has swung open: dark passage inside the frame."""
    g = door(seed)
    for y in range(2, 16):
        for x in range(3, 13):
            put(g, x, y, 'st0' if y > 3 else 'st1')
    for x in range(5, 11):
        put(g, x, 1, 'st4')
    put(g, 4, 2, 'st4')
    put(g, 11, 2, 'st4')
    # the door leaf folded against the left jamb
    for y in range(3, 16):
        put(g, 3, y, 'wd1')
        put(g, 4, y, 'wd2' if y % 4 else 'ir1')
    return g


def gate(floor_tile, opened):
    """Iron portcullis standing in a floor gap; raised when opened."""
    g = [row[:] for row in floor_tile]
    if opened:
        # only the spikes of the raised gate show along the top edge
        for x in range(1, 15, 3):
            put(g, x, 0, 'ir2')
            put(g, x, 1, 'ir1')
        return g
    for x in range(1, 15, 3):
        for y in range(0, 16):
            put(g, x, y, 'ir2')
            put(g, x + 1, y, 'ir1')
    for y in (3, 12):
        for x in range(0, 16):
            put(g, x, y, 'ir2')
            put(g, x, y + 1, 'ir1')
    # lock plate
    for y in range(6, 10):
        for x in range(6, 10):
            put(g, x, y, 'go2')
    put(g, 7, 7, 'K')
    put(g, 7, 8, 'K')
    return g


def shrine(floor_tile, gold=False):
    """Checkpoint shrine: stone pedestal holding a glowing crystal (animated
    palette).  gold: the level's offering shrine, its crystal amber and gold."""
    g = [row[:] for row in floor_tile]
    # pedestal
    for y in range(10, 15):
        for x in range(3, 13):
            put(g, x, y, 'st4' if y == 10 else ('st3' if x < 11 else 'st2'))
    for x in range(2, 14):
        put(g, x, 15, 'st1')
        put(g, x, 14, 'st2')
    for x in range(3, 13):
        put(g, x, 10, 'st5')
    # crystal
    crystal = [
        ".....3.....",
        "....323....",
        "....323....",
        "...32123...",
        "...32123...",
        "...32123...",
        "....323....",
        "....323....",
        ".....2.....",
    ]
    for y, row in enumerate(crystal):
        for x, ch in enumerate(row):
            if ch != '.':
                put(g, x + 2, y + 1, ({'1': 'go4', '2': 'go3', '3': 'go2'} if gold else
                                      {'1': 'sg3', '2': 'sg2', '3': 'sg1'})[ch])
    # glow on the pedestal top
    for x in (5, 6, 9, 10):
        put(g, x, 10, 'go2' if gold else 'sg1')
    return g


def plain_floor():
    return floor(0, 0)


def brazier(lit):
    """Iron brazier on a stone foot; lit ones burn with the animated flame colours."""
    g = plain_floor()
    for y in range(11, 15):
        for x in range(6, 10):
            put(g, x, y, 'st3' if x < 8 else 'st2')
    for x in range(4, 12):
        put(g, x, 15, 'st1')
    # bowl
    for x in range(2, 14):
        put(g, x, 7, 'ir3' if x < 6 else 'ir2')
    for x in range(3, 13):
        put(g, x, 8, 'ir2')
    for x in range(4, 12):
        put(g, x, 9, 'ir1')
    for x in range(5, 11):
        put(g, x, 10, 'ir1')
    put(g, 2, 7, 'ir1')
    put(g, 13, 7, 'ir1')
    if lit:
        flame = [
            "......3.......",
            ".....323......",
            "....32123.3...",
            "...3211123323.",
            "..321111112123",
            "..32111111123.",
            "...322222223..",
        ]
        for y, row in enumerate(flame):
            for x, ch in enumerate(row):
                if ch != '.':
                    put(g, x + 1, y, {'1': 'fa1', '2': 'fa2', '3': 'fa3'}[ch])
    else:
        for x in range(4, 12):
            put(g, x, 6, 'st0' if x % 2 else 'st1')     # cold ashes
    return g


def plate():
    g = plain_floor()
    for y in range(2, 14):
        for x in range(2, 14):
            put(g, x, y, 'st3')
    for x in range(2, 14):
        put(g, x, 2, 'st5')
        put(g, x, 13, 'st1')
    for y in range(2, 14):
        put(g, 2, y, 'st4')
        put(g, 13, y, 'st1')
    # rune
    for (x, y) in ((7, 5), (8, 5), (6, 6), (9, 6), (6, 9), (9, 9), (7, 10), (8, 10),
                   (5, 7), (5, 8), (10, 7), (10, 8), (7, 7), (8, 8)):
        put(g, x, y, 'go2')
    return g


def block(on_plate):
    g = plate() if on_plate else plain_floor()
    for y in range(1, 15):
        for x in range(1, 15):
            put(g, x, y, 'st4' if (x + y) % 7 else 'st3')
    for x in range(1, 15):
        put(g, x, 1, 'st6')
        put(g, x, 2, 'st5')
        put(g, x, 13, 'st2')
        put(g, x, 14, 'st1')
    for y in range(1, 15):
        put(g, 1, y, 'st5')
        put(g, 14, y, 'st2')
    # carved face
    for x in range(5, 11):
        put(g, x, 5, 'st2')
        put(g, x, 10, 'st2')
    for y in range(5, 11):
        put(g, 5, y, 'st2')
        put(g, 10, y, 'st2')
    if on_plate:
        for x in range(2, 14):
            put(g, x, 15, 'go3')
    return g


def crystal(lit):
    g = plain_floor()
    shape = [
        "......3.......",
        ".....323......",
        ".....323..3...",
        "....32123.323.",
        "....32123.323.",
        ".3..32123.323.",
        "323.32123.323.",
        "323.32123..3..",
        "323.322223....",
        ".3...3223.....",
    ]
    m = {'1': 'sg3', '2': 'sg2', '3': 'sg1'} if lit else {'1': 'pu3', '2': 'pu2', '3': 'pu1'}
    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch != '.':
                put(g, x + 1, y + 2, m[ch])
    for x in range(2, 13):
        put(g, x, 12, 'st1')
        put(g, x, 13, 'st0')
    return g


def sealed(opened, floor_tile=None):
    """A gate held by a glowing seal; opened by a mechanism, not a key."""
    floor_tile = floor_tile or plain_floor()
    if opened:
        return gate(floor_tile, True)
    g = gate(floor_tile, False)
    for y in range(5, 11):
        for x in range(5, 11):
            put(g, x, y, 'pu2')
    for x in range(5, 11):
        put(g, x, 5, 'pu3')
    put(g, 7, 7, 'sg3')
    put(g, 8, 8, 'sg3')
    put(g, 7, 8, 'sg2')
    put(g, 8, 7, 'sg2')
    return g


def secret(state):
    """0: looks like an ordinary wall; 1: revealed (cracked, faint glow); 2: broken open."""
    if state == 0:
        return bricks(100, cracked=True)       # a fine crack: a hint for Fireball
    if state == 1:
        g = bricks(200, cracked=True)
        for (x, y) in ((4, 4), (11, 6), (6, 10), (9, 12), (3, 8)):
            put(g, x, y, 'sg1')
        return g
    g = door_open(500)
    for y in range(2, 16):
        put(g, 3, y, 'st0')
        put(g, 4, y, 'st0')
    for (x, y) in ((4, 14), (5, 15), (10, 15), (11, 14), (12, 15), (3, 15)):
        put(g, x, y, 'st3')
    return g
