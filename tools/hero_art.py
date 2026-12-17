"""Heroine sprite frames, 16x24, hand-drawn as character grids.

Directions: down (front), up (back), left, right (mirror of left).
Frames per direction: stand, walk A, walk B.
"""
from palette import idx

W, H = 16, 24

KEY = {'.': 0}
for ch in 'KHhSsERrdXypBbWwL':
    KEY[ch] = idx(ch)
KEY['j'] = idx('h2')

DOWN = """
......KKKK......
....KKHHHHKK....
...KHHHhhHHHK...
...KHHHHHHHHK...
.K.KHHHHHHHHKK..
KyKKHEESSEEHKHK.
KLKKHSSSSSSHKHK.
KLKKKSSSsSSKKHK.
yyy.KKSssSKK.HK.
.K...KKSSKK..K..
.KXRRKKssKKRRXK.
KXRrdKRyyRKdrRdK
KRrdKRRyyRRKdrRK
KrdKKdRrrRdKKdrK
KssKdyyyyyydKssK
.KKKdRrRRrRdKKK.
...KdRXRRXRdK...
....KppKKppK....
....KppKKppK....
....KXpKKpXK....
....KppKKppK....
....KBbKKbBK....
....KBBKKBBK....
....KKKKKKKK....
"""

UP = """
......KKKK......
....KKHHHHKK....
...KHHHhhHHHK...
...KHHHHHHHHK...
...KHHHhhHHHKyK.
...KHHHHHHHHKLK.
....KHHRRHHK.LK.
.....KKHHKK.yyy.
......KHHK..KLK.
..KdRRKHHKRLLK..
.KXRRRKHhKLRRXK.
KdrRRRKHHLRRrdK.
KRrdKRRKHKRRKdrK
KrdKKLRKKRdKKdrK
KssKLyyyyyydKssK
.KKKdRrRRrRdKKK.
...KdRRRRRRdK...
....KppKKppK....
....KppKKppK....
....KppKKppK....
....KppKKppK....
....KBbKKbBK....
....KBBKKBBK....
....KKKKKKKK....
"""

# facing left; hair streams behind (to the right)
LEFT = """
......KKKK......
....KKHHHHKK....
...KHHHHHhHRKK..
...KHHHHHHKKHHK.
...KHHHHHHHK.KHK
..KSSESHHHHK.KHK
.KSSSSSHhHHK.KHK
..KSsSSHHHK..KHK
...KSSKHHK.yKHK.
...KsKdRKKLLKHK.
...KXRRRrdKyKK..
..KXRRRrrdKL....
.KsKRRyrrdKL....
.KssKRyRrdKL....
..KKKdyyydKL....
....KdRXrrdK....
....KdRRrrdK....
.....KppppK.....
.....KppppK.....
.....KXppK......
.....KppppK.....
.....KBbbBK.....
.....KBBBBBK....
.....KKKKKKK....
"""

# side walk frames only change the leg block (rows 17..23)
LEFT_LEGS_A = """
.....KppKppK....
....KppK.KppK...
....KXpK.KppK...
....KppK..KpK...
....KBbK..KBBK..
....KBBBK.KBBBK.
....KKKKK.KKKKK.
"""
LEFT_LEGS_B = """
.....KpppK......
.....KpKppK.....
.....KXKKppK....
.....KpK.KppK...
....KBbK..KBK...
....KBBBK.KBBK..
....KKKKK.KKKK..
"""


def grid(s):
    rows = [r for r in s.strip('\n').split('\n')]
    out = []
    for r in rows:
        assert len(r) == W, (len(r), r)
        out.append([KEY[c] for c in r])
    return out


def with_legs(base, legs):
    g = [row[:] for row in base]
    lg = grid_rows(legs)
    start = H - len(lg)
    for i, row in enumerate(lg):
        g[start + i] = row
    return g


def grid_rows(s):
    rows = [r for r in s.strip('\n').split('\n')]
    out = []
    for r in rows:
        assert len(r) == W, (len(r), r)
        out.append([KEY[c] for c in r])
    return out


def lift_leg(base, c0, c1):
    """Shift columns c0..c1 of the leg area (rows 17..23) up one pixel."""
    g = [row[:] for row in base]
    for y in range(18, H):
        for x in range(c0, c1 + 1):
            g[y - 1][x] = base[y][x]
    for x in range(c0, c1 + 1):
        g[H - 1][x] = 0
    return g


def mirror(g):
    return [list(reversed(row)) for row in g]


def bob(g):
    """Shift the whole sprite down by one pixel (walking bounce)."""
    return [[0] * W] + [row[:] for row in g[:-1]]


def frames():
    d = grid(DOWN)
    u = grid(UP)
    l = grid(LEFT)
    down = [d, lift_leg(d, 4, 7), lift_leg(d, 8, 11)]
    up = [u, lift_leg(u, 4, 7), lift_leg(u, 8, 11)]
    left = [l, with_legs(l, LEFT_LEGS_A), with_legs(l, LEFT_LEGS_B)]
    right = [mirror(f) for f in left]
    # order: down, up, left, right ; each stand, walkA, walkB
    return [down, up, left, right]
