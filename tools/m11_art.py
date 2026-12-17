"""Sorcerer's Labyrinth creatures (Milestone 11): the Shadow Spirit, a wraith
that drifts through walls, and the Dark Mage, a robed caster that blinks away
when Kira comes close.  16x24 cells, frames in the usual order (down 0/1,
up 0/1, left 0/1, right 0/1).  Also the mages' bolt (8x8)."""
from palette import idx
from m6_art import tinted

W_, H_ = 16, 24


def _new():
    return [[0] * W_ for _ in range(H_)]


def _rect(gr, x0, y0, x1, y1, c):
    for y in range(max(0, y0), min(H_ - 1, y1) + 1):
        for x in range(max(0, x0), min(W_ - 1, x1) + 1):
            gr[y][x] = idx(c)


def _px(gr, x, y, c):
    if 0 <= x < W_ and 0 <= y < H_:
        gr[y][x] = idx(c)


def mirror(gr):
    return [list(reversed(r)) for r in gr]


# ---------------------------------------------------------------- Shadow Spirit
def _spirit(view, step):
    gr = _new()
    b = step
    # a hooded shape of smoke, tapering to wisps
    widths = [3, 4, 5, 5, 5, 5, 6, 6, 6, 6, 6, 6, 5, 5, 5, 4, 4, 3, 3, 2]
    for i, w in enumerate(widths):
        y = 2 + i + b
        sway = (0, 1, 1, 0, -1, -1)[(i + step * 2) % 6] if i > 10 else 0
        cx = 8 + sway
        _rect(gr, cx - w, y, cx + w - 1, y, 'K')
        _rect(gr, cx - w + 1, y, cx + w - 2, y, 'pu1')
        if i < 9:
            _rect(gr, cx - w + 1, y, cx - w + 2, y, 'st3')
    for (x, y) in ((5, 22), (9, 23), (12, 21), (3, 20)):     # trailing smoke
        _px(gr, x + step, y, 'pu1')
    if view != 'up':                                         # eyes in the dark hood
        if view == 'down':
            for x in (6, 9):
                _px(gr, x, 6 + b, 'mo3')
                _px(gr, x, 7 + b, 'mo2')
        else:
            _px(gr, 5, 6 + b, 'mo3')
            _px(gr, 5, 7 + b, 'mo2')
        _rect(gr, 6, 4 + b, 9, 4 + b, 'K')
    # clawed hands reaching out
    _px(gr, 1, 12 + b, 'st4')
    _px(gr, 14, 12 + b, 'st4')
    _px(gr, 2, 13 + b, 'K')
    _px(gr, 13, 13 + b, 'K')
    return gr


def spirit_frames():
    f = [_spirit('down', 0), _spirit('down', 1), _spirit('up', 0), _spirit('up', 1),
         _spirit('left', 0), _spirit('left', 1)]
    return f + [mirror(f[4]), mirror(f[5])]


def spirit_dead():
    gr = _new()
    for (x, y, c) in ((4, 19, 'pu1'), (8, 18, 'pu1'), (11, 20, 'pu1'), (6, 21, 'st3'),
                      (9, 22, 'pu1'), (7, 20, 'mo2'), (13, 21, 'st3')):
        _px(gr, x, y, c)
    return gr


# ---------------------------------------------------------------- Dark Mage
def _mage(view, step):
    gr = _new()
    # robe
    for y in range(9, 23):
        w = 3 + (y - 9) // 3
        _rect(gr, 8 - w - 1, y, 7 + w + 1, y, 'K')
        _rect(gr, 8 - w, y, 7 + w, y, 'pu2')
        _rect(gr, 8 - w, y, 8 - w + 1, y, 'pu3')
    _rect(gr, 7, 12, 8, 21, 'pu1')                        # robe's fold
    lift = 1 if step else 0                                # the hem sways
    _rect(gr, 3, 22 - lift, 12, 22 - lift, 'pu1')
    # hood
    _rect(gr, 4, 1, 11, 10, 'K')
    _rect(gr, 5, 2, 10, 9, 'pu2')
    _rect(gr, 5, 2, 6, 8, 'pu3')
    _px(gr, 7, 0, 'K')
    _px(gr, 8, 0, 'K')
    if view == 'down':
        _rect(gr, 6, 5, 9, 8, 'K')
        _px(gr, 6, 6, 'mo3')
        _px(gr, 9, 6, 'mo3')
    elif view == 'left':
        _rect(gr, 4, 5, 7, 8, 'K')
        _px(gr, 5, 6, 'mo3')
    # staff with a glowing orb
    sx = 13 if view != 'left' else 2
    _rect(gr, sx, 6, sx, 22, 'd')
    _rect(gr, sx - 1, 3, sx + 1, 5, 'mo2')
    _px(gr, sx, 4, 'W')
    if step:
        _px(gr, sx - 2, 3, 'mo3')
        _px(gr, sx + 2, 5, 'mo3')
    return gr


def mage_frames():
    f = [_mage('down', 0), _mage('down', 1), _mage('up', 0), _mage('up', 1),
         _mage('left', 0), _mage('left', 1)]
    return f + [mirror(f[4]), mirror(f[5])]


def mage_dead():
    gr = _new()
    _rect(gr, 3, 19, 12, 22, 'pu1')                        # an empty robe
    _rect(gr, 4, 19, 11, 19, 'pu2')
    _rect(gr, 1, 21, 14, 21, 'd')                          # the fallen staff
    _px(gr, 14, 20, 'mo2')
    return gr


def mbolt(i):
    gr = [[0] * 8 for _ in range(8)]
    shape = ["...2....",
             "..212...",
             ".21012..",
             "2100012.",
             ".2101112",
             "..2112..",
             "...22...",
             "........"]
    m = {'0': 'W', '1': 'mo3', '2': 'pu3'} if i == 0 else {'0': 'mo3', '1': 'pu3', '2': 'mo2'}
    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch != '.':
                gr[y][x] = idx(m[ch])
    return gr


def sprites():
    out = [('mbolt0', mbolt(0)), ('mbolt1', mbolt(1))]
    sp = spirit_frames()
    out += [('spirit%d' % i, f) for i, f in enumerate(sp)] + tinted(sp, 'spirit')
    out.append(('spiritdead', spirit_dead()))
    mg = mage_frames()
    out += [('mage%d' % i, f) for i, f in enumerate(mg)] + tinted(mg, 'mage')
    out.append(('magedead', mage_dead()))
    return out
