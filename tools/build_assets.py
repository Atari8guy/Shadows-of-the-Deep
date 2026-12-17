"""Build all Milestone 1 assets: tiles, map, heroine sprites, panel, palette.

Outputs (in ../build/):
  tiles.bin    N x 256 bytes (16x16 tiles, 8bpp)
  solid.bin    256 bytes, 1 = solid, indexed by tile id
  room.bin     header (w, h, start_x lo/hi, start_y lo/hi) + w*h tile ids
  hero.bin     12 frames x 384 bytes (16x24)
  panel.bin    320 x 48 bitmap
  font.bin     digit glyphs, 8x8 each: 0-9, '/'
  pal.bin      256 x 3 bytes RGB
  flame.bin    animation sets for the flame/glow palette entries
  assets.inc   MADS constants
"""
import os
import math
import random
from PIL import Image
from palette import PAL, idx, palette_bytes, FLAME_SETS, GLOW_SETS, SHRINE_SETS, hx
import tiles as TL
import hero_art
import combat_art

OUT = os.path.join(os.path.dirname(__file__), '..', 'build')

# ------------------------------------------------------------------ rooms
import rooms as RM

WALLS = set('#TcDxHo&a')
FLOORISH = set('.m@EGPSsUrbkvA')


def compile_room(spec, rnd):
    """Returns padded (w, h, keys, padx, pady). Door/gate positions are in 'doors'."""
    rows = spec['map']
    h = len(rows)
    w = len(rows[0])
    for r in rows:
        assert len(r) == w, (spec['name'], r)

    def ch(x, y):
        if 0 <= x < w and 0 <= y < h:
            return rows[y][x]
        return '#'

    def is_wall(x, y):
        return ch(x, y) in WALLS

    def open_(x, y):
        return not is_wall(x, y)

    WET = set('w~|J=0_%Q')

    def wet_edge(x, y):
        e = ''
        if ch(x, y - 1) not in WET:
            e += 'top'
        if ch(x - 1, y) not in WET:
            e += 'left'
        if ch(x + 1, y) not in WET:
            e += 'right'
        if ch(x, y + 1) not in WET:
            e += 'bot'
        return e

    def under(x, y, c):
        """the water beneath a bridge: rushing, flowing along the channel
        (or the shaft beneath it, in the mines)"""
        if '0' in (ch(x - 1, y), ch(x + 1, y), ch(x, y - 1), ch(x, y + 1)):
            return ('chasm', wet_edge(x, y), (x * 3 + y) % 3)
        vert = ch(x, y - 1) in '|J' or ch(x, y + 1) in '|J'
        horiz = ch(x - 1, y) in '~J' or ch(x + 1, y) in '~J'
        return ('rapids', wet_edge(x, y), (x * 7 + y * 3) % 3, vert and not horiz)

    keys = []
    for y in range(h):
        row = []
        for x in range(w):
            c = ch(x, y)
            seed = y * 64 + x
            if c in WET:
                if c == 'w':
                    key = ('water', wet_edge(x, y), (x * 5 + y * 3) % 3)
                elif c == '0':
                    key = ('chasm', wet_edge(x, y), (x * 3 + y) % 3)
                elif c == '_':                  # (grotto) a bridge only Reveal shows
                    key = ('hidden',)
                elif c == '%':                  # (depths) a slab that holds you once
                    key = ('crumble', False)
                elif c == 'Q':                  # (depths) where a lava tide rises
                    key = ('source',)
                elif c in '~|':
                    key = ('rapids', wet_edge(x, y), (x * 7 + y * 3) % 3, c == '|')
                elif c == '=':
                    key = ('bridge', under(x, y, c))
                else:
                    key = ('dbridge', False, under(x, y, c))
                row.append(key)
                continue
            illusion = c == '&'                 # (labyrinth) a wall that isn't there
            if illusion:
                c = '#'
            if c == 'a':                        # (fortress) an arrow slit: it shoots
                if open_(x, y + 1):             # down out of a face, or out of the
                    key = ('slit', 'd')         # side of a wall at the floor there
                elif open_(x + 1, y):
                    key = ('slit', 'r')
                else:
                    assert open_(x - 1, y), '%s: arrow slit at %d,%d faces no floor' % (spec['name'], x, y)
                    key = ('slit', 'l')
                row.append(key)
                continue
            if c in WALLS:
                if open_(x, y + 1):
                    kind = {'#': 'bricks', 'T': 'torch', 'c': 'cobweb', 'D': 'door',
                            'x': 'cracked', 'H': 'secret', 'o': 'ore'}[c]
                    if kind == 'bricks':
                        key = ('face', 'bricks', seed % 3)
                    elif kind == 'cracked':
                        key = ('face', 'cracked', 0)
                    elif kind == 'secret':
                        key = ('secret', 0)
                    elif kind == 'cobweb':
                        def is_face(xx):
                            return is_wall(xx, y) and open_(xx, y + 1)
                        wmode = 'left' if not is_face(x - 1) else (
                            'right' if not is_face(x + 1) else 'top')
                        key = ('face', 'cobweb', wmode)
                    else:
                        key = ('face', kind, 0)
                else:
                    assert c == '#', '%s: decorated wall at %d,%d has no floor below' % (
                        spec['name'], x, y)
                    n, e, wv = open_(x, y - 1), open_(x + 1, y), open_(x - 1, y)
                    key = ('top', n, e, False, wv, seed % 2)
                if illusion:
                    key = ('illusion', key)
            else:
                shad = ''
                if is_wall(x, y - 1):
                    shad += 'top'
                if is_wall(x - 1, y):
                    shad += 'left'
                fv = rnd.randrange(4)
                mossy = 2 if c == 'i' else c == 'm'
                base = ('floor', fv, 0, mossy, fv == 3 and not mossy, shad)
                obj = {'P': 'pillar', 'S': 'sarc0', 's': 'sarc1', 'U': 'urn', 'r': 'rubble',
                       'b': 'bones', 'k': 'skull', 'v': 'stairs', 'q': 'statue',
                       'g': 'weed', 'X': 'crate', 'u': 'barrel', 'n': 'throne'}.get(c)
                if c == '^':                    # (fortress) a spike floor
                    key = ('spikes', 0)
                elif c in '123':                # (labyrinth) teleport pads, in pairs
                    key = ('pad', int(c))
                elif c == ':':                  # force barriers: cyan (standing),
                    key = ('barrier', 'c', True)
                elif c == ';':                  # magenta (down): a switch swaps them
                    key = ('barrier', 'm', False)
                elif c == 'K':
                    key = ('switch', 0)
                elif c in '/\\':                  # (grotto) mirrors, the beam's source and goal
                    key = ('mirror', c == '/', ('plainfloor',))
                elif c == '*':
                    key = ('emitter', ('plainfloor',))
                elif c == 'R':
                    key = ('receptor', False, ('plainfloor',))
                elif c in '-!':                   # (one tile each: carts restore them)
                    key = ('rail', c == '-', ('plainfloor',))
                elif c in 'hj':
                    key = ('cart', c == 'h', ('plainfloor',))
                elif c == 'V':
                    key = ('vent', ('plainfloor',))
                elif c == 'L':
                    key = ('lever', False, base)
                elif c == 'G':
                    key = ('gate', False, base)
                elif c == 'Y':
                    key = ('brazier', False)
                elif c == 'O':
                    key = ('plate',)
                elif c == 'B':
                    key = ('block', False)
                elif c == 'C':
                    key = ('crystal', False)
                elif c == 'Z':
                    key = ('sealed', False)
                elif c == 'A':
                    key = ('shrine', base)
                elif obj == 'pillar':
                    key = ('pillar',)
                elif obj in ('sarc0', 'sarc1', 'stairs'):
                    key = (obj,)
                elif obj:
                    key = ('obj', obj, base, seed % 5)
                elif ch(x, y + 1) == 'P':
                    key = ('ptop', base)
                else:
                    key = base
            row.append(key)
        keys.append(row)
    # pad small rooms with void so the camera always has a full view
    W, H = max(w, RM.MIN_W), max(h, RM.MIN_H)
    padx, pady = (W - w) // 2, (H - h) // 2
    out = [[('void',)] * W for _ in range(H)]
    for y in range(h):
        for x in range(w):
            out[y + pady][x + padx] = keys[y][x]
    return W, H, out, padx, pady


THEME = 'crypt'


def cave_key(key):
    """Fungal Caverns versions of the shared tile kinds (None = use the crypt art)"""
    import caves_art as CV
    k = key[0]
    if k == 'face':
        _, kind, v = key
        if kind == 'bricks':
            return CV.rock_face(100 + v)
        if kind == 'cracked':
            return CV.rock_face(200, cracked=True)
        if kind == 'torch':
            return CV.glow_face(300)
        if kind == 'cobweb':
            return CV.roots_face(400, v)
    if k == 'top':
        _, n, e, s, w, v = key
        return CV.rock_top(n, e, s, w, 600 + v)
    if k == 'floor':
        _, fv, fseed, mossy, crack, shad = key
        g = CV.floor(fv, fseed)
        if mossy:
            CV.fungus_patch(g, fseed * 13 + fv)
        if crack:
            CV.pebbles(g, fseed * 5 + fv)
        if shad:
            TL.shadow(g, shad)
        return g
    if k == 'secret':
        return CV.secret(key[1])
    if k == 'sealed':
        return TL.sealed(key[1], CV.floor(0, 0))
    if k == 'obj' and key[1] == 'urn':
        return CV.mushroom(render_key(key[2]), key[3])
    if k == 'obj' and key[1] == 'rubble':
        return CV.boulder(render_key(key[2]), key[3])
    return None


def ruins_key(key):
    """Sunken Ruins versions of the shared tile kinds, and its own (None = crypt art)"""
    import ruins_art as RA
    k = key[0]
    if k == 'face':
        _, kind, v = key
        if kind == 'bricks':
            return RA.face(100 + v)
        if kind == 'cracked':
            return RA.face(200, cracked=True)
        if kind == 'torch':
            return RA.lamp_face(300)
        if kind == 'cobweb':
            return RA.weed_face(400, v)
        if kind == 'door':
            return RA.door(500)
    if k == 'secret' and key[1] == 0:
        return RA.face(200, cracked=True)
    if k == 'floor':
        _, fv, fseed, mossy, crack, shad = key
        g = RA.floor(fv, fseed)
        if mossy == 2:
            RA.puddle(g, fv * 7 + 3)
        elif mossy:
            RA.algae(g, fseed * 13 + fv)
        if shad:
            TL.shadow(g, shad)
        return g
    if k == 'plainfloor':
        return RA.floor(3, 0)
    if k == 'obj' and key[1] in ('statue', 'weed'):
        fl = render_key(key[2])
        return RA.statue(fl, key[3]) if key[1] == 'statue' else RA.weed(fl, key[3])
    return None


def mines_key(key):
    """Abandoned Mines versions of the shared tile kinds, and its own"""
    import mines_art as MA
    k = key[0]
    if k == 'face':
        _, kind, v = key
        if kind == 'bricks':
            return MA.face(100 + v * 7)
        if kind == 'cracked':
            return MA.face(200, cracked=True)
        if kind == 'torch':
            return MA.lamp_face(300)
        if kind in ('cobweb', 'ore'):
            return MA.ore_face(400 + (len(str(v)) if kind == 'cobweb' else 0))
        if kind == 'door':
            return MA.door(500)
    if k == 'secret' and key[1] == 0:
        return MA.face(200, cracked=True)
    if k == 'floor':
        _, fv, fseed, mossy, crack, shad = key
        g = MA.floor(fv, fseed)
        if mossy:
            MA.ore(g, fseed * 13 + fv)
        if shad:
            TL.shadow(g, shad)
        return g
    if k == 'plainfloor':
        return MA.floor(0, 0)
    if k == 'pillar':
        return MA.post_base(1)
    if k == 'ptop':
        return MA.post_top(render_key(key[1]))
    if k == 'obj' and key[1] in ('crate', 'barrel'):
        fl = render_key(key[2])
        return MA.crate(fl, key[3]) if key[1] == 'crate' else MA.barrel(fl, key[3])
    if k == 'sunk':
        return MA.block_pit()
    return None


def water_key(key):
    """water and what lies on it (any theme)"""
    import ruins_art as RA
    import mines_art as MA
    k = key[0]
    if k == 'chasm':
        return MA.chasm(key[1], key[2])
    if k == 'rail':
        return MA.rails(render_key(key[2]), key[1])
    if k == 'cart':
        return MA.cart(render_key(key[2]), key[1])
    if k == 'cartpit':
        return MA.cart_pit()
    if k == 'vent':
        return MA.vent(render_key(key[1]), 0)
    if k == 'water':
        return RA.water(key[1], key[2])
    if k == 'rapids':
        return RA.rapids(key[1], key[2], key[3])
    if k == 'bridge':
        return RA.bridge(render_key(key[1]))
    if k == 'dbridge':
        return RA.drawbridge(render_key(key[2]), key[1])
    if k == 'sunk':
        return RA.sunk_block()
    if k == 'blkrail':                  # a block standing on the rails
        g = TL.block(False)
        return g
    if k == 'blksunk':
        g = TL.block(False)
        for x in range(16):
            g[15][x] = idx('wa4') if x % 2 else idx('wa5')
        return g
    if k == 'ice':
        return RA.ice(key[1])
    if k == 'lever':
        return RA.lever(render_key(key[2]), key[1])
    return None


def laby_key(key):
    """Sorcerer's Labyrinth: purple slate, cyan runes, and its tricks"""
    import laby_art as LA
    k = key[0]
    if k == 'face':
        _, kind, v = key
        if kind == 'bricks':
            return LA.face(100 + v * 7)
        if kind == 'cracked':
            return LA.face(200, cracked=True)
        if kind in ('torch', 'cobweb', 'ore'):
            return LA.rune_face(300 if kind == 'torch' else 410)
        if kind == 'door':
            return LA.door(500)
    if k == 'secret' and key[1] == 0:
        return LA.face(200, cracked=True)
    if k == 'floor':
        _, fv, fseed, mossy, crack, shad = key
        g = LA.floor(fv, fseed)
        if mossy:
            LA.runes(g, fseed * 13 + fv)
        if shad:
            TL.shadow(g, shad)
        return g
    if k == 'plainfloor':
        return LA.floor(0, 0)
    if k == 'pillar':
        return LA.pillar_base(1)
    if k == 'ptop':
        return LA.pillar_top(render_key(key[1]))
    if k == 'obj' and key[1] in ('statue', 'rubble'):
        return LA.obelisk(render_key(key[2]), key[3])
    if k == 'pad':
        return LA.pad(key[1])
    if k == 'barrier':
        return LA.barrier(key[1], key[2])
    if k == 'switch':
        return LA.switch(key[1])
    if k == 'illusion':
        return render_key(key[1])
    if k == 'illrev':
        return LA.revealed(LA.floor(0, 3))
    return None


def fortress_key(key):
    """Obsidian Fortress: black glass, grey flags, crimson; slits and spikes"""
    import fortress_art as FA
    k = key[0]
    if k == 'face':
        _, kind, v = key
        if kind == 'bricks':
            return FA.face(100 + v * 7)
        if kind == 'cracked':
            return FA.face(200, cracked=True)
        if kind == 'torch':
            return FA.brazier_face(300)
        if kind in ('cobweb', 'ore'):
            return FA.banner_face(410)
        if kind == 'door':
            return FA.door(500)
    if k == 'secret' and key[1] == 0:
        return FA.face(200, cracked=True)
    if k == 'floor':
        _, fv, fseed, mossy, crack, shad = key
        g = FA.floor(fv, fseed)
        if mossy:
            FA.dust(g, fseed * 13 + fv)
        if shad:
            TL.shadow(g, shad)
        return g
    if k == 'plainfloor':
        return FA.floor(0, 0)
    if k == 'pillar':
        return FA.pillar_base(1)
    if k == 'ptop':
        return FA.pillar_top(render_key(key[1]))
    if k == 'obj' and key[1] in ('statue', 'rubble'):
        return FA.armour(render_key(key[2]), key[3])
    if k == 'obj' and key[1] == 'crate':
        return FA.rack(render_key(key[2]), key[3])
    if k == 'obj' and key[1] == 'throne':
        return FA.throne(render_key(key[2]), key[3])
    if k == 'obj' and key[1] == 'barrel':
        import mines_art as MA
        return MA.barrel(render_key(key[2]), key[3])
    if k == 'slit':
        if key[1] == 'd':
            return FA.slit_down(0)
        right = key[1] == 'r'
        return FA.slit_side(render_key(('top', False, right, False, not right, 0)), right)
    if k == 'spikes':
        return FA.spikes(key[1])
    if k == 'barrier':
        return FA.barrier(key[1], key[2])
    if k == 'switch':
        return FA.switch(key[1])
    return None


def depths_key(key):
    """Burning Depths: basalt, ash, and lava in place of water"""
    import depths_art as DA
    k = key[0]
    if k == 'face':
        _, kind, v = key
        if kind == 'bricks':
            return DA.face(100 + v * 7)
        if kind == 'cracked':
            return DA.face(200, cracked=True)
        if kind in ('torch', 'cobweb', 'ore'):
            return DA.fissure_face(300 if kind == 'torch' else 410)
        if kind == 'door':
            return DA.door(500)
    if k == 'secret' and key[1] == 0:
        return DA.face(200, cracked=True)
    if k == 'floor':
        _, fv, fseed, mossy, crack, shad = key
        g = DA.floor(fv, fseed)
        if mossy:
            DA.cinders(g, fseed * 13 + fv)
        if shad:
            TL.shadow(g, shad)
        return g
    if k == 'plainfloor':
        return DA.floor(0, 0)
    if k == 'pillar':
        return DA.obsidian_base(1)
    if k == 'ptop':
        return DA.obsidian_top(render_key(key[1]))
    if k == 'obj' and key[1] in ('statue', 'rubble'):
        return DA.boulder(render_key(key[2]), key[3])
    if k == 'water':
        return DA.lava(key[1], key[2])
    if k == 'source':
        return DA.lava('', 5)
    if k == 'rapids':
        return DA.lavafall(key[1], key[2], 0 if key[3] else 2)
    if k == 'ice':
        return DA.crust(key[1])
    if k == 'sunk':
        return DA.sunk_block()
    if k == 'blksunk':
        g = TL.block(False)
        for x in range(16):
            g[15][x] = idx('fa3') if x % 2 else idx('fa2')
        return g
    if k == 'crumble':
        return DA.crumble(DA.lava('', 3), 21, key[1])
    if k == 'magma':
        return DA.magma(0)
    return None


def grotto_key(key):
    """Crystal Grotto versions of the shared tile kinds, and its own"""
    import grotto_art as GA
    k = key[0]
    if k == 'face':
        _, kind, v = key
        if kind == 'bricks':
            return GA.face(100 + v * 7)
        if kind == 'cracked':
            return GA.face(200, cracked=True)
        if kind == 'torch':
            return GA.cluster_face(300)
        if kind in ('cobweb', 'ore'):
            return GA.cluster_face(410)
        if kind == 'door':
            return GA.door(500)
    if k == 'secret' and key[1] == 0:
        return GA.face(200, cracked=True)
    if k == 'floor':
        _, fv, fseed, mossy, crack, shad = key
        g = GA.floor(fv, fseed)
        if mossy:
            GA.shards(g, fseed * 13 + fv)
        if shad:
            TL.shadow(g, shad)
        return g
    if k == 'plainfloor':
        return GA.floor(0, 0)
    if k == 'pillar':
        return GA.column_base(1)
    if k == 'ptop':
        return GA.column_top(render_key(key[1]))
    if k == 'obj' and key[1] in ('statue', 'rubble'):
        return GA.cluster(render_key(key[2]), key[3])
    if k == 'chasm':
        return GA.abyss(key[1], key[2])
    if k == 'hidden':
        return GA.abyss('', 0)
    if k == 'lbridge':
        return GA.light_bridge('', 0)
    if k == 'mirror':
        return GA.mirror(render_key(key[2]), key[1])
    if k == 'emitter':
        return GA.emitter(render_key(key[1]))
    if k == 'receptor':
        return GA.receptor(render_key(key[2]), key[1])
    if k == 'beam':
        return GA.beam(render_key(key[3]), key[1], key[2])
    return None


def render_key(key):
    if THEME == 'fortress':
        g = fortress_key(key)
        if g is not None:
            return g
    if THEME == 'laby':
        g = laby_key(key)
        if g is not None:
            return g
    if THEME == 'depths':
        g = depths_key(key)
        if g is not None:
            return g
    if THEME == 'grotto':
        g = grotto_key(key)
        if g is not None:
            return g
    if THEME == 'mines':
        g = mines_key(key)
        if g is not None:
            return g
    g = water_key(key)
    if g is not None:
        return g
    if THEME == 'ruins':
        g = ruins_key(key)
        if g is not None:
            return g
    if THEME == 'cave':
        g = cave_key(key)
        if g is not None:
            return g
    k = key[0]
    if k == 'void':
        return TL.void()
    if k == 'face':
        _, kind, v = key
        if kind == 'bricks':
            return TL.bricks(100 + v)
        if kind == 'cracked':
            return TL.bricks(200, cracked=True)
        if kind == 'torch':
            return TL.torch(300)
        if kind == 'cobweb':
            return TL.cobweb(400, v)
        if kind == 'door':
            return TL.door(500)
    if k == 'top':
        _, n, e, s, w, v = key
        return TL.wall_top(n, e, s, w, 600 + v)
    if k == 'floor':
        _, fv, fseed, mossy, crack, shad = key
        g = TL.floor(fv, fseed)
        if mossy:
            TL.moss(g, fseed * 13 + fv)
        if crack:
            TL.crack(g, fseed * 5 + fv)
        if shad:
            TL.shadow(g, shad)
        return g
    if k == 'dooropen':
        return TL.door_open(500)
    if k == 'gate':
        return TL.gate(render_key(key[2]), key[1])
    if k == 'shrine':
        return TL.shrine(render_key(key[1]), gold=len(key) > 2)
    if k == 'brazier':
        return TL.brazier(key[1])
    if k == 'plate':
        return TL.plate()
    if k == 'block':
        return TL.block(key[1])
    if k == 'crystal':
        return TL.crystal(key[1])
    if k == 'sealed':
        return TL.sealed(key[1])
    if k == 'secret':
        return TL.secret(key[1])
    if k == 'plainfloor':
        return TL.plain_floor()
    if k == 'pillar':
        return TL.pillar_base(0)
    if k == 'ptop':
        return TL.pillar_top(render_key(key[1]))
    if k == 'sarc0':
        return TL.sarcophagus(0, 7)
    if k == 'sarc1':
        return TL.sarcophagus(1, 7)
    if k == 'stairs':
        return TL.stairs()
    if k == 'upstairs':
        return TL.upstairs()
    if k == 'obj':
        _, obj, base, s = key
        fl = render_key(base)
        if obj == 'urn':
            return TL.urn(fl)
        if obj == 'rubble':
            return TL.rubble(fl, s)
        if obj == 'bones':
            return TL.bones(fl, s)
        if obj == 'skull':
            return TL.skull(fl)
    raise ValueError(key)


def is_opaque_key(key):
    if key[0] in ('illusion', 'slit'):
        return True
    if key[0] == 'secret':
        return key[1] != 2
    return key[0] in ('face', 'top', 'void')


def map_class(key):
    """automap colour class: 0 none, 1 floor, 2 wall, 3 door, 4 gate, 5 stairs."""
    k = key[0]
    if k == 'void':
        return 0
    if k == 'face' and key[1] == 'door':
        return 3
    if k in ('face', 'top', 'illusion', 'slit'):      # (an illusion: the only wall you can walk into)
        return 2
    if k in ('gate', 'sealed') and not key[1]:
        return 4
    if k == 'secret':
        return 7
    if k in ('stairs', 'upstairs'):
        return 5
    if k == 'shrine':
        return 6
    if k in ('water', 'rapids', 'source') or (k == 'dbridge' and not key[1]):
        return 9
    if k in ('chasm', 'hidden'):
        return 10
    return 1


def is_solid_key(key):
    """0 = open, 1 = solid, 2 = only the bottom half is solid (column base),
    3 = still water, 4 = rushing water (both walls to walkers, open to arrows),
    5 = a shaft (the same, and a block or a cart pushed in fills it)."""
    k = key[0]
    if k in ('chasm', 'hidden'):
        return 5
    if k == 'source':
        return 3
    if k == 'barrier':
        return 1 if key[2] else 0
    if k in ('switch', 'slit'):
        return 1
    if k == 'spikes':
        return 0
    if k in ('pad', 'illusion', 'illrev'):
        return 0
    if k in ('rail', 'vent', 'cartpit', 'lbridge', 'beam', 'crumble', 'magma'):
        return 0
    if k in ('mirror', 'emitter', 'receptor'):
        return 1
    if k == 'cart':
        return 1
    if k == 'water':
        return 3
    if k == 'rapids':
        return 4
    if k == 'dbridge':
        return 0 if key[1] else 4
    if k == 'lever':
        return 1
    if k in ('bridge', 'sunk', 'ice'):
        return 0
    if k == 'pillar':
        return 2
    if k == 'gate':
        return 0 if key[1] else 1
    if k == 'sealed':
        return 0 if key[1] else 1
    if k == 'secret':
        return 0 if key[1] == 2 else 1
    if k in ('brazier', 'block', 'crystal', 'blksunk', 'blkrail'):
        return 1
    if k in ('dooropen', 'plate', 'plainfloor'):
        return 0
    if k in ('face', 'top', 'void', 'sarc0', 'sarc1', 'shrine'):
        return True
    if k == 'obj' and key[1] in ('urn', 'rubble', 'statue', 'crate', 'barrel', 'throne'):
        return True
    return False


# ------------------------------------------------------------------ font
FONT = {
    '0': [".XXX.", "X...X", "X..XX", "X.X.X", "XX..X", "X...X", ".XXX."],
    '1': ["..X..", ".XX..", "..X..", "..X..", "..X..", "..X..", ".XXX."],
    '2': [".XXX.", "X...X", "....X", "..XX.", ".X...", "X....", "XXXXX"],
    '3': [".XXX.", "X...X", "....X", "..XX.", "....X", "X...X", ".XXX."],
    '4': ["...X.", "..XX.", ".X.X.", "X..X.", "XXXXX", "...X.", "...X."],
    '5': ["XXXXX", "X....", "XXXX.", "....X", "....X", "X...X", ".XXX."],
    '6': ["..XX.", ".X...", "X....", "XXXX.", "X...X", "X...X", ".XXX."],
    '7': ["XXXXX", "....X", "...X.", "..X..", ".X...", ".X...", ".X..."],
    '8': [".XXX.", "X...X", "X...X", ".XXX.", "X...X", "X...X", ".XXX."],
    '9': [".XXX.", "X...X", "X...X", ".XXXX", "....X", "...X.", ".XX.."],
    '/': ["....X", "...X.", "...X.", "..X..", ".X...", ".X...", "X...."],
    'A': [".XXX.", "X...X", "X...X", "XXXXX", "X...X", "X...X", "X...X"],
    'B': ["XXXX.", "X...X", "X...X", "XXXX.", "X...X", "X...X", "XXXX."],
    'C': [".XXX.", "X...X", "X....", "X....", "X....", "X...X", ".XXX."],
    'D': ["XXXX.", "X...X", "X...X", "X...X", "X...X", "X...X", "XXXX."],
    'E': ["XXXXX", "X....", "X....", "XXXX.", "X....", "X....", "XXXXX"],
    'F': ["XXXXX", "X....", "X....", "XXXX.", "X....", "X....", "X...."],
    'G': [".XXX.", "X...X", "X....", "X.XXX", "X...X", "X...X", ".XXXX"],
    'H': ["X...X", "X...X", "X...X", "XXXXX", "X...X", "X...X", "X...X"],
    'I': [".XXX.", "..X..", "..X..", "..X..", "..X..", "..X..", ".XXX."],
    'K': ["X...X", "X..X.", "X.X..", "XX...", "X.X..", "X..X.", "X...X"],
    'L': ["X....", "X....", "X....", "X....", "X....", "X....", "XXXXX"],
    'M': ["X...X", "XX.XX", "X.X.X", "X.X.X", "X...X", "X...X", "X...X"],
    'N': ["X...X", "XX..X", "X.X.X", "X..XX", "X...X", "X...X", "X...X"],
    'O': [".XXX.", "X...X", "X...X", "X...X", "X...X", "X...X", ".XXX."],
    'P': ["XXXX.", "X...X", "X...X", "XXXX.", "X....", "X....", "X...."],
    'R': ["XXXX.", "X...X", "X...X", "XXXX.", "X.X..", "X..X.", "X...X"],
    'S': [".XXXX", "X....", "X....", ".XXX.", "....X", "....X", "XXXX."],
    'T': ["XXXXX", "..X..", "..X..", "..X..", "..X..", "..X..", "..X.."],
    'U': ["X...X", "X...X", "X...X", "X...X", "X...X", "X...X", ".XXX."],
    'V': ["X...X", "X...X", "X...X", "X...X", "X...X", ".X.X.", "..X.."],
    'W': ["X...X", "X...X", "X...X", "X.X.X", "X.X.X", "XX.XX", "X...X"],
    'Y': ["X...X", "X...X", ".X.X.", "..X..", "..X..", "..X..", "..X.."],
    'x': [".....", ".....", "X...X", ".X.X.", "..X..", ".X.X.", "X...X"],
    ' ': ["....."] * 7,
    'J': ["..XXX", "...X.", "...X.", "...X.", "...X.", "X..X.", ".XX.."],
    'Q': [".XXX.", "X...X", "X...X", "X...X", "X.X.X", "X..X.", ".XX.X"],
    'X': ["X...X", "X...X", ".X.X.", "..X..", ".X.X.", "X...X", "X...X"],
    'Z': ["XXXXX", "....X", "...X.", "..X..", ".X...", "X....", "XXXXX"],
    '+': [".....", "..X..", "..X..", "XXXXX", "..X..", "..X..", "....."],
    '-': [".....", ".....", ".....", "XXXXX", ".....", ".....", "....."],
    ':': [".....", "..X..", "..X..", ".....", "..X..", "..X..", "....."],
    '!': ["..X..", "..X..", "..X..", "..X..", "..X..", ".....", "..X.."],
    '.': [".....", ".....", ".....", ".....", ".....", "..X..", "..X.."],
    ',': [".....", ".....", ".....", ".....", "..X..", "..X..", ".X..."],
    "'": ["..X..", "..X..", ".X...", ".....", ".....", ".....", "....."],
}


def glyph(ch, fg, shadow, bg=0):
    """6x8 cell: 5x7 glyph at (0,0) with a drop shadow, background bg."""
    g = [[bg] * 6 for _ in range(8)]
    rows = FONT[ch]
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c == 'X' and g[y + 1][x + 1] == bg:
                g[y + 1][x + 1] = shadow
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c == 'X':
                g[y][x] = fg
    return g


# ------------------------------------------------------------------ panel
PW, PH = 320, 24
BAR_W, BAR_H = 48, 7


def build_panel():
    g = [[idx('ui0')] * PW for _ in range(PH)]

    def p(x, y, c):
        if 0 <= x < PW and 0 <= y < PH:
            g[y][x] = idx(c) if isinstance(c, str) else c

    def rect(x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                p(x, y, c)

    def frame(x0, y0, x1, y1):
        rect(x0, y0, x1, y1, 'ui1')
        for x in range(x0, x1 + 1):
            p(x, y0, 'ui4')
            p(x, y1, 'ui0')
        for y in range(y0, y1 + 1):
            p(x0, y, 'ui3')
            p(x1, y, 'ui0')
        p(x0, y0, 'ui5')

    def text(x, y, s, fg='txd', sh='ui0'):
        for i, ch in enumerate(s):
            gl = glyph(ch, idx(fg), idx(sh))
            for yy in range(8):
                for xx in range(6):
                    if gl[yy][xx]:
                        p(x + i * 6 + xx, y + yy, gl[yy][xx])

    def sprite(x, y, rows, m):
        for yy, row in enumerate(rows):
            for xx, ch in enumerate(row):
                if ch != '.':
                    p(x + xx, y + yy, m[ch])

    rect(0, 0, PW - 1, 0, 'ui3')
    rect(0, 1, PW - 1, 1, 'ui2')
    frame(2, 2, 121, 23)      # vitals
    frame(124, 2, 167, 23)    # equipment
    frame(170, 2, 317, 23)    # items
    text(6, 5, 'HP')
    text(6, 14, 'MP')
    for (bx, by), c in (((BARS['HP'][0], BARS['HP'][1]), 'hp1'), ((BARS['MP'][0], BARS['MP'][1]), 'mp1')):
        rect(bx - 1, by - 1, bx + BAR_W, by + BAR_H, 'ui0')
        rect(bx, by, bx + BAR_W - 1, by + BAR_H - 1, c)

    # equipment: two 18x18 slots
    for sx in (127, 147):
        rect(sx, 4, sx + 17, 21, 'ui0')
        rect(sx + 1, 5, sx + 16, 20, 'ui2')
        rect(sx + 1, 5, sx + 16, 5, 'ui3')
    sword = [
        "............WW",
        "...........WWw",
        "..........WWw.",
        ".........WWw..",
        "........WWw...",
        ".......WWw....",
        "......WWw.....",
        "..y..WWw......",
        "...yWWw.......",
        "....yw........",
        "...LLy........",
        "..LL..y.......",
        ".LL...........",
        "y.............",
    ]
    sprite(129, 6, sword, {'W': 'W', 'w': 'w', 'y': 'go3', 'L': 'L'})
    cx0, cy0 = 158, 11
    for y in range(5, 21):
        for x in range(148, 164):
            dx, dy = x - cx0, y - cy0
            d = (dx * dx + dy * dy) ** 0.5
            along = -dx * 0.7 + dy * 0.7
            across = abs(dx * 0.7 + dy * 0.7)
            if d < 2.6:
                p(x, y, 'fb3')
            elif d < 4.0:
                p(x, y, 'fb2')
            elif d < 5.2:
                p(x, y, 'fb1')
            elif 3 < along < 13 and across < (13 - along) * 0.35:
                p(x, y, 'fb1' if (x + y) % 3 else 'hp2')

    potion = ["..K4K..", "..K4K..", ".K112K.", "K11223K", "K11223K",
              "K11233K", "K12233K", ".K223K.", "..KKK.."]
    sprite(ICONS['POTH'][0], ICONS['POTH'][1], potion,
           {'K': 'ui0', '1': 'hp1', '2': 'hp2', '3': 'hp4', '4': 'wd2'})
    sprite(ICONS['POTM'][0], ICONS['POTM'][1], potion,
           {'K': 'ui0', '1': 'mp1', '2': 'mp2', '3': 'mp4', '4': 'wd2'})
    key = [".yyy.", "y...y", "y...y", ".yyy.", "..Y..", "..Y..", "..YY.", "..Y..", "..YY."]
    sprite(ICONS['KEYS'][0] + 1, ICONS['KEYS'][1], key, {'y': 'go3', 'Y': 'go2'})
    arrow = ["......ii", ".....wii", "....w..i", "...w....", "..w.....",
             "rw......", "rr......", "rrr....."]
    sprite(ICONS['ARROWS'][0], ICONS['ARROWS'][1] + 1, arrow, {'w': 'wd3', 'i': 'ir3', 'r': 'hp3'})
    gx, gy = ICONS['GOLD'][0] + 3, ICONS['GOLD'][1] + 4
    for yy in range(-4, 5):
        for xx in range(-4, 5):
            d = (xx * xx + yy * yy) ** 0.5
            if d < 3.3:
                p(gx + xx, gy + yy, 'go3' if xx + yy < 1 else 'go2')
            elif d < 4.5:
                p(gx + xx, gy + yy, 'go1')
    p(gx - 1, gy - 1, 'go4')
    return g


# icon top-left positions; numbers sit 10 px right of the icon
XT_LIST = []

# ------------------------------------------------------------------ story pages
import story as STORY
import story_font as SF
STORY_BUF = 0xC000                      # where the game expects a level's page
BOSS_OVL = 0xF400                       # where a level's boss code is loaded
VR_SFONT = 0x7D000                      # story font + initials (above the level tiles)
ST_TEXT_W = 296                         # line width in pixels (x 12 .. 308)
ST_LINE = 13                            # pixels between lines
ST_INDENT = SF.INIT_W + 4               # beside the illuminated initial
ST_TOP, ST_BOTTOM = 30, 148             # the text block is centred between these
SF_INITS = sorted({t[0] for _, t in STORY.PAGES + STORY.ENDING + [STORY.GAMEOVER]})


def sf_width(t):
    return sum(SF.width(c) + 1 for c in t)


def story_page(title, text, initial=True):
    """$5A, title x (2), lines, initial slot ($FF none), y0, title $FF,
    then per line: x, glyphs $FF"""
    enc = lambda t: bytes(SF.ORDER.index(c) for c in t) + b'\xff'
    init = text[0] if initial and text[0] in SF_INITS else None    # (journal pages: plain)
    words, lines, cur = (text[1:] if init else text).split(), [], ''
    lim = lambda n: ST_TEXT_W - (ST_INDENT if init and n < 2 else 0)
    for w in words:
        if cur and sf_width(cur + ' ' + w) > lim(len(lines)):
            lines.append(cur)
            cur = w
        else:
            cur = (cur + ' ' + w) if cur else w
    lines.append(cur)
    hgt = max(len(lines) * ST_LINE, SF.INIT_H + 2)
    assert ST_TOP + hgt <= ST_BOTTOM + 4, (title, len(lines))
    y0 = ST_TOP + (ST_BOTTOM - ST_TOP - hgt) // 2
    t = '~ %s ~' % title
    tx = (320 - sf_width(t)) // 2
    out = bytes([0x5A, tx & 255, tx >> 8, len(lines),
                 SF_INITS.index(init) if init else 0xFF, y0]) + enc(t)
    for i, ln in enumerate(lines):
        out += bytes([12 + (ST_INDENT if init and i < 2 else 0)]) + enc(ln)
    assert len(out) < 0x300, len(out)
    return out


VR_ENDPG = 0x3E000                      # the ending's pages (with the final level)
VR_NOTES = 0x3F900                      # the level's journal pages (Milestone 17)
VR_TUT = 0x3EC00                        # first-time help pages (Milestone 18), packed
NOTE_SLOT = 0x380
SECRETS = 0                             # secret walls and journal pages in the game
END_SLOT = 0x300


def credits_page(title, lines):
    """like story_page, but the lines centred and no initial; returns the page
    and the offsets of its figures ('0's) in order"""
    enc = lambda t: bytes(SF.ORDER.index(c) for c in t) + b'\xff'
    hgt = len(lines) * ST_LINE
    y0 = ST_TOP + (ST_BOTTOM - ST_TOP - hgt) // 2
    t = '~ %s ~' % title
    tx = (320 - sf_width(t)) // 2
    out = bytes([0x5A, tx & 255, tx >> 8, len(lines), 0xFF, y0]) + enc(t)
    figs = []
    for ln in lines:
        ln = ln.replace('NN', '%d' % SECRETS)
        out += bytes([(320 - sf_width(ln.replace('#', '0'))) // 2])
        for c in ln:
            if c == '#':
                figs.append(len(out))
                c = '0'
            out += bytes([SF.ORDER.index(c)])
        out += b'\xff'
    assert len(out) < END_SLOT
    return out, figs


def write_ending():
    """build/ending.bin (the pages, END_SLOT apart, for VRAM at VR_ENDPG) and
    build/ending.inc (where the credits' figures go)"""
    data = b''
    for title, text in STORY.ENDING:
        pg = story_page(title, text)
        data += pg + bytes(END_SLOT - len(pg))
    print('  secrets in the game: %d' % SECRETS)
    cr, figs = credits_page(*STORY.CREDITS)
    assert len(figs) == 13, figs        # h, mm, ss, gold (3), secrets (2), falls (3)
    data += cr
    with open(os.path.join(OUT, 'ending.bin'), 'wb') as f:
        f.write(data)
    with open(os.path.join(OUT, 'gameover.bin'), 'wb') as f:      # (in the main program)
        f.write(story_page(*STORY.GAMEOVER))
    L = ['; the ending (tools/story.py): its pages in VRAM, the credits last',
         'VR_ENDPG = $%06X' % VR_ENDPG, 'END_PAGES = %d' % (len(STORY.ENDING) + 1),
         'SF_DIGIT0 = %d' % SF.ORDER.index('0')]
    for name, off in zip(('END_H', 'END_M1', 'END_M0', 'END_S1', 'END_S0', 'END_G2', 'END_G1', 'END_G0',
                          'END_C1', 'END_C0', 'END_F2', 'END_F1', 'END_F0'), figs):
        L.append('%s = %d' % (name, off))
    tut, adr = b'', []
    for t, x in STORY.TUTORIAL:
        adr.append(VR_TUT + len(tut))
        tut += story_page(t, x)
    assert len(tut) <= 0x400, len(tut)          # (to $3F000, the levels' kept state)
    with open(os.path.join(OUT, 'tutorial.bin'), 'wb') as f:
        f.write(tut)
    L.append('pg_lo dta <$%06X, <$%06X, <$%06X, <$%06X, <$%06X' % (VR_NOTES, VR_NOTES + NOTE_SLOT, *adr))
    L.append('pg_mid dta >$%06X, >$%06X, >$%06X, >$%06X, >$%06X' % (VR_NOTES, VR_NOTES + NOTE_SLOT, *adr))
    with open(os.path.join(OUT, 'ending.inc'), 'w') as f:
        f.write('\n'.join(L) + '\n')


def write_story_font():
    """the font and initials sheet (VRAM, VR_SFONT) and its tables"""
    data = SF.sheet()
    init_base = len(data)
    for ch in SF_INITS:
        for row in SF.initial(ch):
            data += bytes(row)
    assert VR_SFONT + len(data) <= 0x80000
    with open(os.path.join(OUT, 'sfont.bin'), 'wb') as f:
        f.write(data)
    L = ['; story font (tools/story_font.py): sheet at VR_SFONT, 8 x 12 cells',
         'VR_SFONT = $%06X' % VR_SFONT, 
         'SF_INIT_W = %d' % SF.INIT_W, 'SF_INIT_H = %d' % SF.INIT_H,
         'sfw     dta %s' % ','.join(str(min(SF.width(c), SF.CELL_W - 1)) for c in SF.ORDER),
         'sfa     dta %s' % ','.join(str(SF.width(c) + 1) for c in SF.ORDER)]
    addrs = [VR_SFONT + init_base + i * SF.INIT_W * SF.INIT_H for i in range(len(SF_INITS))]
    L.append('sfi_lo  dta %s' % ','.join(str(a & 255) for a in addrs))
    L.append('sfi_mid dta %s' % ','.join(str((a >> 8) & 255) for a in addrs))
    L.append('sfi_hi  dta %s' % ','.join(str(a >> 16) for a in addrs))
    pr = 'Press fire'
    L.append('SF_PROMPT_X = %d' % (308 - sf_width(pr)))
    L.append('sf_prompt dta %s,$FF' % ','.join(str(SF.ORDER.index(c)) for c in pr))
    with open(os.path.join(OUT, 'sfont.inc'), 'w') as f:
        f.write('\n'.join(L) + '\n')
    print('  story font: %d glyphs, %d initials, %d bytes of VRAM' % (len(SF.ORDER), len(SF_INITS), len(data)))


# glyph order in font.bin: digits, '/', space, then letters and punctuation
GLYPHS = '0123456789/ ' + 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' + "+-:!.,'"

# short messages shown across the panel's equipment and item sections
MESSAGES = [
    ('KEY', 'FOUND A KEY'),
    ('GOLD', '+10 GOLD'),
    ('POTION', 'FOUND A HEALTH POTION'),
    ('MANA', 'FOUND A MANA POTION'),
    ('ARROWS', '+5 ARROWS'),
    ('SP0', 'LEARNED NEW SPELL: FIREBALL'),
    ('SP1', 'LEARNED NEW SPELL: HEAL'),
    ('SP2', 'LEARNED NEW SPELL: FROST'),
    ('SP3', 'LEARNED NEW SPELL: SHIELD'),
    ('SP4', 'LEARNED NEW SPELL: LIGHTNING'),
    ('SP5', 'LEARNED NEW SPELL: REVEAL'),
    ('SHRINE', 'CHECKPOINT SET. FULLY RESTORED'),
    ('UNLOCK', 'THE GATE UNLOCKS'),
    ('LOCKED', 'LOCKED. YOU NEED A KEY'),
    ('NOMANA', 'NOT ENOUGH MANA'),
    ('NOARROWS', 'OUT OF ARROWS'),
    ('DRANKHP', 'HEALTH RESTORED'),
    ('DRANKMP', 'MANA RESTORED'),
    ('NOPOTION', 'NO POTION LEFT'),
    ('SHRINE2', 'CHECKPOINT SET'),
    ('SECRET', 'A HIDDEN PASSAGE IS REVEALED'),
    ('SEALED', 'THE GATE IS SEALED BY MAGIC'),
    ('UNSEAL', 'THE SEAL BREAKS'),
    ('BRIDGE', 'THE DRAWBRIDGE COMES DOWN'),
    ('STILLW', 'FROST COULD FREEZE THIS WATER'),
    ('RUSHW', 'THE CURRENT IS FAR TOO STRONG'),
    ('CHASM', 'A DEEP SHAFT: FILL IT TO CROSS'),
    ('STEAM', 'SCALDING STEAM: TRY A SHIELD'),
    ('FILL', 'THE CART FILLS THE SHAFT'),
    ('CRASH', 'THE CART SMASHES THROUGH'),
    ('BEAM', 'THE LIGHT OPENS THE WAY'),
    ('ABYSS', 'DARKNESS... OR A HIDDEN WAY'),
    ('LBRIDGE', 'A BRIDGE OF LIGHT APPEARS'),
    ('LAVA', 'FROST COULD COOL THIS LAVA'),
    ('FLAVA', 'THE LAVA FLOWS TOO FAST TO COOL'),
    ('TIDE', 'THE LAVA IS RISING!'),
    ('SERP', 'THE FLAME SERPENT STIRS!'),
    ('SVDEAD', 'THE FLAME SERPENT IS SLAIN'),
    ('ILLU', 'FALSE WALLS STAND REVEALED'),
    ('BLOCK', 'BLOCKED! STRIKE AFTER IT SWINGS'),
    ('SLITS', 'A SHIELD TURNS ARROWS ASIDE'),
    ('CAPT', 'THE KNIGHT CAPTAIN ADVANCES!'),
    ('STAG', 'STAGGERED! STRIKE NOW!'),
    ('CPDEAD', 'THE KNIGHT CAPTAIN FALLS'),
    ('SORC', 'THE SHADOW SORCERER RISES!'),
    ('WRED', 'RED WARD: FIRE WILL BREAK IT'),
    ('WBLUE', 'BLUE WARD: FROST WILL BREAK IT'),
    ('WGOLD', 'GOLD WARD: LIGHTNING BREAKS IT'),
    ('WBREAK', 'THE WARD SHATTERS! STRIKE!'),
    ('SHADOW', 'HE RISES AS A SHADOW!'),
    ('SRDEAD', 'THE SHADOW SORCERER IS NO MORE'),
    ('GLOST', 'THE SHRINE TAKES ITS OFFERING'),
    ('EQ0', 'FOUND A STEEL SWORD'),
    ('EQ1', 'FOUND REINFORCED ARMOR'),
    ('EQ2', 'SMALL AMULET: MAX MANA 30'),
    ('EQ3', 'HEART OF STONE: MAX HEALTH +25'),
    ('EQ4', 'FOUND ENCHANTED CHAINMAIL'),
    ('EQ5', 'LARGE AMULET: MAX MANA 45'),
    ('EQ6', 'FOUND THE RUNIC SWORD!'),
    ('EQ7', 'FOUND THE SILVER SWORD'),
    ('EQ8', 'FOUND SCALE MAIL'),
    ('FULL', 'YOU CANNOT CARRY ANY MORE'),
    ('PAUSED', 'PAUSED: PRESS P OR START'),
    ('JPG', 'JOURNAL PAGES 0/0'),                   # (the automap fills in the figures)
    ('NOPAGES', 'NO JOURNAL PAGES FOUND HERE'),
    ('STAIRSH', 'A STAIR DOWN: STEP ON IT'),
    ('AMBUSH', 'AMBUSH! THE WAY OUT IS SEALED'),
    ('UNSEAL2', 'THE WAY OUT OPENS'),
    ('REWARD', 'THE ROOM IS CLEAR: A REWARD!'),
    ('POISON', 'POISONED! HEAL OR POTION CURES'),
    ('QUEEN', 'THE SPORE QUEEN AWAKENS!'),
    ('QDEAD', 'THE SPORE QUEEN IS DESTROYED'),
    ('IRON', 'THE IRON GUARDIAN STIRS!'),
    ('IRONX', 'TOO MUCH IRON: TRY LIGHTNING'),
    ('OVERL', 'OVERLOADED! STRIKE NOW!'),
    ('IRDEAD', 'THE IRON GUARDIAN FALLS'),
    ('STAIRS', 'THE WAY DOWN: TO BE CONTINUED'),
    ('LV0', 'LEVEL 1: THE FORGOTTEN CRYPT'),
    ('LV1', 'LEVEL 2: THE FUNGAL CAVERNS'),
    ('LV2', 'LEVEL 3: THE SUNKEN RUINS'),
    ('LV3', 'LEVEL 4: THE ABANDONED MINES'),
    ('LV4', 'LEVEL 5: THE CRYSTAL GROTTO'),
    ('LV5', 'LEVEL 6: THE BURNING DEPTHS'),
    ('LV6', "LEVEL 7: SORCERER'S LABYRINTH"),
    ('LV7', 'LEVEL 8: THE OBSIDIAN FORTRESS'),
    ('LV8', 'LEVEL 9: THE OBSIDIAN THRONE'),
]
MSG_X0, MSG_X1 = 124, 317

# inventory screen text (I key)
INV_TEXTS = [
    ('TITLE', 'INVENTORY'), ('IRON', 'IRON SWORD'), ('STEEL', 'STEEL SWORD'),
    ('BOW', 'HUNTING BOW'), ('DMG', 'DMG'), ('DEF', 'DEF'),
    ('CLOTH', 'LEATHER ARMOR'), ('REINF', 'REINFORCED ARMOR'),
    ('NOAMU', 'NO AMULET'), ('AMULET', 'SMALL AMULET'), ('PLUSMP', '+10 MAX MP'),
    ('LAMULET', 'LARGE AMULET'), ('PLUSMP2', '+25 MAX MP'), ('CHAIN', 'ENCHANTED CHAINMAIL'), ('RUNIC', 'RUNIC SWORD'), ('SILVER', 'SILVER SWORD'), ('SCALE', 'SCALE MAIL'),
    ('SPELLS', 'SPELLS'), ('MP', 'MP'), ('UNK', '- - -'), ('CLOSE', 'I OR FIRE: CLOSE'),
    ('SP0', 'FIREBALL'), ('SP1', 'HEAL'), ('SP2', 'FROST'), ('SP3', 'SHIELD'),
    ('SP4', 'LIGHTNING'), ('SP5', 'REVEAL'), ('FIRE', 'PRESS FIRE'),
    ('TRADER', 'SHRINE OFFERING'), ('HPOT', 'HEALING POTION'), ('MPOT', 'MANA POTION'),
    ('ARR10', '10 ARROWS'), ('LEAVE', 'LEAVE'), ('HAVE', 'HAVE'), ('PRICE', 'OFFER'),
    ('YGOLD', 'YOUR GOLD'), ('TRHELP', 'UP/DOWN: CHOOSE   FIRE: OFFER'),
]       # banner spans these panel columns


def write_msgs_inc():
    L = ['; generated message strings (glyph indices, $FF ends)']
    for i, (k, _) in enumerate(MESSAGES):
        L.append('MSG_%s = %d' % (k, i))
    L.append('NGLYPHS = %d' % len(GLYPHS))
    L.append('msg_lo dta %s' % ','.join('<mtxt_%s' % k for k, _ in MESSAGES))
    L.append('msg_hi dta %s' % ','.join('>mtxt_%s' % k for k, _ in MESSAGES))
    xs = []
    for k, text in MESSAGES:
        assert len(text) * 6 <= MSG_X1 - MSG_X0 - 4, text
        xs.append(MSG_X0 + (MSG_X1 - MSG_X0 + 1 - len(text) * 6) // 2)
        L.append('mtxt_%s dta %s,$FF' % (k, ','.join(str(GLYPHS.index(c)) for c in text)))
    L.append('msg_x dta %s' % ','.join(str(x) for x in xs))
    for i, (k, _) in enumerate(INV_TEXTS):
        L.append('ITX_%s = %d' % (k, i))
    L.append('itx_lo dta %s' % ','.join('<itxt_%s' % k for k, _ in INV_TEXTS))
    L.append('itx_hi dta %s' % ','.join('>itxt_%s' % k for k, _ in INV_TEXTS))
    for k, text in INV_TEXTS:
        L.append('itxt_%s dta %s,$FF' % (k, ','.join(str(GLYPHS.index(c)) for c in text)))
    with open(os.path.join(OUT, 'msgs.inc'), 'w') as f:
        f.write('\n'.join(L) + '\n')


ICONS = {
    'POTH': (175, 4), 'KEYS': (223, 4), 'GOLD': (271, 4),
    'POTM': (175, 13), 'ARROWS': (223, 13),
}
NUMBERS = {
    'HP': (73, 5),     # "200/200" = 7 chars, ends at x 115
    'MP': (73, 14),
}
for k, (x, y) in ICONS.items():
    NUMBERS[k] = (x + 10, y + 1)
BARS = {'HP': (20, 5, BAR_W, BAR_H), 'MP': (20, 14, BAR_W, BAR_H)}


# ------------------------------------------------------------------ main
def flatten(g):
    return bytes(v for row in g for v in row)


DIRS = {'down': 0, 'up': 1, 'left': 2, 'right': 3}
MAP_SCALE = 2


VIS_R = 7.5


def write_vis_inc():
    """Visibility offsets around the heroine, nearest first, each with the tile one step
    back towards her (its 'parent'): a tile is seen if its parent is seen and clear."""
    # beyond VIS_R a ring of one more tile shows walls only, so the edge of what
    # she can see is closed off by rock instead of single stray wall tiles
    offs = []
    RR = VIS_R + 1
    R = int(RR)
    for dy in range(-R, R + 1):
        for dx in range(-R, R + 1):
            if dx * dx + dy * dy <= RR * RR:
                offs.append((dx, dy))
    offs.sort(key=lambda o: (o[0] ** 2 + o[1] ** 2, o))
    index = {o: i for i, o in enumerate(offs)}
    par = []
    for (dx, dy) in offs:
        if (dx, dy) == (0, 0):
            par.append(255)
            continue
        # step one tile back along the line to the heroine
        n = max(abs(dx), abs(dy))
        px = round(dx * (n - 1) / n)
        py = round(dy * (n - 1) / n)
        p = index[(int(px), int(py))]
        assert p < index[(dx, dy)]
        par.append(p)
    # stricter checks so sight stops at walls: the line also passes the 'other'
    # rounding of the step back (p2), and a diagonal step needs one of the two
    # tiles beside it clear (no squeezing between walls that touch at corners)
    p2, da, db, fl = [], [], [], []
    for i, (dx, dy) in enumerate(offs):
        f, q2, qa, qb = 0, 255, 255, 255
        if (dx, dy) != (0, 0):
            n = max(abs(dx), abs(dy))
            fx, fy = dx * (n - 1) / n, dy * (n - 1) / n
            a = (int(math.floor(fx + 0.5)), int(math.floor(fy + 0.5)))
            b = (int(math.ceil(fx - 0.5)), int(math.ceil(fy - 0.5)))
            if b != a and b in index and index[b] < i:
                f |= 1
                q2 = index[b]
            pdx, pdy = offs[par[i]]
            sx, sy = dx - pdx, dy - pdy
            if sx and sy:
                f |= 2
                A, B = index.get((pdx + sx, pdy)), index.get((pdx, pdy + sy))
                qa = A if A is not None and A < i else 255
                qb = B if B is not None and B < i else 255
        p2.append(q2); da.append(qa); db.append(qb); fl.append(f)
    with open(os.path.join(OUT, 'vis.inc'), 'w') as f:
        f.write('NVIS = %d\n' % len(offs))
        f.write('NVIS_IN = %d\n' % sum(1 for dx, dy in offs if dx * dx + dy * dy <= VIS_R * VIS_R))
        f.write('NVIS_B = %d\n' % sum(1 for dx, dy in offs if dx * dx + dy * dy <= 2.5 * 2.5))  # (blinded)
        f.write('vis_dx dta %s\n' % ','.join(str(d & 255) for d, _ in offs))
        f.write('vis_dy dta %s\n' % ','.join(str(d & 255) for _, d in offs))
        f.write('vis_par dta %s\n' % ','.join(str(p) for p in par))
        f.write('vis_fl dta %s\n' % ','.join(str(v) for v in fl))
        f.write('vis_p2 dta %s\n' % ','.join(str(v) for v in p2))
        f.write('vis_da dta %s\n' % ','.join(str(v) for v in da))
        f.write('vis_db dta %s\n' % ','.join(str(v) for v in db))
    print('visibility offsets:', len(offs))


def write_rooms_inc(compiled, grids, door_list, start, shrine_list, obj_list, special, mapfile):
    """Room tables for the game: maps, exits, doors, spawns, pickups, automap origins."""
    n = len(compiled)
    allx = [spec['world'][0] for spec in RM.ROOMS] + [spec['world'][0] + len(spec['map'][0]) for spec in RM.ROOMS]
    ally = [spec['world'][1] for spec in RM.ROOMS] + [spec['world'][1] + len(spec['map']) for spec in RM.ROOMS]
    ww, wh = max(allx) - min(allx), max(ally) - min(ally)
    mx0 = (320 - ww * MAP_SCALE) // 2 - min(allx) * MAP_SCALE
    my0 = (168 - wh * MAP_SCALE) // 2 - min(ally) * MAP_SCALE
    L = []

    def tab(name, vals):
        L.append('%s dta %s' % (name, ','.join(str(v) for v in vals) if vals else '0'))
    ex, dr, sp, pk = [], [], [], []
    dr_room = []
    ex_first, dr_first, sp_first, pk_first = [], [], [], []
    expl_off = []
    total = 0
    for r, (spec, c) in enumerate(zip(RM.ROOMS, compiled)):
        W, H, _, padx, pady = c
        expl_off.append(total)
        total += W * H
        ex_first.append(len(ex))
        for (tx, ty), dest, (dx, dy), d in spec['exits']:
            dW, dH, _, dpx, dpy = compiled[dest]
            ex.append((tx + padx, ty + pady, dest, (dx + dpx) * 16, (dy + dpy) * 16 - 8, DIRS[d]))
        dr_first.append(len(dr))
        for (rr, x, y, kind, open_id, rev_id) in door_list:
            if rr == r:
                dr.append((x, y, kind, open_id, rev_id))
                dr_room.append(r)
        sp_first.append(len(sp))
        for spn in spec['spawns']:
            tx, ty = spn[0], spn[1]
            kind = level_kinds(RM).index(spn[2] if len(spn) > 2 else 'skel')
            sp.append(((tx + padx) * 16, (ty + pady) * 16 - 8, kind))
        pk_first.append(len(pk))
        for (tx, ty), kind in spec['pickups']:
            kind, _, arg = kind.partition(':')
            pk.append((tx + padx, ty + pady,
                       {'key': 0, 'gold': 1, 'potion': 2, 'mana': 3, 'arrows': 4, 'tome': 5,
                        'equip': 6, 'note': 7}[kind],
                       int(arg or 0) + (8 if kind == 'note' else 0)))
        assert len(spec['spawns']) <= 3
    ex_first.append(len(ex)); dr_first.append(len(dr)); sp_first.append(len(sp)); pk_first.append(len(pk))
    L.append('; generated room tables')
    L.append('NROOMS = %d' % n)
    L.append('NDOORS = %d' % len(dr))
    L.append('NPICKUPS = %d' % len(pk))
    L.append('EXPLORED_BYTES = %d' % total)
    L.append('START_ROOM = %d' % RM.START_ROOM)
    L.append('START_X = %d\nSTART_Y = %d' % (start[0] * 16, start[1] * 16 - 8))
    # the level's boss: arena room, sprite position (40x36, feet on the tile), its seal
    boss = getattr(RM, 'BOSS', None)
    if boss:
        br, (btx, bty) = boss['room'], boss['pos']
        bpx, bpy = compiled[br][3], compiled[br][4]
        seal = [i for i, d in enumerate(door_list) if d[0] == br and d[3] == 3]
        assert len(seal) == 1, seal
        L.append('BOSS_ROOM = %d\nBOSS_X = %d\nBOSS_Y = %d\nBOSS_DOOR = %d' %
                 (br, (btx + bpx) * 16 + 8 - 20, (bty + bpy) * 16 + 16 - 34, seal[0]))
    else:
        L.append('BOSS_ROOM = 255\nBOSS_X = 0\nBOSS_Y = 0\nBOSS_DOOR = 0')
    tab('room_w', [c[0] for c in compiled])
    tab('room_h', [c[1] for c in compiled])
    # room maps live in VRAM (VR_MAPS), explored flags are archived in VRAM (VR_EXPA)
    VR_MAPS, VR_EXPA = 0x38000, 0x3C000
    assert total <= 0x2000, 'explored flags would reach the ending pages (VR_ENDPG)'
    assert total <= 0x4000
    assert total <= 0x4000, total
    moff = list(expl_off)          # one byte per tile, same layout as explored
    tab('room_mv0', [(VR_MAPS + o) & 255 for o in moff])
    tab('room_mv1', [((VR_MAPS + o) >> 8) & 255 for o in moff])
    tab('room_mv2', [(VR_MAPS + o) >> 16 for o in moff])
    tab('room_ev0', [(VR_EXPA + o) & 255 for o in expl_off])
    tab('room_ev1', [((VR_EXPA + o) >> 8) & 255 for o in expl_off])
    tab('room_ev2', [(VR_EXPA + o) >> 16 for o in expl_off])
    L.append('VR_MAPS = $%06X' % VR_MAPS)
    L.append('VR_EXPA = $%06X' % VR_EXPA)
    L.append('MAXROOMBYTES = %d' % max(c[0] * c[1] for c in compiled))
    mxs = [mx0 + (spec['world'][0] - c[3]) * MAP_SCALE for spec, c in zip(RM.ROOMS, compiled)]
    mys = [my0 + (spec['world'][1] - c[4]) * MAP_SCALE for spec, c in zip(RM.ROOMS, compiled)]
    assert all(0 <= v < 512 for v in mxs) and all(0 <= v < 256 for v in mys), (mxs, mys)
    tab('room_mx_lo', [v & 255 for v in mxs])
    tab('room_mx_hi', [v >> 8 for v in mxs])
    tab('room_my', mys)
    tab('ex_first', ex_first)
    tab('ex_tx', [e[0] for e in ex]); tab('ex_ty', [e[1] for e in ex]); tab('ex_room', [e[2] for e in ex])
    tab('ex_hxl', [e[3] & 255 for e in ex]); tab('ex_hxh', [e[3] >> 8 for e in ex])
    tab('ex_hyl', [e[4] & 255 for e in ex]); tab('ex_hyh', [e[4] >> 8 for e in ex])
    tab('ex_dir', [e[5] for e in ex])
    tab('dr_first', dr_first)
    tab('dr_tx', [d[0] for d in dr]); tab('dr_ty', [d[1] for d in dr])
    tab('dr_kind', [d[2] for d in dr]); tab('dr_open', [d[3] for d in dr])
    tab('dr_rev', [d[4] for d in dr])
    # mechanisms: each object works the nearest sealed gate / drawbridge in its room
    obs = sorted(obj_list)
    ob_first = [sum(1 for o in obs if o[0] < r) for r in range(n)] + [len(obs)]
    def target(o):
        r, x, y = o[0], o[1], o[2]
        best = None
        for i, d in enumerate(dr):
            if d[2] in (3, 4) and dr_room[i] == r:
                dist = abs(d[0] - x) + abs(d[1] - y)
                if best is None or dist < best[0]:
                    best = (dist, i)
        assert best, o
        return best[1]
    L.append('NOBJS = %d' % max(1, len(obs)))
    tab('ob_first', ob_first)
    tab('ob_tx', [o[1] for o in obs]); tab('ob_ty', [o[2] for o in obs])
    tab('ob_kind', [o[3] for o in obs]); tab('ob_lit', [o[4] for o in obs])
    tab('ob_target', [target(o) for o in obs])
    for k_, v_ in special.items():
        L.append('%s = %d' % (k_, v_))
    tab('sp_first', sp_first)
    tab('spn_xl', [p[0] & 255 for p in sp]); tab('spn_xh', [p[0] >> 8 for p in sp])
    tab('spn_yl', [p[1] & 255 for p in sp]); tab('spn_yh', [p[1] >> 8 for p in sp])
    tab('spn_type', [p[2] for p in sp])
    tab('pk_first', pk_first)
    tab('pk_tx', [p[0] for p in pk]); tab('pk_ty', [p[1] for p in pk]); tab('pk_type', [p[2] for p in pk])
    tab('pk_arg', [p[3] for p in pk])
    sh_first = []
    for r in range(n):
        sh_first.append(sum(1 for s_ in shrine_list if s_[0] < r))
    sh_first.append(len(shrine_list))
    srt = sorted(shrine_list)
    L.append('NSHRINES = %d' % len(srt))
    tab('sh_first', sh_first)
    tab('sh_tx', [x for _, x, _ in srt]); tab('sh_ty', [y for _, _, y in srt])
    with open(mapfile, 'wb') as f:
        for g in grids:
            for row in g:
                f.write(bytes(row))
    print('  rooms:', [(c[0], c[1]) for c in compiled], 'doors', len(dr), 'pickups', len(pk),
          'explored bytes', total, 'map origin', mx0, my0)
    return L


LEVEL_RAM = 0x7800
LSPR_BASE, LSPR_N, VR_LSPR = 176, 50, 0x6A000     # level sprite ids / VRAM
MAXR, MAXEX, MAXDR, MAXSP, MAXPK, MAXOBJ, MAXSH = 18, 36, 16, 48, 32, 16, 16
NTILE = 192                             # tile ids a level may use (tables sized to it)
HDR = [('lv_nrooms', 1), ('lv_ndoors', 1), ('lv_npickups', 1), ('lv_nobjs', 1), ('lv_nshrines', 1),
       ('lv_start_room', 1), ('lv_start_x', 2), ('lv_start_y', 2), ('lv_expbytes', 2),
       ('lv_tile_floor', 1), ('lv_tile_plate', 1), ('lv_tile_block', 1), ('lv_tile_blockplate', 1),
       ('lv_index', 1), ('lv_mus_len', 1), ('lv_mus_step', 1), ('lv_respawn', 2), ('lv_cloud', 1),
       ('lv_boss_room', 1), ('lv_boss_x', 2), ('lv_boss_y', 2), ('lv_boss_door', 1),
       ('lv_boss_spr', 1), ('lv_boss_minion', 1), ('lv_boss_hp', 1),
       ('lv_tile_ice', 1), ('lv_tile_icecr', 1), ('lv_tile_sunk', 1), ('lv_tile_blksunk', 1),
       ('lv_hooks', 1), ('lv_xs', 1), ('lv_xt', 16), ('lv_final', 1),
       ('lv_upst', 1), ('lv_dn_room', 1), ('lv_dn_x', 2), ('lv_dn_y', 2),
       ('lv_amb', 2), ('lv_tile_seal', 1)]
TABLES = ([(t, MAXR) for t in ('room_w', 'room_h', 'room_mv0', 'room_mv1', 'room_mv2', 'room_ev0',
                               'room_ev1', 'room_ev2', 'room_mx_lo', 'room_mx_hi', 'room_my')]
          + [(t, MAXR + 1) for t in ('ex_first', 'dr_first', 'sp_first', 'pk_first', 'ob_first', 'sh_first')]
          + [(t, MAXEX) for t in ('ex_tx', 'ex_ty', 'ex_room', 'ex_hxl', 'ex_hxh', 'ex_hyl', 'ex_hyh', 'ex_dir')]
          + [(t, MAXDR) for t in ('dr_tx', 'dr_ty', 'dr_kind', 'dr_open', 'dr_rev')]
          + [(t, MAXSP) for t in ('spn_xl', 'spn_xh', 'spn_yl', 'spn_yh', 'spn_type')]
          + [(t, MAXPK) for t in ('pk_tx', 'pk_ty', 'pk_type', 'pk_arg')]
          + [(t, MAXOBJ) for t in ('ob_tx', 'ob_ty', 'ob_kind', 'ob_lit', 'ob_target')]
          + [(t, MAXSH) for t in ('sh_tx', 'sh_ty')]
          + [(t, NTILE) for t in ('solid_tab', 'fg_tab', 'fg_base', 'opaque_tab', 'mapclass')]
          + [('pal_data', 768), ('mus_notes', 32), ('mus_mel', 64), ('mus_bass', 64)]
          + [(t, 8) for t in ('ty_hp', 'ty_dmg', 'ty_spdw', 'ty_spdf', 'ty_wind', 'ty_strk', 'ty_cool',
                              'ty_ytop', 'ty_swalk', 'ty_sdead', 'ty_swhite', 'ty_sred', 'ty_sblue',
                              'ty_ai', 'ty_lunge', 'ty_poison', 'ty_refl', 'ty_shot', 'ty_fres')]
          + [(t, LSPR_N) for t in ('lspr_lo', 'lspr_mid', 'lspr_hi', 'lspr_w', 'lspr_h', 'lspr_dy')])


def block_layout():
    off, out = 0, []
    for name, size in HDR + TABLES:
        out.append((name, off, size))
        off += size
    assert off <= 0x1800, off
    return out, off


def write_level_inc():
    lay, size = block_layout()
    with open(os.path.join(OUT, 'level.inc'), 'w') as f:
        f.write('; generated: the level block, copied to LEVEL_RAM for each level\n')
        f.write('LEVEL_RAM = $%04X\nLEVEL_SIZE = %d\n' % (LEVEL_RAM, size))
        f.write('MAXROOMS = %d\nMAXDOORS = %d\nMAXPICKUPS = %d\nMAXOBJS = %d\nMAXSHRINES = %d\n'
                % (MAXR, MAXDR, MAXPK, MAXOBJ, MAXSH))
        f.write('VR_MAPS = $038000\nVR_EXPA = $03C000\n')
        for name, off, _ in lay:
            f.write('%s = LEVEL_RAM+%d\n' % (name, off))


def level_palette(mod):
    pal = list(PAL)
    for name, hexc in getattr(mod, 'PALETTE', {}).items():
        i = idx(name)
        r, g, b = hx(hexc)
        pal[i] = (r, g, b)
        lum = 0.30 * r + 0.59 * g + 0.11 * b
        k = 0.32
        pal[128 + i] = (int((r * 0.6 + lum * 0.4) * k), int((g * 0.6 + lum * 0.4) * k),
                        int(min(255, (b * 0.6 + lum * 0.4) * k * 1.25)))
    return bytes(c for rgb in pal for c in rgb)


def core_sheet():
    """sprites every level shares (hero, effects, items, crypt creatures)"""
    sheet = []
    for d in hero_art.frames():
        for fr in d:
            sheet.append(('walk', fr))
    sheet += combat_art.sprites()
    import m4_art
    sheet += m4_art.sprites()
    import m5_art
    sheet += m5_art.sprites()
    import diag_art
    sheet += diag_art.sprites()
    import m6_art                       # the poison crawler: in every level
    sheet += m6_art.crawler_sprites()
    return sheet


_CORE_NAMES = None


def core_id(name):
    global _CORE_NAMES
    if _CORE_NAMES is None:
        _CORE_NAMES = [n for n, _ in core_sheet()]
    return _CORE_NAMES.index(name)



# every creature the game knows.  'spr' names a sprite set: core sprites
# (crypt creatures) or the level's own sprites (loaded with the level).
#   ai: 0 melee, 1 archer, 2 spore beast    lunge: extra px per strike frame
#   poison: ticks of poison a hit leaves    ytop: top of the hit box
KIND_DEFS = {
    'skel':    dict(walk='skel0', white='skelwhite0', red='skelred0', blue='skelblue0', dead='bones',
                    ai=0, lunge=0, poison=0, ytop=2),
    'rat':     dict(walk='rat0', white='ratwhite0', red='ratred0', blue='ratblue0', dead='ratdead',
                    ai=0, lunge=1, poison=0, ytop=12),
    'archer':  dict(walk='arc0', white='arcwhite0', red='arcred0', blue='arcblue0', dead='bones',
                    ai=1, lunge=0, poison=0, ytop=2),
    'crawler': dict(walk='crawler0', white='crawlerwhite0', red='crawlerred0', blue='crawlerblue0',
                    dead='crawlerdead', ai=0, lunge=0, poison=8, ytop=10),
    'beast':   dict(walk='beast0', white='beastwhite0', red='beastred0', blue='beastblue0',
                    dead='beastdead', ai=2, lunge=0, poison=0, ytop=2),
    'guardian': dict(walk='guard0', white='guardwhite0', red='guardred0', blue='guardblue0',
                     dead='guarddead', ai=0, lunge=0, poison=0, ytop=0),
    'lurker':  dict(walk='lurk0', white='lurkwhite0', red='lurkred0', blue='lurkblue0',
                    dead='lurkdead', ai=3, lunge=0, poison=0, ytop=2),
    'bat':     dict(walk='bat0', white='batwhite0', red='batred0', blue='batblue0',
                    dead='batdead', ai=4, lunge=0, poison=0, ytop=4),
    'golem':   dict(walk='golem0', white='golemwhite0', red='golemred0', blue='golemblue0',
                    dead='golemdead', ai=0, lunge=0, poison=0, ytop=0),
    'wisp':    dict(walk='wisp0', white='wispwhite0', red='wispred0', blue='wispblue0',
                    dead='wispdead', ai=1, lunge=0, poison=0, ytop=4, shot=6),   # (a blinding bolt)
    'cguard':  dict(walk='cguard0', white='cguardwhite0', red='cguardred0', blue='cguardblue0',
                    dead='cguarddead', ai=0, lunge=0, poison=0, ytop=0, refl=1),
    'imp':     dict(walk='imp0', white='impwhite0', red='impred0', blue='impblue0',
                    dead='impdead', ai=1, lunge=0, poison=0, ytop=2, shot=5, fres=1),
    'mage':    dict(walk='mage0', white='magewhite0', red='magered0', blue='mageblue0',
                    dead='magedead', ai=1, lunge=0, poison=0, ytop=0, shot=5),
    'spirit':  dict(walk='spirit0', white='spiritwhite0', red='spiritred0', blue='spiritblue0',
                    dead='spiritdead', ai=4, lunge=0, poison=0, ytop=2),
    'lbeast':  dict(walk='lbeast0', white='lbeastwhite0', red='lbeastred0', blue='lbeastblue0',
                    dead='lbeastdead', ai=0, lunge=0, poison=0, ytop=6, fres=1),
    # refl 2: a knight's shield, raised once struck, lowered while it swings
    'knight':  dict(walk='knight0', white='knightwhite0', red='knightred0', blue='knightblue0',
                    dead='knightdead', ai=0, lunge=1, poison=0, ytop=0, refl=2),
}


ENEMY_DEFAULT = {     # the crypt's values
    'skel':   dict(hp=12, dmg=8, spdw=0, spdf=0xC0, wind=22, strk=8, cool=36),
    'rat':    dict(hp=4, dmg=4, spdw=1, spdf=0xC0, wind=10, strk=6, cool=26),
    'archer': dict(hp=8, dmg=6, spdw=0, spdf=0x90, wind=26, strk=1, cool=56),
    'crawler': dict(hp=10, dmg=3, spdw=0, spdf=0xB0, wind=14, strk=6, cool=30),
    'beast':   dict(hp=16, dmg=0, spdw=0, spdf=0x60, wind=30, strk=1, cool=150),
    'guardian': dict(hp=26, dmg=12, spdw=0, spdf=0x78, wind=26, strk=8, cool=40),
    'lurker':  dict(hp=10, dmg=8, spdw=0, spdf=0, wind=24, strk=1, cool=60),
    'bat':     dict(hp=4, dmg=4, spdw=0, spdf=0, wind=1, strk=1, cool=40),
    'golem':   dict(hp=30, dmg=14, spdw=0, spdf=0x60, wind=30, strk=8, cool=44),
    'wisp':    dict(hp=8, dmg=8, spdw=0, spdf=0xA0, wind=30, strk=1, cool=70),
    'cguard':  dict(hp=24, dmg=12, spdw=0, spdf=0x70, wind=24, strk=8, cool=40),
    'imp':     dict(hp=8, dmg=8, spdw=1, spdf=0x40, wind=24, strk=1, cool=55),
    'mage':    dict(hp=12, dmg=10, spdw=0, spdf=0x80, wind=28, strk=1, cool=60),
    'spirit':  dict(hp=10, dmg=10, spdw=0, spdf=0, wind=1, strk=1, cool=50),
    'lbeast':  dict(hp=32, dmg=16, spdw=0, spdf=0x68, wind=30, strk=8, cool=46),
    'knight':  dict(hp=30, dmg=16, spdw=0, spdf=0xB4, wind=30, strk=10, cool=56),
}


def level_kinds(mod):
    return getattr(mod, 'ENEMY_KINDS', ['skel', 'rat', 'archer'])


def vcrop(gr):
    """(gr, dy): a creature-sized sprite (24 rows or more) without its empty
    top and bottom rows, and how far down its first row is drawn (spr_dy)"""
    if len(gr) < 24:
        return gr, 0
    rows = [i for i, r in enumerate(gr) if any(r)]
    if not rows:
        return gr[:1], 0
    return gr[rows[0]:rows[-1] + 1], rows[0]


def level_sprites(mod):
    """(names, blob, lo, mid, hi, w, h) of the level's own sprites"""
    fn = getattr(mod, 'LEVEL_SPRITES', None)
    sheet = fn() if fn else []
    assert len(sheet) <= LSPR_N
    blob = bytearray()
    lo, mid, hi, ws, hs, dys = [], [], [], [], [], []
    for name, gr in sheet:
        gr, dy = vcrop(gr)
        a = VR_LSPR + len(blob)
        lo.append(a & 255); mid.append((a >> 8) & 255); hi.append(a >> 16)
        ws.append(len(gr[0])); hs.append(len(gr)); dys.append(dy)
        blob += flatten(gr)
    assert VR_LSPR + len(blob) <= 0x70000, 'level sprites overflow'
    return [n for n, _ in sheet], blob, lo, mid, hi, ws, hs, dys


def pack_block(lv, L, tabs256, palb):
    consts, tables = {}, {}
    for ln in L:
        for part in ln.split('\n'):
            part = part.strip()
            if not part or part.startswith(';'):
                continue
            if ' dta ' in part:
                name, vals = part.split(' dta ')
                tables[name] = [int(v) for v in vals.split(',')]
            elif '=' in part:
                k, v = [t.strip() for t in part.split('=')]
                consts[k] = int(v[1:], 16) if v.startswith('$') else int(v)
    tables.update(tabs256)
    hdr = {'lv_nrooms': consts['NROOMS'], 'lv_ndoors': consts['NDOORS'], 'lv_npickups': consts['NPICKUPS'],
           'lv_nobjs': consts['NOBJS'], 'lv_nshrines': consts['NSHRINES'],
           'lv_start_room': consts['START_ROOM'], 'lv_start_x': consts['START_X'],
           'lv_start_y': consts['START_Y'], 'lv_expbytes': consts['EXPLORED_BYTES'],
           'lv_tile_floor': consts['TILE_FLOOR'], 'lv_tile_plate': consts['TILE_PLATE'],
           'lv_tile_block': consts['TILE_BLOCK'], 'lv_tile_blockplate': consts['TILE_BLOCKPLATE'],
           'lv_tile_ice': consts['TILE_ICE'], 'lv_tile_icecr': consts['TILE_ICECR'],
           'lv_tile_sunk': consts['TILE_SUNK'], 'lv_tile_blksunk': consts['TILE_BLKSUNK'],
           'lv_index': lv, 'lv_pad': 0}
    import music
    notes, mel, bas, mlen, mstep = music.tune_tables(getattr(RM, 'MUSIC', 'crypt'))  # the level's own tune
    assert mlen <= 64, mlen
    tables.update({'mus_notes': notes, 'mus_mel': mel[:64], 'mus_bass': bas[:64]})
    hdr['lv_mus_len'] = mlen
    # this level's creatures: stats, behaviour and sprites per type
    kinds = level_kinds(RM)
    assert len(kinds) <= 8
    st = dict(ENEMY_DEFAULT)
    st.update(getattr(RM, 'ENEMY_STATS', {}))
    for key in ('hp', 'dmg', 'spdw', 'spdf', 'wind', 'strk', 'cool'):
        tables['ty_' + key] = [st[k][key] for k in kinds]
    lnames, _, llo, lmid, lhi, lw, lh, ldy = level_sprites(RM)
    def sid(name):
        if name in lnames:
            return LSPR_BASE + lnames.index(name)
        return core_id(name)
    for key, field in (('ytop', 'ytop'), ('ai', 'ai'), ('lunge', 'lunge'), ('poison', 'poison')):
        tables['ty_' + key] = [KIND_DEFS[k][field] for k in kinds]
    # refl: its front sends arrows and spells back;  shot: what an archer looses (0: arrows)
    tables['ty_refl'] = [KIND_DEFS[k].get('refl', 0) for k in kinds]
    tables['ty_shot'] = [KIND_DEFS[k].get('shot', 0) for k in kinds]
    tables['ty_fres'] = [KIND_DEFS[k].get('fres', 0) for k in kinds]   # fire's own: Fireball can't hurt, Frost x2
    for key in ('walk', 'dead', 'white', 'red', 'blue'):
        tables['ty_s' + key] = [sid(KIND_DEFS[k][key]) for k in kinds]
    tables.update({'lspr_lo': llo, 'lspr_mid': lmid, 'lspr_hi': lhi, 'lspr_w': lw, 'lspr_h': lh,
                   'lspr_dy': ldy})
    hdr['lv_cloud'] = sid('cloud0') if 'cloud0' in lnames else 0
    # a level overlay with its own mechanics (hooks), its extra sprites and tiles
    hdr['lv_hooks'] = 1 if getattr(RM, 'OVERLAY', None) else 0
    xs = getattr(RM, 'XSPRITE', None)
    hdr['lv_xs'] = sid(xs) if xs else 0
    tables['lv_xt'] = XT_LIST
    hdr['lv_respawn'] = getattr(RM, 'RESPAWN', 600)
    hdr['lv_final'] = 1 if getattr(RM, 'FINAL', False) else 0   # its stair ends the game
    hdr['lv_upst'] = UPST
    hdr['lv_amb'] = RM.AMBUSH[0] | (RM.AMBUSH[1] << 8)
    hdr['lv_tile_seal'] = SEALT
    hdr['lv_dn_room'], hdr['lv_dn_x'], hdr['lv_dn_y'] = DNST
    hdr['lv_boss_room'] = consts['BOSS_ROOM']
    hdr['lv_boss_x'] = consts['BOSS_X']
    hdr['lv_boss_y'] = consts['BOSS_Y']
    hdr['lv_boss_door'] = consts['BOSS_DOOR']
    boss = getattr(RM, 'BOSS', None)
    if boss:
        hdr['lv_boss_spr'] = sid(boss['sprite'] + '0')
        hdr['lv_boss_minion'] = kinds.index(boss['minion'])
        hdr['lv_boss_hp'] = boss['hp']
    hdr['lv_mus_step'] = mstep - 1
    for k, mx in (('lv_nrooms', MAXR), ('lv_ndoors', MAXDR), ('lv_npickups', MAXPK),
                  ('lv_nobjs', MAXOBJ), ('lv_nshrines', MAXSH)):
        assert hdr[k] <= mx, (k, hdr[k])
    lay, size = block_layout()
    blk = bytearray(size)
    for name, off, sz in lay:
        if name in hdr:
            blk[off:off + sz] = hdr[name].to_bytes(sz, 'little')
        elif name == 'pal_data':
            blk[off:off + sz] = palb
        else:
            vals = tables.get(name, [])
            assert len(vals) <= sz, (name, len(vals), sz)
            blk[off:off + len(vals)] = bytes(vals)
    return blk


def build_level(lv, mod):
    """compile one level: build/levelN.blk (RAM block), levelN_tiles.bin, levelN_maps.bin"""
    global RM, THEME
    import balance
    balance.apply(mod)                   # Milestone 16: potions, hearts, more foes
    RM = mod
    THEME = getattr(mod, 'THEME', 'crypt')
    print('level %d: %s' % (lv, getattr(mod, 'NAME', '?')))
    import random as _r
    rnd = _r.Random(1234 + lv)
    compiled = [compile_room(spec, rnd) for spec in RM.ROOMS]

    # de-duplicate tiles across all rooms; tile 0 = void
    tile_ids = {}
    tile_imgs = []
    solid = []
    opaque = []
    mclass = []

    def tid(key):
        if key not in tile_ids:
            img = render_key(key)
            tile_ids[key] = len(tile_imgs)
            tile_imgs.append(img)
            solid.append(int(is_solid_key(key)))
            opaque.append(int(is_opaque_key(key)))
            mclass.append(map_class(key))
        return tile_ids[key]

    tid(('void',))
    # the level's first shrine (the main program's shrine 0) takes offerings:
    # its crystal burns gold
    shr = [(r, x, y) for r, c in enumerate(compiled) for y, row in enumerate(c[2])
           for x, k in enumerate(row) if k[0] == 'shrine']
    if shr:
        r0, x0, y0 = min(shr)
        compiled[r0][2][y0][x0] = ('shrine', compiled[r0][2][y0][x0][1], True)
    # Milestone 16: below the first level she arrives on a stair up (back to
    # the level above, where she comes out on its stair down)
    global UPST, DNST
    UPST, DNST = 0, (255, 0, 0)
    if lv >= 1:
        cs = compiled[RM.START_ROOM]
        for y, row in enumerate(RM.ROOMS[RM.START_ROOM]['map']):
            if '@' in row:
                cs[2][y + cs[4]][row.index('@') + cs[3]] = ('upstairs',)
        UPST = tid(('upstairs',))
    dn = [(r, x, y) for r, c in enumerate(compiled) for y, row in enumerate(c[2])
          for x, k in enumerate(row) if k[0] == 'stairs']
    if dn:
        assert len(dn) == 1, dn
        DNST = (dn[0][0], dn[0][1] * 16, dn[0][2] * 16 - 8)
    global SEALT, SECRETS
    SEALT = tid(('sealed', False))       # Milestone 17: an ambush seals the way out
    for r in RM.AMBUSH:
        if r != 255:
            assert len(RM.ROOMS[r]['exits']) <= 8
    SECRETS += sum(k[0] == 'secret' for c in compiled for row in c[2] for k in row)
    SECRETS += len(RM.NOTE_PAGES)
    grids = [[[tid(k) for k in row] for row in c[2]] for c in compiled]
    # open variants of every door / gate, and the shrines
    door_list = []
    shrine_list = []
    obj_list = []
    # tiles the game swaps in at run time
    special = {
        'TILE_FLOOR': tid(('plainfloor',)), 'TILE_PLATE': tid(('plate',)),
        'TILE_BLOCK': tid(('block', False)), 'TILE_BLOCKPLATE': tid(('block', True)),
    }
    wet = any(c in 'w~|J=0' for spec in RM.ROOMS for row in spec['map'] for c in row)
    special.update({'TILE_ICE': tid(('ice', False)) if wet else 0,
                    'TILE_ICECR': tid(('ice', True)) if wet else 0,
                    'TILE_SUNK': tid(('sunk',)) if wet else 0,
                    'TILE_BLKSUNK': tid(('blksunk',)) if wet else 0})
    # the level overlay's tiles (mines: rails, carts, the cart wreck, vents)
    global XT_LIST
    pf = ('plainfloor',)
    mines = any(c in 'hj' for spec in RM.ROOMS for row in spec['map'] for c in row)
    XT_LIST = [tid(k) for k in (('rail', True, pf), ('rail', False, pf), ('cart', True, pf),
                                ('cart', False, pf), ('cartpit',), ('vent', pf),
                                ('blkrail', True), ('blkrail', False))] + [255] * 8 if mines else [255] * 16
    if THEME == 'laby':
        # 2-4 the three pairs of pads, 5 cyan barrier up, 8 down, 9 magenta up,
        # 10 down, 11/12 the switch (cyan / magenta standing), 13 a shown illusion
        XT_LIST = [255, 255] + [tid(('pad', n)) for n in (1, 2, 3)] + \
                  [tid(('barrier', 'c', True)), 255, 255, tid(('barrier', 'c', False)),
                   tid(('barrier', 'm', True)), tid(('barrier', 'm', False)),
                   tid(('switch', 0)), tid(('switch', 1)), tid(('illrev',)), 255, 255]
    if THEME == 'fortress':
        # 2-4 spikes (down, trembling, up), 5 a slit shooting down, 8 left, 9 right,
        # 10 crimson barrier up, 11 down, 12 violet up, 13 down, 14/15 the switch
        XT_LIST = [255, 255] + [tid(('spikes', n)) for n in (0, 1, 2)] + [tid(('slit', 'd')), 255, 255,
                   tid(('slit', 'l')), tid(('slit', 'r')),
                   tid(('barrier', 'c', True)), tid(('barrier', 'c', False)),
                   tid(('barrier', 'm', True)), tid(('barrier', 'm', False)),
                   tid(('switch', 0)), tid(('switch', 1))]
    if THEME == 'depths':
        # 2 a slab, 3 a slab cracking, 4 lava (where a slab fell), 5 molten floor
        XT_LIST = [255, 255] + [tid(k) for k in (('crumble', False), ('crumble', True),
                                                 ('water', '', 0), ('magma',))] + [255, 255] + \
                  [tid(('source',))] + [255] * 7
    if any(c in '*/\\_' for spec in RM.ROOMS for row in spec['map'] for c in row):
        # grotto: 0,1 and 6,7 stay unused (the main program reads them as rails
        # and blocks-on-rails); 2 '/' 3 '\\' 4 source 5 goal 8 goal lit
        # 9 beam across 10 beam down 11 beams crossing 12 hidden 13 light bridge
        XT_LIST = [255, 255] + [tid(k) for k in (('mirror', True, pf), ('mirror', False, pf),
                                                 ('emitter', pf), ('receptor', False, pf))] + [255, 255] + \
                  [tid(k) for k in (('receptor', True, pf), ('beam', True, False, pf), ('beam', False, True, pf),
                                    ('beam', True, True, pf), ('hidden',), ('lbridge',))] + [255, 255]
    for r, (spec, c) in enumerate(zip(RM.ROOMS, compiled)):
        W, H, keys_r, padx, pady = c
        for y in range(H):
            for x in range(W):
                k = keys_r[y][x]
                if k[0] == 'face' and k[1] == 'door':
                    door_list.append((r, x, y, 0, tid(('dooropen',)), 0))
                elif k[0] == 'gate':
                    door_list.append((r, x, y, 1, tid(('gate', True, k[2])), 0))
                elif k[0] == 'secret':
                    door_list.append((r, x, y, 2, tid(('secret', 2)), tid(('secret', 1))))
                elif k[0] == 'sealed':
                    door_list.append((r, x, y, 3, tid(('sealed', True)), 0))
                elif k[0] == 'dbridge':
                    door_list.append((r, x, y, 4, tid(('dbridge', True, k[2])), 0))
                elif k[0] == 'lever':
                    obj_list.append((r, x, y, 3, tid(('lever', True, k[2]))))
                elif k[0] in ('brazier', 'crystal', 'plate'):
                    obj_list.append((r, x, y, {'brazier': 0, 'crystal': 1, 'plate': 2}[k[0]],
                                     tid((k[0], True)) if k[0] != 'plate' else 0))
                elif k[0] == 'shrine':
                    shrine_list.append((r, x, y))
    grid = grids[0]
    w, h = compiled[0][0], compiled[0][1]
    start = None
    for y, row in enumerate(RM.ROOMS[RM.START_ROOM]['map']):
        if '@' in row:
            start = (row.index('@') + compiled[RM.START_ROOM][3], y + compiled[RM.START_ROOM][4])
    # foreground (column-only) tiles, drawn over the heroine when she is behind
    fg_tab = [0] * 256
    fg_base = [0] * 256
    fg_pillar = TL.pillar_base(0)
    for y in range(12):
        fg_pillar[y][0] = 0
        fg_pillar[y][15] = 0
    fg_top = TL.pillar_top(TL.blank(0))
    if THEME == 'laby':                 # slate pillars
        import laby_art as LA
        fg_pillar = LA.pillar_base(1)
        for y in range(13):
            for x in (0, 1, 14, 15):
                fg_pillar[y][x] = 0
        fg_top = LA.pillar_top(TL.blank(0))
    if THEME == 'fortress':             # banded obsidian columns
        import fortress_art as FA
        fg_pillar = FA.pillar_base(1)
        for y in range(12):
            for x in (0, 1, 14, 15):
                fg_pillar[y][x] = 0
        fg_top = FA.pillar_top(TL.blank(0))
    if THEME == 'depths':               # obsidian pillars
        import depths_art as DA
        fg_pillar = DA.obsidian_base(1)
        for y in range(13):
            for x in (0, 1, 14, 15):
                fg_pillar[y][x] = 0
        fg_top = DA.obsidian_top(TL.blank(0))
    if THEME == 'grotto':               # crystal columns
        import grotto_art as GA
        fg_pillar = GA.column_base(1)
        for y in range(13):
            for x in list(range(4)) + list(range(12, 16)):
                fg_pillar[y][x] = 0
        fg_top = GA.column_top(TL.blank(0))
    if THEME == 'mines':                # the mines' timber props, not stone columns
        import mines_art as MA
        fg_pillar = MA.post_base(1)
        for y in range(13):
            for x in list(range(4)) + list(range(12, 16)):
                fg_pillar[y][x] = 0
        fg_top = MA.post_top(TL.blank(0))
    fg_ids = {}
    for key, t in tile_ids.items():
        if key[0] in ('pillar', 'ptop'):
            kind = key[0]
            if kind not in fg_ids:
                fg_ids[kind] = len(tile_imgs)
                tile_imgs.append(fg_pillar if kind == 'pillar' else fg_top)
                solid.append(0)
                opaque.append(0)
                mclass.append(0)
            fg_tab[t] = fg_ids[kind]
            fg_base[t] = 0 if kind == 'pillar' else 1
    n = len(tile_imgs)
    assert n <= 200, n                  # tiles end by $7C800: the story font sits at $7D000
    print('  room %dx%d, %d unique tiles, start %s' % (w, h, n, start))

    with open(os.path.join(OUT, 'level%d_tiles.bin' % lv), 'wb') as f:
        for img in tile_imgs:
            f.write(flatten(img))
    L = write_rooms_inc(compiled, grids, door_list, start, shrine_list, obj_list, special,
                        os.path.join(OUT, 'level%d_maps.bin' % lv))
    assert len(solid) <= NTILE, len(solid)
    tabs256 = {'solid_tab': solid + [1] * (NTILE - len(solid)),
               'opaque_tab': opaque + [1] * (NTILE - len(opaque)),
               'mapclass': mclass + [0] * (NTILE - len(mclass)),
               'fg_tab': fg_tab[:NTILE], 'fg_base': fg_base[:NTILE]}
    blk = pack_block(lv, L, tabs256, level_palette(mod))
    with open(os.path.join(OUT, 'level%d.blk' % lv), 'wb') as f:
        f.write(blk)
    return dict(n=n, w=w, h=h, grid=grid, tile_imgs=tile_imgs, start=start)


def main():
    os.makedirs(OUT, exist_ok=True)
    import levels
    infos = [build_level(lv, mod) for lv, mod in enumerate(levels.LEVELS)]
    import shutil
    if os.path.exists(os.path.join(OUT, 'level0_spr.bin')):
        os.remove(os.path.join(OUT, 'level0_spr.bin'))
    shutil.copy(os.path.join(OUT, 'level0_tiles.bin'), os.path.join(OUT, 'tiles.bin'))
    shutil.copy(os.path.join(OUT, 'level0_maps.bin'), os.path.join(OUT, 'roommaps.bin'))
    write_level_inc()
    ovls = []
    with open(os.path.join(OUT, 'levels.txt'), 'w') as f:
        for lv in range(len(infos)):
            f.write('%d ram $%04X level%d.blk\n' % (lv, LEVEL_RAM, lv))
            with open(os.path.join(OUT, 'level%d_story.bin' % lv), 'wb') as sf:
                sf.write(story_page(*STORY.PAGES[levels.LEVELS[lv].STORY]))
            f.write('%d ram $%04X level%d_story.bin\n' % (lv, STORY_BUF, lv))
            boss = getattr(levels.LEVELS[lv], 'BOSS', None) or {}
            code = getattr(levels.LEVELS[lv], 'OVERLAY', None) or boss.get('code')
            if code:
                f.write('%d ram $%04X level%d_ovl.bin\n' % (lv, BOSS_OVL, lv))
                ovls.append('%d %s' % (lv, code))
            f.write('%d vram $070000 level%d_tiles.bin\n' % (lv, lv))
            f.write('%d vram $038000 level%d_maps.bin\n' % (lv, lv))
            if getattr(levels.LEVELS[lv], 'FINAL', False):
                f.write('%d vram $%06X ending.bin\n' % (lv, VR_ENDPG))
            if lv == 0 and levels.LEVELS[lv].NAME == 'The Forgotten Crypt':
                f.write('0 vram $%06X tutorial.bin\n' % VR_TUT)   # (test carts starting elsewhere: none)
            pages = getattr(levels.LEVELS[lv], 'NOTE_PAGES', [])
            if pages:
                assert len(pages) <= 2
                data = b''
                for t, x in pages:
                    pg = story_page(t, x, initial=False)
                    data += pg + bytes(NOTE_SLOT - len(pg))
                with open(os.path.join(OUT, 'level%d_notes.bin' % lv), 'wb') as sf:
                    sf.write(data[:NOTE_SLOT * (len(pages) - 1) + 0x300])
                f.write('%d vram $%06X level%d_notes.bin\n' % (lv, VR_NOTES, lv))
            _, blob, *_ = level_sprites(levels.LEVELS[lv])
            if blob:
                with open(os.path.join(OUT, 'level%d_spr.bin' % lv), 'wb') as sf:
                    sf.write(blob)
                f.write('%d vram $%06X level%d_spr.bin\n' % (lv, VR_LSPR, lv))
    with open(os.path.join(OUT, 'overlays.txt'), 'w') as f:
        f.write(''.join(o + '\n' for o in ovls))
    write_ending()
    write_story_font()
    i0 = infos[0]
    n, w, h, grid, tile_imgs, start = i0['n'], i0['w'], i0['h'], i0['grid'], i0['tile_imgs'], i0['start']
    write_vis_inc()
    write_msgs_inc()
    sx, sy = start[0] * 16, start[1] * 16 - 8

    # ---- sprite sheet: every sprite packed at VR_SPR, tables in sprites.inc
    frames = hero_art.frames()
    sheet = core_sheet()
    blob = bytearray()
    lo, mid, hi, ws, hs, dys = [], [], [], [], [], []
    VR_SPR = 0x5000
    for name, gr in sheet:
        gr, dy = vcrop(gr)
        a = VR_SPR + len(blob)
        lo.append(a & 255); mid.append((a >> 8) & 255); hi.append(a >> 16)
        ws.append(len(gr[0])); hs.append(len(gr)); dys.append(dy)
        blob += flatten(gr)
    assert VR_SPR + len(blob) <= 0x10000
    with open(os.path.join(OUT, 'sprites.bin'), 'wb') as f:
        f.write(blob)
    with open(os.path.join(OUT, 'sprites.inc'), 'w') as f:
        f.write('; generated sprite tables (%d sprites, %d bytes)\n' % (len(sheet), len(blob)))
        assert len(sheet) <= LSPR_BASE, len(sheet)
        f.write('LSPR_BASE = %d\nLSPR_N = %d\n' % (LSPR_BASE, LSPR_N))
        for tname, vals in (('spr_lo', lo), ('spr_mid', mid), ('spr_hi', hi), ('spr_w', ws), ('spr_h', hs)):
            vals = vals + [0] * (LSPR_BASE + LSPR_N - len(vals))   # level sprites are copied into the top part
            f.write('%s dta %s\n' % (tname, ','.join(str(v) for v in vals)))
    with open(os.path.join(OUT, 'sprdy.inc'), 'w') as f:
        f.write('; how far down each sprite is drawn (its empty top rows were cut)\n')
        f.write('spr_dy dta %s\n' % ','.join(str(v) for v in dys + [0] * (LSPR_BASE + LSPR_N - len(dys))))
    names = [n for n, _ in sheet]
    sprite_consts = {
        'SPR_REACH': names.index('reach0'), 'SPR_THRUST': names.index('thrust0'),
        'SPR_BLADE': names.index('blade0'), 'SPR_SKEL': names.index('skel0'),
        'SPR_BONES': names.index('bones'), 'SPR_SKELRED': names.index('skelred0'), 'SPR_PICK': names.index('pick_key'), 'SPR_ARROW': names.index('arrow0'),
        'SPR_THRUSTD': names.index('thrust4'), 'SPR_BLADED': names.index('blade4'),
        'SPR_ARROWD': names.index('arrow4'),
        'SPR_FIRE': names.index('fire0'), 'SPR_FROST': names.index('frost'),
        'SPR_SHIELD': names.index('shield'), 'SPR_ZAP': names.index('zap'),
        'SPR_SKELBLUE': names.index('skelblue0'), 'SPR_ICON': names.index('icon0'), 'SPR_WICON': names.index('wicon0'), 'SPR_SKELWHITE': names.index('skelwhite0'), 'SPR_HERORED': names.index('herored0'), 'SPR_BOW': names.index('bow0'), 'SPR_SPARK': names.index('sparkA'),
        'SPR_RAT': names.index('rat0'), 'SPR_RATWHITE': names.index('ratwhite0'),
        'SPR_RATRED': names.index('ratred0'), 'SPR_RATBLUE': names.index('ratblue0'),
        'SPR_RATDEAD': names.index('ratdead'), 'SPR_ARC': names.index('arc0'),
        'SPR_ARCWHITE': names.index('arcwhite0'), 'SPR_ARCRED': names.index('arcred0'),
        'SPR_ARCBLUE': names.index('arcblue0'),
        'SPR_BYTES': len(blob),
    }
    frames_flat = frames

    panel = build_panel()
    with open(os.path.join(OUT, 'panel.bin'), 'wb') as f:
        f.write(flatten(panel))

    with open(os.path.join(OUT, 'font.bin'), 'wb') as f:
        for ch in GLYPHS:
            f.write(flatten(glyph(ch, idx('txt'), idx('ui0'), idx('ui1'))))

    with open(os.path.join(OUT, 'pal.bin'), 'wb') as f:
        f.write(palette_bytes())

    with open(os.path.join(OUT, 'flame.bin'), 'wb') as f:
        for fs, gs in zip(FLAME_SETS, GLOW_SETS):
            for c in fs + gs:
                f.write(bytes(hx(c)))
        for ss in SHRINE_SETS:
            for c in ss:
                f.write(bytes(hx(c)))

    with open(os.path.join(OUT, 'assets.inc'), 'w') as f:
        f.write('; generated by build_assets.py\n')
        f.write('NUM_TILES = %d\n' % n)
        f.write('TILES_BYTES = %d\n' % (n * 256))
        f.write('PAL_FA1 = %d\n' % idx('fa1'))
        f.write('PAL_AM3 = %d\n' % idx('am3'))
        f.write('COL_HP_FULL = %d\nCOL_HP_EMPTY = %d\n' % (idx('hb3'), idx('hp1')))
        f.write('COL_HP_HI = %d\n' % idx('hb4'))
        f.write('COL_PO_FULL = %d\nCOL_PO_HI = %d\n' % (idx('he1'), idx('he2')))
        f.write('COL_MP_FULL = %d\nCOL_MP_EMPTY = %d\n' % (idx('mp3'), idx('mp1')))
        f.write('COL_MP_HI = %d\n' % idx('mp4'))
        f.write('COL_PANEL_BG = %d\n' % idx('ui1'))
        f.write('COL_TROUGH = %d\n' % idx('ui0'))
        for k, v in sprite_consts.items():
            f.write('%s = %d\n' % (k, v))
        f.write('COL_WHITE = %d\nCOL_RED = %d\n' % (idx('W'), idx('hp3')))
        f.write('PAL_SG1 = %d\n' % idx('sg1'))
        f.write('COL_UI1 = %d\nCOL_UI3 = %d\nCOL_UI4 = %d\n' % (idx('ui1'), idx('ui3'), idx('ui4')))
        f.write('MAPC_SHRINE = %d\n' % idx('sg2'))
        f.write('MAPC_SECRET = %d\n' % idx('pu3'))
        f.write('MAPC_WATER = %d\n' % idx('wa3'))
        f.write('MAPC_PIT = %d\n' % idx('st1'))
        f.write('MAPC_BG = %d\nMAPC_FLOOR = %d\nMAPC_WALL = %d\nMAPC_DOOR = %d\nMAPC_GATE = %d\nMAPC_STAIRS = %d\nMAPC_HERO = %d\nMAPC_FRAME = %d\n'
                % (idx('ui0'), idx('st2'), idx('st5'), idx('wd3'), idx('go3'), idx('mp3'), idx('hp3'), idx('ui3')))
        f.write('BAR_W = %d\nBAR_H = %d\nPANEL_H = %d\n' % (BAR_W, BAR_H, PH))
        for k, (x, y) in NUMBERS.items():
            f.write('NUM_%s_X = %d\nNUM_%s_Y = %d\n' % (k, x, k, y))
        for k, (x, y, bw, bh) in BARS.items():
            f.write('BAR_%s_X = %d\nBAR_%s_Y = %d\nBAR_%s_W = %d\nBAR_%s_H = %d\n'
                    % (k, x, k, y, k, bw, k, bh))

    # the title screen: picture and palette, parked in the room bitmap (VR_CLEAN)
    # until the first room is drawn
    import title as TI
    TI.build(OUT)
    # XEX data chunks (each <= 8000 bytes, loaded at LOADBUF then copied to VRAM)
    with open(os.path.join(OUT, 'chunks.inc'), 'w') as f:
        boot = [('title.bin', 'VR_CLEAN'), ('title_pal.bin', 'VR_CLEAN+64000'),
                ('tiles.bin', 'VR_TILES'), ('panel.bin', 'VR_PANEL'),
                ('sprites.bin', 'VR_SPR'), ('font.bin', 'VR_FONT'), ('roommaps.bin', 'VR_MAPS'),
                ('sfont.bin', '$%06X' % VR_SFONT)]
        if os.path.exists(os.path.join(OUT, 'level0_spr.bin')):
            boot.append(('level0_spr.bin', '$%06X' % VR_LSPR))
        boot.append(('tutorial.bin', '$%06X' % VR_TUT))
        if os.path.exists(os.path.join(OUT, 'level0_notes.bin')):
            boot.append(('level0_notes.bin', '$%06X' % VR_NOTES))
        for fname, vr in boot:
            size = os.path.getsize(os.path.join(OUT, fname))
            for off in range(0, size, 6000):
                ln = min(6000, size - off)
                f.write("        VCHUNK '../build/%s', %d, %d, %s+%d\n" % (fname, off, ln, vr, off))

    # preview: full room with heroine + panel
    img = Image.new('RGB', (w * 16, h * 16))
    for ty in range(h):
        for tx in range(w):
            t = tile_imgs[grid[ty][tx]]
            for y in range(16):
                for x in range(16):
                    img.putpixel((tx * 16 + x, ty * 16 + y), PAL[t[y][x]])
    fr = frames_flat[0][0]
    for y in range(24):
        for x in range(16):
            if fr[y][x] and 0 <= sx + x < w * 16 and 0 <= sy + y < h * 16:
                img.putpixel((sx + x, sy + y), PAL[fr[y][x]])
    img.resize((w * 32, h * 32), Image.NEAREST).save(os.path.join(OUT, 'room_preview.png'))
    pimg = Image.new('RGB', (PW, PH))
    for y in range(PH):
        for x in range(PW):
            pimg.putpixel((x, y), PAL[panel[y][x]])
    pimg.resize((PW * 3, PH * 3), Image.NEAREST).save(os.path.join(OUT, 'panel_preview.png'))


if __name__ == '__main__':
    main()
