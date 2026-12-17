"""Level themes: two POKEY voices (channels 3 and 4), 64 kHz clock, pure tone.

Each tune is written as note names, one step = an eighth note; '.' keeps the last
note sounding (it fades).  A level's tune is stored in its level block, so the
music changes when you take the stairs.  python3 music.py renders WAV previews.
"""
FREQ = {'C3': 130.8, 'D3': 146.8, 'E3': 164.8, 'F3': 174.6, 'G3': 196.0, 'A3': 220.0,
        'Bb3': 233.1, 'B3': 246.9, 'C4': 261.6, 'C#4': 277.2, 'D4': 293.7, 'E4': 329.6,
        'F4': 349.2, 'F#4': 370.0, 'G4': 392.0, 'A4': 440.0, 'Bb4': 466.2, 'B4': 493.9,
        'C5': 523.3, 'C#5': 554.4, 'D5': 587.3, 'E5': 659.3, 'G5': 784.0}

TUNES = [
    {   # level 1, the Forgotten Crypt: slow D minor - Dm Bb Gm A / Dm F Gm A
        'name': 'crypt', 'step': 15,
        'melody': """
A4 . . F4 . . E4 F4 | D4 . . . . . . . | G4 . . Bb4 . . A4 G4 | A4 . . . E4 . . . |
D5 . . A4 . . F4 . | C5 . . A4 . . F4 . | Bb4 . . G4 . . D4 E4 | C#5 . . E4 . . A4 . |
""",
        'bass': """
D3 . . . A3 . . . | F3 . . . D3 . . . | G3 . . . D3 . . . | A3 . . . E3 . . . |
D3 . . . A3 . . . | F3 . . . C3 . . . | G3 . . . D3 . . . | A3 . . . E3 . . . |
""",
    },
    {   # level 2, the Fungal Caverns: E Phrygian, slower, high drips over a low drone
        'name': 'caverns', 'step': 18,
        'melody': """
E5 . . . B4 . . . | C5 . . B4 . . . . | E4 . . G4 . . F4 . | E4 . . . . . . . |
G4 . . . A4 . . B4 | C5 . . . B4 . . A4 | B4 . . G4 . . F4 . | E4 . . . . . G5 . |
""",
        'bass': """
E3 . . . . . E3 . | F3 . . . . . F3 . | E3 . . . C3 . . . | E3 . . . B3 . . . |
C3 . . . . . C3 . | D3 . . . . . D3 . | E3 . . . F3 . . . | E3 . . . B3 . . . |
""",
    },
    {   # level 3, the Sunken Ruins: A dorian in a rolling 6/8, like water lapping on stone
        'name': 'ruins', 'step': 16,
        'melody': """
E4 A4 C5 . B4 A4 | D4 G4 B4 . A4 G4 | C4 F4 A4 . G4 F4 | E4 . B4 . G4 . |
A4 . C5 E5 . D5 | C5 . A4 F#4 . A4 | A4 . F4 . E4 . | E4 . . . . . |
""",
        'bass': """
A3 . . E3 . . | G3 . . D3 . . | F3 . . C3 . . | E3 . . B3 . . |
A3 . . E3 . . | D3 . . A3 . . | F3 . . C3 . . | E3 . . . . . |
""",
    },
    {   # level 4, the Abandoned Mines: G minor over a pick-and-hammer bass
        'name': 'mines', 'step': 14,
        'melody': """
G4 . . Bb4 . . A4 G4 | D4 . . . . . F4 . | F4 . . A4 . . G4 F4 | D4 . . . A4 . . . |
D5 . . C5 . Bb4 A4 . | Bb4 . . A4 . F4 D4 . | C5 . Bb4 . A4 . G4 . | F#4 . . A4 . . D4 . |
""",
        'bass': """
G3 . G3 . D3 . G3 . | G3 . G3 . D3 . G3 . | F3 . F3 . C3 . F3 . | D3 . D3 . A3 . D3 . |
G3 . G3 . D3 . G3 . | Bb3 . Bb3 . F3 . Bb3 . | C3 . C3 . G3 . C3 . | D3 . D3 . A3 . D3 . |
""",
    },
    {   # level 5, the Crystal Grotto: chiming A-minor arpeggios over slow, open fifths
        'name': 'grotto', 'step': 15,
        'melody': """
A4 C5 E5 . C5 E5 . . | B4 D5 E5 . D5 E5 . . | A4 C5 F4 . A4 C5 . . | G4 B4 D5 . B4 G4 . . |
E5 . D5 C5 . B4 . . | C5 . B4 A4 . G4 . . | A4 C5 E5 G5 E5 C5 . . | C#5 . E5 . A4 . . . |
""",
        'bass': """
A3 . . . E3 . . . | G3 . . . D3 . . . | F3 . . . C3 . . . | G3 . . . D3 . . . |
C3 . . . G3 . . . | F3 . . . C3 . . . | A3 . . . E3 . . . | E3 . . . A3 . . . |
""",
    },
    {   # level 6, the Burning Depths: E phrygian, a pounding bass under a wailing line
        'name': 'depths', 'step': 13,
        'melody': """
E5 . D5 . E5 . . . | D5 . C5 . B4 . . . | C5 . B4 . A4 . G4 . | F4 . . . E4 . . . |
E5 . . G5 E5 . D5 . | D5 . . E5 D5 . C5 . | C5 . B4 . C5 . D5 . | E5 . . . . . . . |
""",
        'bass': """
E3 . E3 E3 . E3 F3 . | E3 . E3 E3 . E3 D3 . | A3 . A3 A3 . A3 G3 . | F3 . F3 F3 . E3 . . |
E3 . E3 E3 . E3 F3 . | D3 . D3 D3 . D3 C3 . | A3 . A3 A3 . G3 F3 . | E3 . E3 . E3 . E3 . |
""",
    },
    {   # level 7, the Sorcerer's Labyrinth: B minor, eerie, wandering, in 3/4
        'name': 'laby', 'step': 16,
        'melody': """
B4 . D5 . E5 . | F#4 . D5 . C#5 . | D5 . B4 . F#4 . | G4 . . . A4 . |
B4 . C#5 . D5 . | E5 . G5 . E5 . | E5 . D5 . C#5 . | B4 . . . . . |
""",
        'bass': """
B3 . . . D3 . | G3 . . . E3 . | B3 . . . D3 . | E3 . . . G3 . |
G3 . . . D3 . | C3 . . . E3 . | G3 . . . E3 . | B3 . . . D3 . |
""",
    },
    {   # level 8, the Obsidian Fortress: a grim D-minor march over a tramping bass
        'name': 'fortress', 'step': 14,
        'melody': """
D4 . D4 D4 F4 . A4 . | G4 . F4 . E4 . . . | F4 . F4 F4 A4 . D5 . | C5 . Bb4 . A4 . . . |
D5 . . C5 Bb4 . A4 . | G4 . . A4 Bb4 . G4 . | A4 . F4 . E4 . C#4 . | D4 . . . . . . . |
""",
        'bass': """
D3 . A3 . D3 . A3 . | C3 . G3 . C3 . G3 . | D3 . A3 . D3 . A3 . | F3 . C3 . F3 . A3 . |
Bb3 . F3 . Bb3 . F3 . | G3 . D3 . G3 . D3 . | A3 . E3 . A3 . E3 . | D3 . A3 . D3 . . . |
""",
    },
    {   # level 9, the Obsidian Throne: slow, low, an E-minor dirge
        'name': 'throne', 'step': 18,
        'melody': """
E4 . . . . . D4 . | E4 . . . G4 . . . | A4 . . . G4 . E4 . | D4 . . . . . . . |
E4 . . . . . D4 . | C4 . . . B3 . . . | A3 . . . C4 . B3 . | E3 . . . . . . . |
""",
        'bass': """
E3 . . . B3 . . . | E3 . . . B3 . . . | A3 . . . E3 . . . | G3 . . . D3 . . . |
C3 . . . G3 . . . | A3 . . . E3 . . . | F3 . . . C3 . . . | E3 . . . B3 . . . |
""",
    },
]


def audf(name):
    return round(63921 / (2 * FREQ[name]) - 1)


def steps(s):
    return [t for t in s.split() if t != '|']


def tune_tables(lv):
    """(notes[32], melody[128], bass[128], length, step) for the level block;
    lv is the tune's name (a level's MUSIC) or a level number"""
    if isinstance(lv, str):
        t = [t for t in TUNES if t['name'] == lv][0]
    else:
        t = TUNES[min(lv, len(TUNES) - 1)]
    mel, bas = steps(t['melody']), steps(t['bass'])
    assert len(mel) == len(bas) and 8 <= len(mel) <= 128, (len(mel), len(bas))
    names = sorted({n for n in mel + bas if n != '.'}, key=lambda n: -FREQ[n])
    assert len(names) < 32
    ix = {n: i + 1 for i, n in enumerate(names)}
    notes = [0] + [audf(n) for n in names]
    return (notes + [0] * (32 - len(notes)), [ix.get(n, 0) for n in mel] + [0] * (128 - len(mel)),
            [ix.get(n, 0) for n in bas] + [0] * (128 - len(bas)), len(mel), t['step'])


def render_wav(lv, path, loops=2):
    """preview: square waves at the POKEY pitches with the same envelopes."""
    import wave, struct
    t = TUNES[lv]
    rate = 22050
    mel, bas = steps(t['melody']), steps(t['bass'])
    spf = rate // 60
    out = []
    mv = bv = 0
    mf = bf = None
    ph1 = ph2 = 0.0
    for _ in range(loops):
        for m, b in zip(mel, bas):
            if m != '.':
                mf = 63921 / (2 * (audf(m) + 1)); mv = 28
            if b != '.':
                bf = 63921 / (2 * (audf(b) + 1)); bv = 20
            for fr in range(t['step']):
                for _s in range(spf):
                    v = 0
                    if mf:
                        ph1 = (ph1 + mf / rate) % 1; v += (mv >> 2) * (1 if ph1 < .5 else -1)
                    if bf:
                        ph2 = (ph2 + bf / rate) % 1; v += (bv >> 2) * (1 if ph2 < .5 else -1)
                    out.append(int(v * 1500))
                if mv > 4: mv -= 1
                if bv > 8 and fr % 2: bv -= 1
    w = wave.open(path, 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
    w.writeframes(b''.join(struct.pack('<h', max(-32767, min(32767, s))) for s in out)); w.close()


if __name__ == '__main__':
    for lv, t in enumerate(TUNES):
        render_wav(lv, '../build/theme_%d_%s.wav' % (lv + 1, t['name']))
