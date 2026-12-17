"""Shared palette for Shadows of the Deep (VBXE overlay palette 1).

Index 0 is black. Indices 1..127 are normal colours. Index 128+n is a dimmed
copy of index n, so a fogged tile is simply the tile XORed with $80 by the
blitter (index 0 becomes 128, which is also black).
"""

def hx(s):
    s = s.lstrip('#')
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))

# name -> rgb.  Order is the index order (starting at 1).
COLORS = [
    # crypt stone (blue-grey)
    ('st0', '#14171f'), ('st1', '#20252f'), ('st2', '#2e3542'), ('st3', '#424b5c'),
    ('st4', '#5b6679'), ('st5', '#7a8599'), ('st6', '#a0aabb'),
    # floor flagstones
    ('fl0', '#121318'), ('fl1', '#1c1e25'), ('fl2', '#272a33'), ('fl3', '#333743'),
    ('fl4', '#414654'), ('fl5', '#525868'),
    # moss
    ('mo1', '#1f2a1e'), ('mo2', '#2c3d27'), ('mo3', '#3e5530'),
    # torch glow / amber
    ('am1', '#3a2a1c'), ('am2', '#5e3f22'), ('am3', '#8a5a2a'), ('am4', '#b87a34'),
    # flame (animated entries)
    ('fa1', '#ffe68a'), ('fa2', '#ffa030'), ('fa3', '#d8441a'),
    # wood + iron
    ('wd0', '#22160e'), ('wd1', '#3c2615'), ('wd2', '#5a3a1f'), ('wd3', '#7a512b'),
    ('ir1', '#3a3d46'), ('ir2', '#5f6470'), ('ir3', '#8a909c'),
    # bone
    ('bn0', '#5e5a4c'), ('bn1', '#8e8874'), ('bn2', '#bdb59c'), ('bn3', '#e2dac2'),
    # cobweb
    ('cw1', '#6a707c'), ('cw2', '#a3a9b4'),
    # pottery
    ('po1', '#4a2a1c'), ('po2', '#74412a'), ('po3', '#9c5e3a'), ('po4', '#c07c50'),
    # gold
    ('go1', '#7a5a1c'), ('go2', '#b8902e'), ('go3', '#e8c45a'), ('go4', '#fff0a0'),
    # heroine
    ('K', '#120a12'), ('H', '#1e1a28'), ('h', '#3c3c5c'), ('h2', '#5a5a80'),
    ('S', '#f2cfb4'), ('s', '#c99c84'), ('E', '#2a1618'),
    ('R', '#d42c2c'), ('r', '#9e1c24'), ('d', '#5c0e1a'), ('X', '#ff6a54'),
    ('y', '#dcb444'), ('p', '#3a2632'), ('B', '#2a1e28'), ('b', '#4c3c4a'),
    ('W', '#e8ecf4'), ('w', '#8e98aa'), ('L', '#6b4424'),
    # panel / UI
    ('ui0', '#0c0d14'), ('ui1', '#161a26'), ('ui2', '#252b3c'), ('ui3', '#3b4560'),
    ('ui4', '#5d6a8a'), ('ui5', '#8e9cc0'),
    ('txt', '#e8e8f4'), ('txd', '#9aa0b8'),
    ('hp1', '#4a1016'), ('hp2', '#a01c24'), ('hp3', '#e03434'), ('hp4', '#ff8a7a'),
    ('mp1', '#141c4c'), ('mp2', '#2a44a8'), ('mp3', '#4a78ff'), ('mp4', '#a8c4ff'),
    ('gr1', '#1e4a2a'), ('gr2', '#3a8a48'), ('gr3', '#7ad07a'),
    ('fb1', '#ff5a1a'), ('fb2', '#ffb030'), ('fb3', '#fff0a0'),
    # ice / frost
    ('ic1', '#2a5a8a'), ('ic2', '#62b8ea'), ('ic3', '#d4f2ff'),
    # shrine glow (animated entries)
    ('sg1', '#2ad0c0'), ('sg2', '#8af4e8'), ('sg3', '#e8fffa'),
    # tome
    ('pu1', '#3a1e5a'), ('pu2', '#7040a8'), ('pu3', '#a878e0'),
    # heal
    ('he1', '#2a8a3a'), ('he2', '#6ae070'),
    # giant rat
    ('rt0', '#2b2420'), ('rt1', '#4b3f36'), ('rt2', '#6f5f51'), ('rt3', '#988672'),
    ('rtp', '#c48a86'),
    # archer hood / quiver
    ('ah1', '#2a2236'), ('ah2', '#463a58'), ('ah3', '#66597c'),
    # fungal crawler, spore clouds
    ('cr1', '#3e2a4a'), ('cr2', '#6e4e7e'), ('cr3', '#a07cb0'), ('cr4', '#d2b6dc'),
    ('sp1', '#5a6a1a'), ('sp2', '#9ab032'), ('sp3', '#d8e86a'),
    # water (Sunken Ruins): deep to shallow, foam
    ('wa0', '#050d1a'), ('wa1', '#0a1a30'), ('wa2', '#102b4a'), ('wa3', '#1a446a'),
    ('wa4', '#2f6e96'), ('wa5', '#6fb8d8'), ('wa6', '#c4ecf6'),
    # the health bar's own reds (the heartbeat flashes these, nothing else)
    ('hb3', '#e03434'), ('hb4', '#ff8a7a'),
]

INDEX = {}
PAL = [(0, 0, 0)] * 256
for i, (n, c) in enumerate(COLORS, start=1):
    assert n not in INDEX, n
    INDEX[n] = i
    PAL[i] = hx(c)
assert len(COLORS) < 128

# dimmed copies at +128: darker, slightly bluish (remembered architecture)
for i in range(1, 128):
    r, g, b = PAL[i]
    lum = 0.30 * r + 0.59 * g + 0.11 * b
    k = 0.32
    PAL[128 + i] = (int((r * 0.6 + lum * 0.4) * k), int((g * 0.6 + lum * 0.4) * k),
                    int(min(255, (b * 0.6 + lum * 0.4) * k * 1.25)))
PAL[128] = (0, 0, 0)

# flame animation sets (fa1, fa2, fa3) cycled at runtime
FLAME_SETS = [
    ('#ffe68a', '#ffa030', '#d8441a'),
    ('#fff2b0', '#ffb040', '#e05020'),
    ('#ffd870', '#f08a28', '#c03814'),
    ('#ffeaa0', '#ff9a34', '#d84a1c'),
]
# torch glow cycles a little too (am3, am4)
GLOW_SETS = [
    ('#8a5a2a', '#b87a34'),
    ('#94622e', '#c4843a'),
    ('#825428', '#ac7230'),
    ('#8e5c2c', '#bc7e36'),
]


SHRINE_SETS = [
    ('#2ad0c0', '#8af4e8', '#e8fffa'),
    ('#22b8b0', '#70e0d8', '#c8f8f0'),
    ('#1ea0a0', '#5ac8c8', '#a8eee8'),
    ('#22b8b0', '#70e0d8', '#c8f8f0'),
]


def idx(name):
    return INDEX[name]


def palette_bytes():
    out = bytearray()
    for r, g, b in PAL:
        out += bytes((r, g, b))
    return bytes(out)
