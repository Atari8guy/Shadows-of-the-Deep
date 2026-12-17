"""Forgotten Crypt rooms for Milestone 3.

Map legend:
  #  wall              T  wall face with torch   c  wall face with cobweb
  D  door in a wall face (opens when you walk into it)
  x  cracked wall face
  .  floor             m  mossy floor            P  column (capital drawn above)
  S  sarcophagus (S then s)    U  urn    r  rubble   b  bones   k  skull
  v  stairs down       @  heroine start (floor)
  E  exit floor (walking onto it leaves the room)
  G  locked iron gate (floor tile; needs a key)
  A  checkpoint shrine
  H  secret wall (looks cracked; Fireball or Reveal opens it, then walk in)
  Y  brazier (Fireball lights it)   C  crystal (Lightning charges it)
  O  floor plate   B  stone block (push it)   Z  gate held by a magic seal

Coordinates in exits/spawns/pickups are tile (x, y) in the unpadded map.
World (wx, wy) places each room on the automap, in tiles.
"""

ROOMS = [
    {   # 0
        'name': 'Entrance Hall',
        'world': (12, 14),
        'map': [
            "################################",
            "##cT####c##DT######T###c####T###",
            "##..................##........##",
            "##..P....P....P.....##........##",
            "##.......m..........##.Ss..U..##",
            "##...b..............x#........##",
            "##..P....P....P...........k...##",
            "##........................m...##",
            "##.m..k......b......##.Ss..Ss.##",
            "##..P....P....P.....##........##",
            "##..................##..b..r..##",
            "##.....m............##U.......##",
            "#######..############..#########",
            "####T##..###T#####c##..##T######",
            "##....r.......................##",
            "##.m.............A.........b..GE",
            "E............@.......U.....r..##",
            "##..k..........m..............##",
            "################.###############",
            "################E###############",
        ],
        'exits': [((11, 1), 1, (11, 11), 'up'),
                  ((0, 16), 2, (9, 4), 'left'),
                  ((31, 15), 3, (2, 5), 'right'),
                  ((16, 19), 10, (12, 2), 'down')],
        'spawns': [(12, 7), (25, 6), (22, 15)],
        'pickups': [],
    },
    {   # 1
        'name': 'Ossuary',
        'world': (12, 0),
        'map': [
            "########################",
            "##T#####c##D##T#####cT##",
            "##.k........b.......k.##",
            "##..P....P....P....P..##",
            "##....................##",
            "##.b..Ss........Ss..b.##",
            "##....................##",
            "##..k.................##",
            "##....b..........r....##",
            "##..P....P....P....P..##",
            "##....................##",
            "##........m...........##",
            "##.A..................##",
            "###########E############",
        ],
        'exits': [((11, 13), 0, (11, 2), 'down'),
                  ((11, 1), 5, (17, 6), 'up')],
        'spawns': [(6, 6), (16, 8)],
        'pickups': [((11, 6), 'key'), ((19, 11), 'arrows')],
    },
    {   # 2
        'name': 'West Chamber',
        'world': (0, 26),
        'map': [
            "############",
            "##T##cH#T###",
            "##..U..U..##",
            "##........##",
            "##.........E",
            "##.k....b.##",
            "##U......U##",
            "############",
            "############",
        ],
        'exits': [((11, 4), 0, (2, 16), 'right'),
                  ((6, 1), 4, (14, 12), 'up')],
        'spawns': [],
        'pickups': [((5, 3), 'potion'), ((7, 5), 'tome:1')],
    },
    {   # 3
        'name': 'Vault',
        'world': (44, 24),
        'map': [
            "##############",
            "##T###c###T###",
            "##..........##",
            "##.U......U.##",
            "##..........##",
            "E...........##",
            "##..Ss..Ss..##",
            "##..........##",
            "##############",
            "##############",
        ],
        'exits': [((0, 5), 0, (29, 15), 'left')],
        'spawns': [(7, 4)],
        'pickups': [((5, 2), 'gold'), ((8, 2), 'gold'), ((6, 7), 'gold'), ((10, 7), 'mana')],
    },
]

ROOMS.append({   # 4
    'name': 'Puzzle Chamber',
    'world': (-8, 11),
    'map': [
        "####################",
        "####.#####.#########",
        "####.#####.#########",
        "##T#Z#c###Z##T######",
        "##................##",
        "##.Y.Y....O.......##",
        "##................##",
        "##................##",
        "##........B.......##",
        "##................##",
        "##.k..............##",
        "##........m.......##",
        "##................##",
        "##############.#####",
        "##############E#####",
    ],
    'exits': [((14, 14), 2, (6, 2), 'down')],
    'spawns': [],
    'pickups': [((4, 1), 'equip:0'), ((10, 1), 'potion')],
})

from rooms_crypt2 import MORE
ROOMS += MORE

START_ROOM = 0
STORY = 0                               # story page shown as the level begins (story.py)
MIN_W, MIN_H = 20, 11          # viewport is 20 x 10.5 tiles
