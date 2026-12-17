# Shadows of the Deep

A top-down dungeon crawler for the Atari 8-bit computers with **VBXE**.

Kira descends through nine levels of a forgotten kingdom beneath the mountains. The levels are:

1. the Forgotten Crypt
2. the Fungal Caverns
3. the Sunken Ruins
4. the Abandoned Mines
5. the Crystal Grotto
6. the Burning Depths
7. the Sorcerer's Labyrinth
8. the Obsidian Fortress
9. the Obsidian Throne

Along the way she fights with sword, bow and six spells, and solves each level's puzzles. She can also hunt down 21 secrets and 10 treasures.

## Download

| File | What it is |
|---|---|
| [`release/SOTD.CAR`](release/SOTD.CAR) | 1MB Atarimax cartridge image, the whole game |
| [`release/SOTD.XEX`](release/SOTD.XEX) | The whole game as an executable, for machines with 320K or more (256K extended RAM) |
| [`release/SOTD_Manual.pdf`](release/SOTD_Manual.pdf) | The player's manual |

## Requirements

- An Atari 800XL/130XE or compatible with **VBXE**: the FX core at `$D640` or `$D740`.
- NTSC.
- **Cartridge:** any machine that can run a 1MB Atarimax cart, such as an UltimateCart or an AVG/SIDE cart, or Altirra (*File > Attach Cartridge*).
- **XEX:** at least 256K of extended RAM. Without it the game says so and stops. At 19,200 baud the 285K XEX takes a few minutes to load, so use high-speed SIO with FujiNet or SIO2PC.

## Controls

| Key | Action |
|---|---|
| Joystick 1 | Walk |
| Fire | Use the armed weapon (sword thrust or bow shot) |
| OPTION | Switch sword / bow |
| Space | Cast the selected spell |
| SELECT | Next spell |
| H / J | Health / mana potion |
| M | Automap |
| I | Inventory |
| R | Read this level's journal pages again |
| N | Music on / off |
| P or START | Pause |
| Esc | Quit |

On the title screen, choose **Normal** or **Hard** before pressing fire.

## Building from source

You need:

- Python 3 with Pillow and ReportLab
- [MADS](https://github.com/tebe6502/Mad-Assembler) on your `PATH`

Then run:

```sh
sh build.sh                    # build/sotd.car, build/sotd.rom, build/sotd_full.xex
python3 tools/make_manual.py   # build/SOTD_Manual.pdf
```

`build.sh` does the following, in order:

1. Generates all the art, rooms, music and text from the Python tools.
2. Assembles the game and the bosses' code overlays.
3. Packs the 1MB cartridge.
4. Crunches the levels into extended-RAM banks for the full-game XEX.

The source is laid out like this:

| Path | Contents |
|---|---|
| `src/` | Game source (6502, MADS). `sotd.s` is run through `tools/pp.py` for `@local` labels. |
| `src/lvl_*.s`, `src/boss_*.s` | Per-level code and boss overlays |
| `cart/` | Atarimax bank-0 stub and loader |
| `tools/` | Asset generators: palette, sprites, tiles, rooms, music, story text, title screen, level balance, cartridge and XEX packers, manual |
| `tools/harness/` | 6502 + VBXE test harness, used for automated checks (C++) |
| `docs/DEVELOPMENT_NOTES.txt` | The full milestone-by-milestone development log, engine notes and memory map |

## Credits

The game was designed by Atari8guy. The code was written by Claude Opus 5.5.
