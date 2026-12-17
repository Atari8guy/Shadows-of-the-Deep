"""Level 4: the Abandoned Mines (Milestone 8a).

Hand-built tunnels.  Legend (rooms.py's, plus the ruins' water and):
  0  a shaft into darkness: walls to walkers, open to arrows and spells.  Push
     a mine cart or a stone block into it and it fills (for good)
  -  rails, running across      !  rails, running down
  h  a mine cart on - rails     j  a mine cart on ! rails: walk into a cart to
     send it rolling; it runs to the end of its rails, falls into a shaft
     beyond them, smashes a cracked wall (H) it runs into, and knocks down
     anything standing on its rails
  V  a steam vent: it blows on a beat and scalds (Shield keeps it off)
  o  ore in the wall    X  crate    u  barrel    m  ore-veined floor
Crystals (C) are charged by Lightning; charged crystals open the room's seal
(Z) or lower its drawbridge (J, here over a shaft).
"""
from roomkit import Room

NAME = 'The Abandoned Mines'
MUSIC = 'mines'
STORY = 3
THEME = 'mines'
MIN_W, MIN_H = 20, 11
ENEMY_KINDS = ['skel', 'rat', 'archer', 'bat', 'golem']
RESPAWN = 600
START_ROOM = 0
OVERLAY = 'lvl_mines.s'                 # carts, vents and bats live in the level's own code
XSPRITE = 'steam0'

ENEMY_STATS = {
    'bat':   dict(hp=4, dmg=4, spdw=0, spdf=0, wind=1, strk=1, cool=40),
    'golem': dict(hp=30, dmg=14, spdw=0, spdf=0x60, wind=30, strk=8, cool=44),
}


def LEVEL_SPRITES():
    import m8_art
    return m8_art.sprites()


PALETTE = {
    # rock: charcoal-brown;  floor: packed earth;  'moss': rust-orange ore
    'st0': '#0f0c0a', 'st1': '#1b1612', 'st2': '#2a221b', 'st3': '#3a2f25',
    'st4': '#4d3f31', 'st5': '#655241', 'st6': '#806a54',
    'fl0': '#120d09', 'fl1': '#20170f', 'fl2': '#2e2216', 'fl3': '#3d2e1e',
    'fl4': '#504029', 'fl5': '#64503a',
    'mo1': '#6a2c0e', 'mo2': '#b05a18', 'mo3': '#e89030',
}


def faces(w, every=6, start=3):
    d = {}
    marks = 'Toxo'
    for i, x in enumerate(range(start, w - 3, every)):
        d[x] = marks[i % len(marks)]
    return d


ROOMS = [None] * 16


def add(i, name, world, room, exits, spawns=(), pickups=()):
    ROOMS[i] = {'name': name, 'world': world, 'map': room.rows(), 'exits': list(exits),
                'spawns': list(spawns), 'pickups': list(pickups)}


# 0 Mine Entrance --------------------------------------------------------------
r = Room(22, 12, faces(22, 5, 2))
r.put(5, 6, '@')
r.put(16, 4, 'A')
r.many('P', [(4, 3), (10, 3), (4, 9), (10, 9)])
r.rect(12, 9, 19, 9, '-')
r.many('X', [(18, 2), (19, 2)])
r.many('u', [(2, 10)])
r.many('m', [(7, 5), (14, 7), (8, 10)])
r.right(6)
add(0, 'Mine Entrance', (0, 14), r, [((21, 6), 1, (2, 6), 'right')])

# 1 Ore Sorting Hall: a cart for the shaft -------------------------------------
r = Room(30, 14, faces(30, 6, 3))
r.left(6)
r.rect(16, 2, 16, 12, '0')
r.rect(4, 7, 15, 7, '-')
r.put(8, 7, 'h')
r.many('P', [(6, 3), (12, 3), (20, 3), (25, 11)])
r.many('X', [(26, 2), (27, 2), (27, 3)])
r.many('m', [(10, 10), (22, 6)])
r.right(9)
add(1, 'Ore Sorting Hall', (24, 14), r, [((0, 6), 0, (19, 6), 'left'), ((29, 9), 2, (2, 9), 'right')],
    spawns=[(22, 4, 'bat'), (24, 10, 'bat')], pickups=[((26, 12), 'arrows')])

# 2 Steam Gallery: through the vents (or under a Shield) -------------------------
r = Room(32, 12, {27: 'o'})
r.left(9)
r.rect(6, 2, 25, 4, '#')
r.rect(6, 8, 25, 10, '#')
for x in (12, 19):
    for y in (5, 6, 7):
        r.put(x, y, 'V')
r.top(3)
r.right(6)
r.many('u', [(28, 2), (28, 10)])
add(2, 'Steam Gallery', (56, 14), r,
    [((0, 9), 1, (28, 9), 'left'), ((3, 1), 4, (10, 10), 'up'), ((31, 6), 3, (2, 6), 'right')],
    spawns=[(27, 4, 'rat'), (16, 6, 'bat')], pickups=[((4, 10), 'mana')])

# 4 Foreman's Office: the Lightning spellbook ----------------------------------
r = Room(20, 12, faces(20, 5, 2))
r.many('X', [(2, 2), (3, 2), (16, 2), (17, 2), (17, 3)])
r.many('u', [(2, 9), (17, 9)])
r.many('m', [(8, 5), (12, 8)])
r.bottom(10)
add(4, "Foreman's Office", (62, 0), r, [((10, 11), 2, (3, 2), 'down')],
    spawns=[(10, 5, 'golem')], pickups=[((14, 3), 'tome:4'), ((5, 3), 'key')])

# 3 Rail Junction: send the cart up into the cracked wall ----------------------
r = Room(30, 18, faces(30, 6, 3))
r.left(6)
r.rect(20, 2, 20, 14, '!')
r.put(20, 13, 'j')
r.top(20, 'H')
r.rect(6, 12, 15, 12, '-')
r.many('P', [(6, 4), (12, 4), (25, 4), (25, 14), (12, 15)])
r.many('X', [(2, 15), (3, 15), (2, 16)])
r.many('m', [(9, 9), (23, 10), (15, 6)])
r.right(6)
r.bottom(8)
add(3, 'Rail Junction', (90, 14), r,
    [((0, 6), 2, (29, 6), 'left'), ((20, 1), 10, (9, 9), 'up'), ((8, 17), 6, (8, 2), 'down'),
     ((29, 6), 5, (2, 6), 'right')],
    spawns=[(24, 8, 'golem'), (10, 9, 'bat'), (16, 14, 'archer')], pickups=[((27, 15), 'gold')])

# 10 Hidden Storeroom (behind the wall the cart smashes) ----------------------
r = Room(18, 11, faces(18, 5, 2))
r.many('X', [(2, 2), (3, 2), (14, 2), (15, 2), (15, 3)])
r.many('u', [(2, 8), (15, 8)])
r.bottom(9)
add(10, 'Hidden Storeroom', (96, 1), r, [((9, 10), 3, (20, 2), 'down')],
    pickups=[((9, 5), 'equip:3'), ((5, 4), 'gold'), ((12, 4), 'potion')])

# 6 Flooded Shaft (below 3): a shrine on an island -----------------------------
r = Room(24, 14, faces(24, 5, 2))
r.top(8)
r.rect(7, 5, 18, 11, 'w')
r.rect(11, 7, 14, 9, '.')
r.put(12, 7, 'A')
r.many('m', [(4, 8), (20, 4)])
r.many('u', [(2, 12), (21, 12)])
add(6, 'Flooded Shaft', (92, 34), r, [((8, 1), 3, (8, 16), 'up')],
    spawns=[(4, 10, 'bat'), (20, 8, 'bat')], pickups=[((13, 9), 'gold'), ((20, 11), 'potion')])

# 5 Crystal Works: Lightning on both crystals breaks the seal -----------------
r = Room(28, 14, faces(28, 6, 3))
r.left(6)
r.rect(2, 10, 25, 12, '#')
r.put(14, 10, 'Z')
r.put(14, 11, '.')
r.put(14, 12, '.')
r.bottom(14)
r.many('C', [(6, 4), (21, 7)])
r.many('P', [(10, 4), (18, 4)])
r.many('m', [(12, 7), (24, 3)])
add(5, 'Crystal Works', (122, 12), r, [((0, 6), 3, (28, 6), 'left'), ((14, 13), 7, (14, 2), 'down')],
    spawns=[(18, 7, 'golem'), (24, 5, 'archer')], pickups=[((3, 8), 'mana')])

# 7 Collapsed Drift: a crystal lowers the bridge over the shaft ---------------
r = Room(30, 12, faces(30, 6, 3))
r.top(14)
r.rect(2, 5, 27, 6, '0')
r.put(20, 5, 'J')
r.put(20, 6, 'J')
r.put(10, 3, 'C')
r.many('X', [(26, 2), (27, 2)])
r.many('m', [(6, 8), (24, 9)])
r.bottom(20)
add(7, 'Collapsed Drift', (122, 30), r, [((14, 1), 5, (14, 12), 'up'), ((20, 11), 8, (20, 2), 'down')],
    spawns=[(6, 9, 'bat'), (24, 9, 'bat')], pickups=[((3, 9), 'arrows')])

# 8 Lift Chamber: a cart, then a block over its wreck -------------------------
r = Room(28, 16, faces(28, 6, 3))
r.top(20)
r.rect(12, 2, 13, 14, '0')
r.rect(14, 8, 24, 8, '-')
r.put(22, 8, 'h')
r.put(18, 11, 'B')
r.many('V', [(16, 5), (20, 5), (16, 11)])
r.many('P', [(24, 4), (24, 12), (5, 4), (5, 12)])
r.many('m', [(7, 8), (22, 13)])
r.left(8)
add(8, 'Lift Chamber', (122, 44), r, [((20, 1), 7, (20, 10), 'up'), ((0, 8), 9, (28, 8), 'left')],
    spawns=[(25, 10, 'golem'), (6, 6, 'bat'), (8, 12, 'archer')], pickups=[((3, 13), 'potion')])

# 9 Deep Workings: the gate needs the foreman's key ---------------------------
r = Room(30, 16, faces(30, 6, 4))
r.right(8)
r.rect(5, 2, 5, 14, '#')
r.put(5, 8, 'G')
r.left(8)
r.many('P', [(10, 4), (16, 4), (22, 4), (10, 12), (16, 12), (22, 12)])
r.rect(8, 8, 26, 8, '-')
r.many('m', [(13, 6), (19, 10), (25, 6)])
add(9, 'Deep Workings', (90, 50), r, [((29, 8), 8, (1, 8), 'right'), ((0, 8), 11, (28, 8), 'left')],
    spawns=[(14, 6, 'golem'), (20, 10, 'golem'), (18, 7, 'bat')], pickups=[((27, 13), 'gold')])

# 11 Pump Room: cart and block across a two-wide shaft ------------------------
r = Room(30, 16, faces(30, 6, 3))
r.right(8)
r.rect(13, 2, 14, 14, '0')
r.rect(15, 8, 25, 8, '-')
r.put(23, 8, 'h')
r.put(21, 11, 'B')
r.many('V', [(18, 4), (18, 12)])
r.many('P', [(26, 4), (26, 12), (4, 4), (4, 12)])
r.many('m', [(8, 7), (20, 14)])
r.top(6)
r.left(8)
add(11, 'Pump Room', (58, 50), r,
    [((29, 8), 9, (1, 8), 'right'), ((6, 1), 12, (12, 10), 'up'), ((0, 8), 13, (28, 7), 'left')],
    spawns=[(8, 10, 'golem'), (25, 13, 'bat'), (5, 6, 'archer')], pickups=[((27, 2), 'mana')])

# 12 Ventilation Shaft (optional) ----------------------------------------------
r = Room(24, 12, faces(24, 5, 2))
r.bottom(12)
r.many('V', [(6, 4), (10, 7), (14, 4), (18, 7)])
r.many('u', [(2, 2), (21, 2)])
r.many('m', [(4, 8), (20, 4)])
add(12, 'Ventilation Shaft', (60, 32), r, [((12, 11), 11, (6, 2), 'down')],
    spawns=[(8, 9, 'bat'), (16, 9, 'bat')],
    pickups=[((12, 2), 'mana'), ((3, 9), 'arrows'), ((20, 9), 'gold')])

# 13 Iron Gate Hall: two crystals, a seal, the last shrine ---------------------
r = Room(30, 14, faces(30, 6, 3))
r.right(7)
r.rect(7, 2, 7, 12, '#')
r.put(7, 7, 'Z')
r.many('C', [(20, 3), (12, 11)])
r.put(24, 10, 'A')
r.many('P', [(11, 4), (17, 4), (23, 4), (17, 10)])
r.many('m', [(14, 7), (26, 4)])
r.bottom(4)
add(13, 'Iron Gate Hall', (26, 50), r, [((29, 7), 11, (1, 8), 'right'), ((4, 13), 14, (24, 2), 'down')],
    spawns=[(15, 8, 'golem'), (22, 6, 'archer'), (10, 3, 'bat')], pickups=[((3, 3), 'potion')])

# 14 The Forge: the Iron Guardian's hall --------------------------------------
r = Room(30, 18, faces(30, 5, 3))
r.top(24)
r.rect(26, 2, 27, 16, '#')
r.put(26, 12, 'Z')
r.put(27, 12, '.')
r.many('V', [(6, 5), (19, 5), (6, 13), (19, 13)])
r.many('m', [(10, 9), (17, 9), (12, 4), (14, 14)])
r.many('X', [(2, 2), (3, 2)])
r.right(12)
add(14, 'The Forge', (0, 66), r, [((24, 1), 13, (4, 12), 'up'), ((29, 12), 15, (2, 5), 'right')],
    pickups=[((2, 15), 'mana'), ((24, 15), 'potion')])

# 15 The Descent ---------------------------------------------------------------
r = Room(20, 11, faces(20, 5, 2))
r.left(5)
r.put(12, 5, 'v')
r.many('P', [(8, 3), (16, 3), (8, 7), (16, 7)])
add(15, 'The Descent', (32, 70), r, [((0, 5), 14, (28, 12), 'left')],
    pickups=[((4, 8), 'potion'), ((8, 5), 'equip:1')])

assert all(ROOMS), [i for i, r_ in enumerate(ROOMS) if not r_]

# the Iron Guardian: armoured; Lightning overloads it, and only then does it feel a blow
BOSS_ROOM_I = 14
BOSS = dict(room=BOSS_ROOM_I, pos=(13, 9), sprite='iron', minion='bat', hp=120)
