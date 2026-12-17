"""Level 6: the Burning Depths (Milestone 10a).

Volcanic tunnels of black basalt over rivers of lava.  Legend (rooms.py's,
plus):
  w  still lava: a wall to walkers, open to arrows and spells.  Frost cools it
     to a crust for a while; a block pushed in makes a lasting step
  ~  |  fast lava (across / down): too quick to cool
  =  a stone bridge over the lava
  %  a stone slab over the lava: it holds Kira once, cracking as she steps on
     and falling a moment after she steps off (leaving the room puts it back)
  Q  a lava source: soon after Kira enters, the lava rises here and creeps
     across the room.  Molten floor burns.  Run!
Fire Imps and Lava Beasts are creatures of fire: Fireball can't hurt them,
and Frost does double damage.
"""
from roomkit import Room

NAME = 'The Burning Depths'
MUSIC = 'depths'
STORY = 5
THEME = 'depths'
MIN_W, MIN_H = 20, 11
ENEMY_KINDS = ['skel', 'rat', 'archer', 'imp', 'lbeast']
RESPAWN = 600
START_ROOM = 0
OVERLAY = 'lvl_depths.s'
XSPRITE = 'fbolt0'


def LEVEL_SPRITES():
    import m10_art
    return m10_art.sprites()


PALETTE = {
    # stone: black basalt;  floor: grey ash;  'moss': the orange of embers
    'st0': '#0e0b0a', 'st1': '#1a1513', 'st2': '#28211d', 'st3': '#3a2f29',
    'st4': '#4c3e35', 'st5': '#625045', 'st6': '#7a6455',
    'fl0': '#121010', 'fl1': '#1e1b19', 'fl2': '#2a2623', 'fl3': '#38322e',
    'fl4': '#48403a', 'fl5': '#5a5048',
    'mo1': '#7a2a08', 'mo2': '#d25a10', 'mo3': '#ffb040',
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


# 0 Ashen Gate ---------------------------------------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.put(5, 6, '@')
r.put(16, 4, 'A')
r.rect(8, 8, 11, 9, 'w')
r.many('P', [(4, 3), (12, 3)])
r.many('q', [(18, 9), (3, 9)])
r.many('m', [(7, 4), (14, 7), (16, 9)])
r.right(6)
add(0, 'Ashen Gate', W(0, 0), r, [((21, 6), 1, (2, 6), 'right')])

# 1 Cinder Hall ----------------------------------------------------------------------
r = Room(26, 13, faces(26, 6, 3))
r.left(6)
r.right(6)
r.rect(8, 2, 17, 3, 'w')
r.rect(8, 9, 17, 10, 'w')
r.many('P', [(5, 3), (20, 3), (5, 9), (20, 9)])
r.many('m', [(10, 6), (15, 5), (22, 7)])
add(1, 'Cinder Hall', W(1, 0), r, [((0, 6), 0, (19, 6), 'left'), ((25, 6), 2, (2, 7), 'right')],
    spawns=[(18, 6, 'imp'), (12, 5, 'rat')], pickups=[((3, 10), 'mana')])

# 2 Frost Crossing: a river of lava to cool --------------------------------------------
r = Room(26, 14, faces(26, 6, 3))
r.left(7)
r.right(7)
r.rect(12, 2, 13, 12, 'w')
r.many('q', [(4, 3), (20, 11)])
r.many('m', [(7, 9), (18, 4)])
add(2, 'Frost Crossing', W(2, 0), r, [((0, 7), 1, (23, 6), 'left'), ((25, 7), 3, (2, 8), 'right')],
    spawns=[(19, 7, 'imp')], pickups=[((3, 11), 'mana')])

# 3 Slab Walk: a winding path of slabs that won't hold twice ------------------------------
r = Room(30, 16, faces(30, 6, 3))
r.left(8)
r.rect(6, 2, 23, 14, 'w')
r.rect(6, 8, 11, 9, '%')                # (two slabs wide: room to turn)
r.rect(10, 4, 11, 9, '%')
r.rect(10, 4, 18, 5, '%')
r.rect(17, 4, 18, 12, '%')
r.rect(17, 11, 23, 12, '%')
r.right(5)
r.bottom(26)
r.many('m', [(3, 4), (26, 9)])
r.many('q', [(3, 13)])
add(3, 'Slab Walk', W(3, 0), r,
    [((0, 8), 2, (23, 7), 'left'), ((29, 5), 6, (2, 6), 'right'), ((26, 15), 4, (24, 2), 'down')],
    pickups=[((26, 12), 'arrows')])

# 6 Obsidian Vault: the gate key ------------------------------------------------------------
r = Room(24, 13, faces(24, 5, 2))
r.left(6)
r.bottom(18)
r.many('P', [(7, 4), (14, 4), (7, 9), (14, 9)])
r.rect(19, 2, 21, 4, 'w')
r.many('q', [(3, 2), (3, 10)])
add(6, 'Obsidian Vault', W(4, 0), r, [((0, 6), 3, (27, 5), 'left'), ((18, 12), 5, (26, 2), 'down')],
    spawns=[(11, 6, 'lbeast'), (18, 8, 'imp')], pickups=[((10, 2), 'key'), ((21, 10), 'gold')])

# 4 Ember Hub ---------------------------------------------------------------------------
r = Room(28, 16, faces(28, 6, 3))
r.top(24)
r.left(7)
r.right(7)
r.bottom(14)
r.many('P', [(7, 4), (20, 4), (7, 11), (20, 11)])
r.rect(12, 6, 15, 9, 'w')
r.many('m', [(10, 13), (17, 2), (24, 10)])
add(4, 'Ember Hub', W(3, 1), r,
    [((24, 1), 3, (26, 14), 'up'), ((0, 7), 7, (21, 7), 'left'), ((27, 7), 5, (2, 6), 'right'),
     ((14, 15), 8, (14, 2), 'down')],
    spawns=[(18, 8, 'imp'), (9, 9, 'rat')], pickups=[((3, 3), 'potion')])

# 5 Tide Gallery: the lava rises behind you ----------------------------------------------------
r = Room(30, 12, faces(30, 6, 3))
r.left(6)
r.put(2, 2, 'Q')
r.put(2, 9, 'Q')
r.many('q', [(7, 3), (12, 8), (17, 3), (22, 8)])
r.many('P', [(9, 6), (19, 6)])
r.many('m', [(5, 8), (15, 5), (24, 4)])
r.top(26)
add(5, 'Tide Gallery', W(4, 1), r, [((0, 6), 4, (25, 7), 'left'), ((26, 1), 6, (18, 11), 'up')],
    spawns=[(16, 6, 'imp')], pickups=[((27, 9), 'mana')])

# 7 Smoldering Shrine ------------------------------------------------------------------------
r = Room(24, 14, faces(24, 5, 2))
r.right(7)
r.left(7)
r.bottom(12)
r.put(12, 5, 'A')
r.many('q', [(4, 3), (19, 3), (4, 11), (19, 11)])
r.rect(9, 9, 15, 10, 'w')
add(7, 'Smoldering Shrine', W(2, 1), r,
    [((23, 7), 4, (2, 7), 'right'), ((0, 7), 10, (23, 6), 'left'), ((12, 13), 9, (14, 2), 'down')],
    spawns=[(17, 7, 'lbeast')], pickups=[((6, 6), 'mana')])

# 10 Cooling Pools: a moat of lava (Frost, or the blocks) ----------------------------------------
r = Room(26, 13, faces(26, 6, 3))
r.right(6)
r.left(6)
r.rect(4, 2, 5, 11, 'w')
r.many('B', [(12, 4), (12, 8)])
r.rect(16, 6, 19, 7, 'w')
r.many('q', [(22, 3), (9, 10)])
add(10, 'Cooling Pools', W(1, 1), r, [((25, 6), 7, (2, 7), 'right'), ((0, 6), 11, (17, 5), 'left')],
    spawns=[(20, 10, 'imp'), (14, 2, 'rat')], pickups=[((2, 3), 'gold')])

# 11 Ember Chapel (optional): a Heart of Stone ------------------------------------------------------
r = Room(20, 11, faces(20, 5, 2))
r.right(5)
r.many('P', [(5, 3), (14, 3)])
r.many('q', [(3, 8), (16, 8)])
add(11, 'Ember Chapel', W(0, 1), r, [((19, 5), 10, (2, 6), 'right')],
    spawns=[(9, 7, 'imp')], pickups=[((10, 4), 'equip:3'), ((4, 6), 'potion'), ((15, 6), 'gold')])

# 8 Magma Falls: fast lava, one bridge, and slabs -----------------------------------------------------
r = Room(28, 16, faces(28, 6, 3))
r.top(14)
r.left(8)
r.rect(18, 2, 19, 14, '|')
r.rect(18, 11, 19, 11, '=')
r.rect(4, 4, 11, 6, 'w')
r.rect(6, 5, 9, 5, '%')
r.many('P', [(23, 5), (23, 10)])
r.many('m', [(14, 8), (25, 13)])
add(8, 'Magma Falls', W(3, 2), r, [((14, 1), 4, (14, 14), 'up'), ((0, 8), 9, (25, 7), 'left')],
    spawns=[(24, 8, 'imp'), (8, 10, 'lbeast')], pickups=[((7, 2), 'mana'), ((25, 2), 'gold')])

# 9 Beast Den ------------------------------------------------------------------------------------------
r = Room(28, 14, faces(28, 6, 3))
r.right(7)
r.top(14)
r.left(7)
r.many('P', [(8, 4), (19, 4), (8, 10), (19, 10)])
r.rect(12, 6, 15, 8, 'w')
r.many('m', [(5, 3), (22, 11)])
add(9, 'Beast Den', W(2, 2), r,
    [((27, 7), 8, (2, 8), 'right'), ((14, 1), 7, (12, 12), 'up'), ((0, 7), 13, (21, 7), 'left')],
    spawns=[(10, 7, 'lbeast'), (18, 7, 'lbeast'), (14, 11, 'imp')], pickups=[((3, 11), 'potion')])

# 13 Gate of Ash: the vault's key --------------------------------------------------------------------
r = Room(24, 14, faces(24, 5, 2))
r.right(7)
r.rect(8, 2, 8, 12, '#')
r.put(8, 7, 'G')
r.left(7)
r.many('q', [(12, 3), (18, 11)])
r.many('m', [(14, 6), (4, 8)])
add(13, 'Gate of Ash', W(1, 2), r, [((23, 7), 9, (2, 7), 'right'), ((0, 7), 12, (27, 6), 'left')],
    spawns=[(16, 5, 'imp'), (14, 9, 'lbeast')], pickups=[((3, 3), 'arrows')])

# 12 Long Tide: the lava rises at your back, and the way on is far ---------------------------------
r = Room(30, 12, faces(30, 6, 3))
r.right(6)
r.put(27, 2, 'Q')
r.put(27, 9, 'Q')
r.many('q', [(22, 3), (17, 8), (12, 3), (7, 8)])
r.many('P', [(20, 6), (10, 6)])
r.many('m', [(24, 8), (14, 5)])
r.bottom(4)
add(12, 'Long Tide', W(0, 2), r, [((29, 6), 13, (2, 7), 'right'), ((4, 11), 14, (4, 2), 'down')],
    spawns=[(15, 6, 'imp')], pickups=[((3, 3), 'mana')])

# 14 The Caldera (the Flame Serpent's lair - in 10b) -------------------------------------------------
r = Room(30, 18, faces(30, 5, 3))
r.top(4)
r.many('w', [])
for (x, y) in ((7, 5), (20, 5), (7, 12), (20, 12)):
    r.rect(x, y, x + 2, y + 1, 'w')
r.many('m', [(14, 4), (14, 14), (4, 9), (24, 9)])
r.rect(26, 2, 27, 16, '#')
r.put(26, 12, 'Z')
r.put(27, 12, '.')
r.right(12)
add(14, 'The Caldera', W(0, 3), r, [((4, 1), 12, (4, 10), 'up'), ((29, 12), 15, (2, 5), 'right')],
    pickups=[((2, 15), 'mana'), ((24, 2), 'potion')])

# 15 The Descent -------------------------------------------------------------------------------------
r = Room(20, 11, faces(20, 5, 2))
r.left(5)
r.put(12, 5, 'v')
r.many('P', [(8, 3), (16, 3), (8, 7), (16, 7)])
add(15, 'The Descent', W(1, 3), r, [((0, 5), 14, (27, 12), 'left')],
    pickups=[((4, 8), 'potion'), ((8, 5), 'equip:4')])

assert all(ROOMS), [i for i, r_ in enumerate(ROOMS) if not r_]

# the Flame Serpent: surfaces from the Caldera's lava pools
BOSS_ROOM_I = 14
BOSS = dict(room=BOSS_ROOM_I, pos=(14, 9), sprite='serp', minion='imp', hp=120)
