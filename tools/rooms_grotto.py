"""Level 5: the Crystal Grotto (Milestone 9).

Hand-built caverns of violet stone and living crystal.  Legend (rooms.py's,
plus the mines' abyss '0', and):
  *  the beam's source: a blazing crystal against a wall; its light runs away
     from that wall across the floor
  /  \\  mirrors: they turn the beam; walk into one to turn it the other way
  R  a receptor: when the beam lights every receptor in a room, the room's
     seal (Z) opens for good
  _  the abyss... or is it?  A bridge of light only Reveal shows
Blocks (B) stop the beam: push them out of its way.  The beam shines across
the abyss.  Crystal Guardians turn blows and shots from the front: go round
them, freeze them, or use Lightning.
"""
from roomkit import Room

NAME = 'The Crystal Grotto'
MUSIC = 'grotto'
STORY = 4
THEME = 'grotto'
MIN_W, MIN_H = 20, 11
ENEMY_KINDS = ['skel', 'rat', 'archer', 'wisp', 'cguard']
RESPAWN = 600
START_ROOM = 0
OVERLAY = 'lvl_grotto.s'
XSPRITE = 'bolt0'


def LEVEL_SPRITES():
    import m9_art
    return m9_art.sprites()


PALETTE = {
    # stone: deep violet;  floor: indigo;  'moss': the cyan glow of the crystals
    'st0': '#0c0814', 'st1': '#18102a', 'st2': '#241a3c', 'st3': '#322650',
    'st4': '#443468', 'st5': '#584484', 'st6': '#7058a0',
    'fl0': '#0a0a18', 'fl1': '#121428', 'fl2': '#1a1c36', 'fl3': '#242846',
    'fl4': '#303658', 'fl5': '#3e466c',
    'mo1': '#1a6a8a', 'mo2': '#3ab4d8', 'mo3': '#9af0ff',
}


def faces(w, every=6, start=3):
    d = {}
    marks = 'TcTx'
    for i, x in enumerate(range(start, w - 3, every)):
        d[x] = marks[i % len(marks)]
    return d


ROOMS = [None] * 16


def W(col, row):
    return (col * 32, row * 20)


def add(i, name, world, room, exits, spawns=(), pickups=()):
    ROOMS[i] = {'name': name, 'world': world, 'map': room.rows(), 'exits': list(exits),
                'spawns': list(spawns), 'pickups': list(pickups)}


# 0 Grotto Mouth ---------------------------------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.put(5, 6, '@')
r.put(16, 4, 'A')
r.many('P', [(4, 3), (10, 3), (4, 9), (10, 9)])
r.many('q', [(18, 9), (19, 9)])
r.many('m', [(7, 5), (14, 7), (8, 10), (16, 8)])
r.right(6)
add(0, 'Grotto Mouth', W(0, 0), r, [((21, 6), 1, (2, 6), 'right')])

# 1 Glittering Hall -------------------------------------------------------------
r = Room(26, 13, faces(26, 6, 3))
r.left(6)
r.right(6)
r.many('P', [(7, 3), (13, 3), (19, 3), (7, 9), (13, 9), (19, 9)])
r.many('q', [(3, 10), (22, 2)])
r.many('m', [(10, 6), (16, 5), (22, 9)])
add(1, 'Glittering Hall', W(1, 0), r, [((0, 6), 0, (19, 6), 'left'), ((25, 6), 2, (2, 6), 'right')],
    spawns=[(16, 7, 'wisp'), (21, 4, 'rat')], pickups=[((3, 3), 'mana')])

# 2 Prism Chamber: one mirror, turned the right way ------------------------------
r = Room(26, 14, faces(26, 6, 3))
r.left(6)
r.rect(21, 1, 21, 12, '#')
r.put(21, 7, 'Z')
r.put(22, 7, '.')
r.right(7)
r.put(6, 2, '*')
r.put(6, 10, '/')
r.put(17, 10, 'R')
r.many('q', [(3, 3), (18, 3)])
r.many('m', [(10, 5), (14, 7)])
add(2, 'Prism Chamber', W(2, 0), r, [((0, 6), 1, (23, 6), 'left'), ((25, 7), 3, (2, 7), 'right')],
    spawns=[(14, 4, 'wisp')])

# 3 Hall of Echoes (the hub) ------------------------------------------------------
r = Room(28, 16, faces(28, 6, 3))
r.left(7)
r.right(7)
r.bottom(14)
r.many('P', [(7, 4), (20, 4), (7, 11), (20, 11)])
r.many('q', [(3, 13), (24, 2), (24, 13)])
r.many('m', [(12, 6), (16, 10), (10, 13)])
add(3, 'Hall of Echoes', W(3, 0), r,
    [((0, 7), 2, (23, 7), 'left'), ((27, 7), 5, (2, 7), 'right'), ((14, 15), 4, (12, 2), 'down')],
    spawns=[(14, 9, 'cguard'), (22, 6, 'wisp')], pickups=[((3, 3), 'arrows')])

# 4 Reliquary of Sight: the Reveal spellbook --------------------------------------
r = Room(24, 13, faces(24, 5, 2))
r.top(12)
r.left(6)
r.many('P', [(6, 4), (17, 4), (6, 9), (17, 9)])
r.many('q', [(10, 10), (13, 10)])
add(4, 'Reliquary of Sight', W(3, 1), r, [((12, 1), 3, (14, 14), 'up'), ((0, 6), 7, (19, 6), 'left')],
    spawns=[(12, 8, 'cguard')], pickups=[((12, 5), 'tome:5'), ((20, 10), 'potion')])

# 7 Shard Garden (optional) --------------------------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.right(6)
r.many('q', [(4, 3), (8, 8), (13, 3), (16, 8), (5, 9)])
r.many('m', [(6, 5), (11, 6), (15, 4), (18, 9)])
add(7, 'Shard Garden', W(2, 1), r, [((21, 6), 4, (2, 6), 'right')],
    spawns=[(8, 4, 'wisp'), (14, 9, 'wisp')],
    pickups=[((3, 5), 'gold'), ((12, 9), 'potion'), ((17, 3), 'gold')])

# 5 Starfall Abyss: a bridge nobody can see ----------------------------------------
r = Room(28, 14, faces(28, 6, 3))
r.left(7)
r.rect(8, 2, 19, 12, '0')
r.rect(8, 7, 19, 7, '_')
r.many('q', [(3, 3), (23, 11)])
r.many('m', [(5, 10), (22, 4)])
r.bottom(24)
add(5, 'Starfall Abyss', W(4, 0), r, [((0, 7), 3, (25, 7), 'left'), ((24, 13), 6, (24, 2), 'down')],
    spawns=[(23, 8, 'wisp')], pickups=[((25, 3), 'mana')])

# 6 Mirror Gallery: two mirrors and a block in the way -----------------------------
r = Room(28, 17, faces(28, 6, 3))
r.top(24)
r.put(2, 4, '*')
r.put(12, 4, '/')
r.put(12, 11, '\\')
r.put(8, 11, 'B')
r.put(4, 11, 'R')
r.rect(2, 14, 25, 15, '#')
r.put(20, 14, 'Z')
r.put(20, 15, '.')
r.bottom(20)
r.many('q', [(22, 7), (17, 12)])
r.many('m', [(16, 6), (6, 8)])
add(6, 'Mirror Gallery', W(4, 1), r, [((24, 1), 5, (24, 12), 'up'), ((20, 16), 8, (20, 2), 'down')],
    spawns=[(18, 9, 'cguard'), (6, 6, 'wisp')])

# 8 Abyssal Span: the hidden path turns ---------------------------------------------
r = Room(28, 16, faces(28, 6, 3))
r.top(20)
r.rect(2, 5, 25, 11, '0')
r.rect(20, 5, 20, 7, '_')
r.rect(10, 7, 19, 7, '_')
r.rect(10, 8, 10, 11, '_')
r.many('q', [(4, 3), (24, 13)])
r.many('m', [(14, 3), (16, 13)])
r.left(13)
add(8, 'Abyssal Span', W(4, 2), r, [((20, 1), 6, (20, 15), 'up'), ((0, 13), 9, (23, 7), 'left')],
    spawns=[(6, 13, 'wisp'), (8, 3, 'rat')], pickups=[((25, 13), 'arrows')])

# 9 Crystal Vault: the key -----------------------------------------------------------
r = Room(26, 14, faces(26, 6, 3))
r.right(7)
r.left(7)
r.bottom(12)
r.many('P', [(7, 4), (18, 4), (7, 10), (18, 10)])
r.many('q', [(3, 3), (22, 3)])
add(9, 'Crystal Vault', W(3, 2), r,
    [((25, 7), 8, (2, 13), 'right'), ((0, 7), 11, (25, 7), 'left'), ((12, 13), 10, (12, 2), 'down')],
    spawns=[(10, 7, 'cguard'), (15, 7, 'cguard')], pickups=[((12, 3), 'key'), ((22, 11), 'gold')])

# 10 Amulet Sanctum: the beam turns twice; the Large Amulet waits behind the seal ----
r = Room(24, 14, faces(24, 5, 2))
r.top(12)
r.put(21, 3, '*')
r.put(6, 3, '\\')
r.put(6, 9, '/')
r.put(16, 9, 'R')
r.rect(2, 11, 21, 11, '#')
r.put(11, 11, 'Z')
r.many('q', [(3, 12), (20, 12)])
r.many('m', [(10, 6), (18, 6)])
add(10, 'Amulet Sanctum', W(3, 3), r, [((12, 1), 9, (12, 12), 'up')],
    spawns=[(9, 7, 'wisp')], pickups=[((11, 12), 'equip:5'), ((14, 12), 'mana')])

# 11 Guardian Gallery ----------------------------------------------------------------
r = Room(28, 14, faces(28, 6, 3))
r.right(7)
r.left(7)
r.many('P', [(8, 4), (14, 4), (20, 4), (8, 10), (14, 10), (20, 10)])
r.many('m', [(11, 7), (17, 7)])
add(11, 'Guardian Gallery', W(2, 2), r, [((27, 7), 9, (2, 7), 'right'), ((0, 7), 12, (19, 6), 'left')],
    spawns=[(11, 6, 'cguard'), (17, 8, 'cguard'), (24, 3, 'wisp')], pickups=[((3, 11), 'potion')])

# 12 Moonwell (shrine) ------------------------------------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.right(6)
r.left(6)
r.put(11, 5, 'A')
r.many('q', [(4, 3), (17, 3), (4, 9), (17, 9)])
add(12, 'Moonwell', W(1, 2), r, [((21, 6), 11, (2, 7), 'right'), ((0, 6), 13, (21, 7), 'left')],
    pickups=[((8, 8), 'mana'), ((14, 8), 'potion')])

# 13 Gate of Facets: the vault's key -----------------------------------------------------
r = Room(24, 14, faces(24, 5, 2))
r.right(7)
r.rect(8, 2, 8, 12, '#')
r.put(8, 7, 'G')
r.bottom(4)
r.many('q', [(12, 3), (18, 11)])
r.many('m', [(14, 6), (4, 8)])
add(13, 'Gate of Facets', W(0, 2), r, [((23, 7), 12, (2, 6), 'right'), ((4, 13), 14, (4, 2), 'down')],
    spawns=[(16, 5, 'wisp'), (14, 9, 'cguard')], pickups=[((3, 3), 'arrows')])

# 14 Final Prism: three mirrors, a block, and a hidden bridge ------------------------------
r = Room(30, 18, faces(30, 6, 3))
r.top(4)
r.rect(12, 2, 17, 16, '0')
r.rect(12, 10, 17, 10, '_')
r.put(8, 2, '*')
r.put(8, 8, '/')
r.put(22, 8, '/')
r.put(22, 14, '\\')
r.put(20, 14, 'B')
r.put(19, 14, 'R')
r.rect(26, 2, 27, 16, '#')
r.put(26, 15, 'Z')
r.put(27, 15, '.')
r.right(15)
r.many('q', [(3, 15), (24, 3)])
r.many('m', [(5, 12), (20, 4)])
add(14, 'Final Prism', W(0, 3), r, [((4, 1), 13, (4, 12), 'up'), ((29, 15), 15, (2, 5), 'right')],
    spawns=[(5, 10, 'wisp'), (23, 11, 'cguard')], pickups=[((24, 16), 'potion')])

# 15 The Descent ----------------------------------------------------------------------------
r = Room(20, 11, faces(20, 5, 2))
r.left(5)
r.put(12, 5, 'v')
r.many('q', [(8, 3), (16, 3), (8, 7), (16, 7)])
add(15, 'The Descent', W(1, 3), r, [((0, 5), 14, (28, 15), 'left')],
    pickups=[((4, 8), 'potion')])

assert all(ROOMS), [i for i, r_ in enumerate(ROOMS) if not r_]
