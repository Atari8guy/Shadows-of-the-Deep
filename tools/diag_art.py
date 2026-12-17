"""Diagonal attacks (Milestone 7d): Kira's diagonal thrust/shoot poses, the
diagonal sword blades and diagonal arrows.  Order of the four diagonals:
4 down-left (SW), 5 down-right (SE), 6 up-left (NW), 7 up-right (NE)."""
from palette import idx
import combat_art as CA
from combat_art import patch, g, mirror

# arm thrust down and to the left / up and to the left (from the side pose)
SW_THRUST = patch(CA.LEFT_THRUST, {
    10: "...KXRRRrdK.KK..",
    11: "..KXRRRrrdKL....",
    12: "..KRRRRyrrdKL...",
    13: ".KsKKRyRrdKL....",
    14: "KssKKdyyydKL....",
    15: ".KK.KdRXrrdK....",
})
NW_THRUST = patch(CA.LEFT_THRUST, {
    8: ".KsKSKHHK..KHK..",
    9: ".KsKKdRKK..KHK..",
    10: "..KsRRRrdK.KK...",
    11: "..KXRRRrrdKL....",
    12: "...KRRRyrrdKL...",
    13: "...KKRyRrdKL....",
})


def _blade(sw):
    """a 16x16 sword along the diagonal; sw=True: hilt top-right, tip bottom-left"""
    W, w, K, y, L = idx('W'), idx('bn2'), idx('K'), idx('go3'), idx('go4')
    gr = [[0] * 16 for _ in range(16)]

    def put(x, yy, c):
        if 0 <= x < 16 and 0 <= yy < 16:
            gr[yy][x] = c
    # blade from (12,3) down to (2,13); edge highlight on the upper side
    for i in range(11):
        x, yy = 12 - i, 3 + i
        put(x, yy, W)
        put(x - 1, yy, w)
        put(x + 1, yy, K) if gr[yy][x + 1] == 0 else None
        put(x - 1, yy + 1, K) if gr[yy + 1 if yy < 15 else yy][x - 1] == 0 else None
    put(1, 14, K)
    put(2, 14, W)
    for (x, yy) in ((11, 1), (12, 2), (14, 4), (15, 5)):      # crossguard
        put(x, yy, y)
    put(13, 3, y)
    put(14, 2, L)                                              # grip / pommel
    put(15, 1, L)
    return gr


def _arrow_diag():
    """down-left arrow, 12x12: head at bottom-left, fletching top-right"""
    r, z, I = idx('wd3'), idx('wd2'), idx('ir3')
    gr = [[0] * 12 for _ in range(12)]
    for i in range(10):
        gr[1 + i][10 - i] = z
    gr[10][1] = I
    gr[11][0] = I
    gr[10][0] = I
    gr[11][1] = I
    gr[9][1] = I
    gr[11][2] = I
    for (x, yy) in ((11, 0), (10, 0), (11, 1), (9, 0), (11, 2)):
        gr[yy][x] = r
    return gr


def vflip(gr):
    return [r[:] for r in reversed(gr)]


def sprites():
    sw = g(SW_THRUST)
    nw = g(NW_THRUST)
    out = [('thrust4', sw), ('thrust5', mirror(sw)), ('thrust6', nw), ('thrust7', mirror(nw))]
    b = _blade(True)                                # SW
    out += [('blade4', b), ('blade5', mirror(b)), ('blade6', vflip(b)), ('blade7', mirror(vflip(b)))]
    a = _arrow_diag()                               # SW
    out += [('arrow4', a), ('arrow5', mirror(a)), ('arrow6', vflip(a)), ('arrow7', mirror(vflip(a)))]
    return out
