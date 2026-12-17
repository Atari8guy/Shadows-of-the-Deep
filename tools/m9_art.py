"""Crystal Grotto creatures (Milestone 9): the Crystal Wisp, a floating mote
of living light that shoots crystal bolts, and the Crystal Guardian, a knight
of violet crystal whose faceted shield sends arrows and spells back.
16x24 cells, frames in the usual order (down 0/1, up 0/1, left 0/1, right 0/1).
Also the crystal bolt (8x8) that wisps shoot and the Guardian's shield returns."""
import random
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


# ---------------------------------------------------------------- Crystal Guardian
def _cg_legs(gr, step, x0=4, x1=9):
    for i, lx in enumerate((x0, x1)):
        dy = -1 if step == i else 0
        _rect(gr, lx - 1, 17 + dy, lx + 3, 23 + dy, 'K')
        _rect(gr, lx, 18 + dy, lx + 2, 22 + dy, 'pu1')
        _rect(gr, lx, 18 + dy, lx, 21 + dy, 'pu2')
        _rect(gr, lx - 1, 22 + dy, lx + 3, 22 + dy, 'pu2')


def _cg_body(gr):
    _rect(gr, 2, 7, 13, 18, 'K')
    _rect(gr, 3, 8, 12, 17, 'pu2')
    _rect(gr, 3, 8, 5, 16, 'pu3')
    _rect(gr, 3, 16, 12, 17, 'pu1')


def _cg_head(gr, back=False):
    _rect(gr, 4, 0, 11, 8, 'K')
    _rect(gr, 5, 1, 10, 7, 'pu2')
    _rect(gr, 5, 1, 6, 6, 'pu3')
    _rect(gr, 7, 0, 8, 0, 'mo3')                  # a crystal crest
    _px(gr, 7, -1 + 1, 'mo3')
    if not back:
        _rect(gr, 5, 4, 10, 4, 'K')               # visor, with a cold glow
        _px(gr, 6, 4, 'mo3')
        _px(gr, 9, 4, 'mo3')


def _cg_shield(gr, x0, y0, w, h):
    """the great faceted crystal shield"""
    _rect(gr, x0, y0, x0 + w - 1, y0 + h - 1, 'K')
    _rect(gr, x0 + 1, y0 + 1, x0 + w - 2, y0 + h - 2, 'mo2')
    _rect(gr, x0 + 1, y0 + 1, x0 + w // 2 - 1, y0 + h // 2, 'mo3')
    _rect(gr, x0 + w // 2, y0 + h // 2, x0 + w - 2, y0 + h - 2, 'mo1')
    _px(gr, x0 + 2, y0 + 2, 'W')
    _px(gr, x0 + w // 2, y0 + 1, 'W')


def guardian_frames():
    out = []
    for step in (0, 1):                           # facing down: the shield faces her
        gr = _new()
        _cg_legs(gr, step)
        _cg_body(gr)
        _cg_head(gr)
        _cg_shield(gr, 3, 8, 10, 11)
        out.append(gr)
    for step in (0, 1):                           # facing up: its back to her
        gr = _new()
        _cg_legs(gr, step)
        _cg_body(gr)
        _rect(gr, 5, 9, 10, 15, 'pu1')            # back plate
        _rect(gr, 7, 9, 8, 15, 'pu3')
        _cg_head(gr, back=True)
        _rect(gr, 1, 9, 2, 17, 'mo1')             # the shield's rim, peeking out
        _rect(gr, 13, 9, 14, 17, 'mo1')
        out.append(gr)
    for step in (0, 1):                           # facing left: the shield to the left
        gr = _new()
        _cg_legs(gr, step, 5, 8)
        _cg_body(gr)
        _cg_head(gr)
        _rect(gr, 4, 4, 6, 4, 'K')
        _px(gr, 5, 4, 'mo3')
        _cg_shield(gr, 0, 6, 6, 14)
        out.append(gr)
    out += [mirror(out[4]), mirror(out[5])]
    return out


def guardian_dead():
    rnd = random.Random(9)
    gr = _new()
    for _ in range(22):                           # a heap of shattered crystal
        x, y = rnd.randint(1, 14), rnd.randint(15, 22)
        _px(gr, x, y, rnd.choice(('pu1', 'pu2', 'pu3', 'mo2', 'mo3')))
    _rect(gr, 4, 19, 11, 22, 'pu1')
    _rect(gr, 5, 18, 9, 20, 'mo2')
    _px(gr, 6, 18, 'W')
    return gr


# ---------------------------------------------------------------- Crystal Wisp
def wisp_frame(i):
    gr = _new()
    bob = (0, 1, 2, 1)[i % 4]
    cy = 10 + bob
    rnd = random.Random(40 + i)
    for _ in range(6):                            # trailing motes
        x, y = rnd.randint(3, 12), rnd.randint(cy + 5, 22)
        _px(gr, x, y, 'mo1' if rnd.random() < 0.6 else 'mo2')
    _rect(gr, 5, cy - 4, 10, cy + 4, 'mo1')       # the glow
    _rect(gr, 4, cy - 3, 11, cy + 3, 'mo1')
    _rect(gr, 6, cy - 3, 9, cy + 3, 'mo2')
    _rect(gr, 5, cy - 2, 10, cy + 2, 'mo2')
    _rect(gr, 6, cy - 2, 9, cy + 1, 'mo3')
    _rect(gr, 7, cy - 1, 8, cy, 'W')
    spin = i % 2                                  # crystal facets orbiting
    for (dx, dy) in (((-6, 0), (6, 0)) if spin == 0 else ((0, -6), (0, 6))):
        _px(gr, 7 + dx, cy + dy, 'pu3')
        _px(gr, 8 + dx, cy + dy, 'pu2')
    return gr


def wisp_frames():
    return [wisp_frame(i) for i in range(8)]


def wisp_dead():
    gr = _new()
    for (x, y) in ((4, 18), (11, 19), (7, 21), (9, 17), (3, 21), (12, 22), (6, 16)):
        _px(gr, x, y, 'mo2')
    _px(gr, 8, 20, 'W')
    return gr


# ---------------------------------------------------------------- the crystal bolt
def bolt(i):
    gr = [[0] * 8 for _ in range(8)]
    shape = ["...33...",
             "..3223..",
             ".321123.",
             "32100123",
             "32100123",
             ".321123.",
             "..3223..",
             "...33..."]
    m = ({'0': 'W', '1': 'mo3', '2': 'mo2', '3': 'pu2'} if i == 0
         else {'0': 'mo3', '1': 'W', '2': 'mo3', '3': 'mo1'})
    for y, row in enumerate(shape):
        for x, ch in enumerate(row):
            if ch != '.':
                gr[y][x] = idx(m[ch])
    return gr


def sprites():
    out = [('bolt0', bolt(0)), ('bolt1', bolt(1))]
    cg = guardian_frames()
    out += [('cguard%d' % i, f) for i, f in enumerate(cg)] + tinted(cg, 'cguard')
    out.append(('cguarddead', guardian_dead()))
    wf = wisp_frames()
    out += [('wisp%d' % i, f) for i, f in enumerate(wf)] + tinted(wf, 'wisp')
    out.append(('wispdead', wisp_dead()))
    return out
