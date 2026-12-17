"""Shadows of the Deep - the player's manual (build/SOTD_Manual.pdf).
Half-letter booklet pages; the cover uses the title artwork (tools/title_src.png)."""
import os
from reportlab.lib.pagesizes import inch
from reportlab.lib import colors
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.enums import TA_CENTER, TA_JUSTIFY
from reportlab.platypus import (BaseDocTemplate, PageTemplate, Frame, Paragraph, Spacer, Table,
                                TableStyle, Image, PageBreak, KeepTogether, NextPageTemplate)
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'build', 'SOTD_Manual.pdf')
SHOTS = os.environ.get('SHOTS', '/tmp/man')
W, H = 5.5 * inch, 8.5 * inch
M = 0.55 * inch

pdfmetrics.registerFont(TTFont('Head', '/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf'))
pdfmetrics.registerFont(TTFont('HeadC', '/usr/share/fonts/truetype/dejavu/DejaVuSerifCondensed-Bold.ttf'))

PAPER = colors.HexColor('#f6efdf')
INK = colors.HexColor('#2a2118')
RED = colors.HexColor('#8e1f1a')
GOLD = colors.HexColor('#b8892e')
DARK = colors.HexColor('#100c0a')
SHADE = colors.HexColor('#e9dfc8')

body = ParagraphStyle('body', fontName='Times-Roman', fontSize=10, leading=13, textColor=INK,
                      alignment=TA_JUSTIFY, spaceAfter=6)
small = ParagraphStyle('small', parent=body, fontSize=8.5, leading=11, alignment=0, spaceAfter=0)
cap = ParagraphStyle('cap', parent=body, fontName='Times-Italic', fontSize=8.5, leading=10.5,
                     alignment=TA_CENTER, textColor=colors.HexColor('#5a4a3a'), spaceAfter=10)
h1 = ParagraphStyle('h1', fontName='Head', fontSize=17, leading=21, textColor=RED, spaceBefore=4,
                    spaceAfter=4)
h2 = ParagraphStyle('h2', fontName='HeadC', fontSize=11.5, leading=14, textColor=RED, spaceBefore=8,
                    spaceAfter=3, keepWithNext=1)
quote = ParagraphStyle('quote', parent=body, fontName='Times-Italic', fontSize=10.5, leading=14,
                       leftIndent=10, rightIndent=10)
cell = ParagraphStyle('cell', parent=body, fontSize=9, leading=11, alignment=0, spaceAfter=0)
cellb = ParagraphStyle('cellb', parent=cell, fontName='Times-Bold')


def P(t, s=body):
    return Paragraph(t, s)


def rule():
    t = Table([['']], colWidths=[W - 2 * M], rowHeights=[4])
    t.setStyle(TableStyle([('LINEABOVE', (0, 0), (-1, -1), 0.8, GOLD)]))
    return t


def section(title):
    return [P(title, h1), rule(), Spacer(1, 4)]


def table(rows, widths, head=True):
    data = [[P(c, cellb if (head and i == 0) else cell) for c in r] for i, r in enumerate(rows)]
    t = Table(data, colWidths=widths, repeatRows=1 if head else 0)
    st = [('VALIGN', (0, 0), (-1, -1), 'TOP'),
          ('LINEBELOW', (0, 0), (-1, -1), 0.4, colors.HexColor('#cbb894')),
          ('TOPPADDING', (0, 0), (-1, -1), 3), ('BOTTOMPADDING', (0, 0), (-1, -1), 3),
          ('LEFTPADDING', (0, 0), (-1, -1), 4), ('RIGHTPADDING', (0, 0), (-1, -1), 4)]
    if head:
        st += [('BACKGROUND', (0, 0), (-1, 0), SHADE), ('LINEBELOW', (0, 0), (-1, 0), 0.8, GOLD)]
    t.setStyle(TableStyle(st))
    return t


def shot(name, caption, width=W - 2 * M - 30):
    fn = os.path.join(SHOTS, name + '.png')
    if not os.path.exists(fn):
        return []
    from PIL import Image as PI
    w, h = PI.open(fn).size
    im = Image(fn, width=width, height=width * h / w)
    frame = Table([[im]], colWidths=[width + 6])
    frame.setStyle(TableStyle([('BOX', (0, 0), (-1, -1), 1.2, DARK),
                               ('BACKGROUND', (0, 0), (-1, -1), DARK),
                               ('LEFTPADDING', (0, 0), (-1, -1), 3), ('RIGHTPADDING', (0, 0), (-1, -1), 3),
                               ('TOPPADDING', (0, 0), (-1, -1), 3), ('BOTTOMPADDING', (0, 0), (-1, -1), 3)]))
    return [KeepTogether([Spacer(1, 4), frame, Spacer(1, 3), P(caption, cap)])]


# ---------------------------------------------------------------- page art
def cover(c, doc):
    c.saveState()
    c.setFillColor(DARK)
    c.rect(0, 0, W, H, stroke=0, fill=1)
    from PIL import Image as PI
    src = os.path.join(HERE, 'title_src.png')
    iw, ih = PI.open(src).size
    # the picture, full width, a little below the top
    pw = W
    ph = pw * ih / iw
    top = H - 1.05 * inch
    c.drawImage(src, 0, top - ph, pw, ph)
    # title over the dark band above it
    c.setFillColor(GOLD)
    c.setFont('Head', 26)
    c.drawCentredString(W / 2, H - 0.72 * inch, 'Shadows of the Deep')
    y = top - ph - 0.45 * inch
    c.setFillColor(colors.HexColor('#e8d9b5'))
    c.setFont('Times-Italic', 13)
    c.drawCentredString(W / 2, y, 'A dungeon crawl beneath the forgotten kingdom')
    c.setStrokeColor(GOLD)
    c.setLineWidth(0.8)
    c.line(W / 2 - 1.3 * inch, y - 14, W / 2 + 1.3 * inch, y - 14)
    c.setFont('Head', 13)
    c.setFillColor(GOLD)
    c.drawCentredString(W / 2, y - 38, "PLAYER'S MANUAL")
    c.setFont('Times-Roman', 10)
    c.setFillColor(colors.HexColor('#cfc0a0'))
    c.drawCentredString(W / 2, 0.95 * inch, 'For Atari 8-bit computers with VBXE')
    c.drawCentredString(W / 2, 0.95 * inch - 13, 'Cartridge (1MB) and XEX editions')
    c.setFont('Times-Italic', 9)
    c.drawCentredString(W / 2, 0.55 * inch, 'A game designed by Atari8guy')
    c.restoreState()


def page(c, doc):
    c.saveState()
    c.setFillColor(PAPER)
    c.rect(0, 0, W, H, stroke=0, fill=1)
    c.setStrokeColor(GOLD)
    c.setLineWidth(0.6)
    c.rect(0.3 * inch, 0.3 * inch, W - 0.6 * inch, H - 0.6 * inch)
    c.setFont('Times-Italic', 8)
    c.setFillColor(colors.HexColor('#7a6a55'))
    c.drawCentredString(W / 2, 0.42 * inch, '- %d -' % (doc.page - 1))
    c.drawCentredString(W / 2, H - 0.47 * inch, 'Shadows of the Deep')
    c.restoreState()


def back(c, doc):
    c.saveState()
    c.setFillColor(DARK)
    c.rect(0, 0, W, H, stroke=0, fill=1)
    c.setFillColor(GOLD)
    c.setFont('Head', 16)
    c.drawCentredString(W / 2, H / 2 + 60, 'Shadows of the Deep')
    c.setFillColor(colors.HexColor('#e8d9b5'))
    c.setFont('Times-Italic', 11)
    lines = ["Beneath the mountains lies a kingdom no one living remembers.",
             "Its wells run black. Something stirs below.",
             "",
             "Nine levels. Five great foes. One torch."]
    for i, l in enumerate(lines):
        c.drawCentredString(W / 2, H / 2 + 25 - i * 16, l)
    c.setFont('Times-Roman', 9)
    c.setFillColor(colors.HexColor('#a89878'))
    c.drawCentredString(W / 2, 1.0 * inch, 'A game designed by Atari8guy  -  Code by Opus 5.5')
    c.restoreState()


# ---------------------------------------------------------------- content
def content():
    s = []
    s.append(NextPageTemplate('page'))
    s.append(PageBreak())

    # ---- contents
    s += section('Contents')
    names = ['The Legend', 'Getting Started', 'Controls', 'The Screen', 'Exploring the Deep', 'Combat',
             'Spells', 'Items and Equipment', 'Shrines and Offerings', 'The Nine Levels', 'Bestiary',
             'Hints from Those Who Came Before', 'Credits']
    s.append(table([[t, str(PAGES.get(t, ''))] for t in names], [W - 2 * M - 40, 40], head=False))
    s.append(PageBreak())

    # ---- legend
    s += section('The Legend')
    s.append(P("Beneath the mountains lies a kingdom no one living remembers. Its people found a "
               "power deep in the earth and built temples and forges to master it. Then the light "
               "went out. Now the wells run black and something stirs below.", quote))
    s.append(P("Kira, in her red armour, lights her torch at the old crypt door and descends.", quote))
    s.append(Spacer(1, 6))
    s.append(P("You are Kira. Below the crypt lie nine levels of the old kingdom: drowned halls, "
               "abandoned mines, crystal caves, rivers of fire and, at the very bottom, the throne "
               "of the one who put the light out. Each level has its own creatures, its own puzzles "
               "and its own music. Most hold a great foe who must fall before the way down opens."))
    s.append(P("The people who lived here left notes behind as their kingdom fell. Find their journal "
               "pages and you will learn what happened - and, now and then, how to survive it."))
    s += shot('play', 'Kira in the Forgotten Crypt, torch in hand.')
    s.append(PageBreak())

    # ---- getting started
    s += section('Getting Started')
    s.append(P('What you need', h2))
    s.append(P("An Atari 8-bit computer (XL/XE or upgraded 800) with a <b>VBXE</b> graphics card "
               "(FX core) and an NTSC display. A joystick in port 1."))
    s.append(P('The cartridge edition', h2))
    s.append(P("<b>SOTD.CAR</b> is a 1MB Atarimax-style cartridge image. Run it from a cartridge "
               "emulator (or Altirra) and the game starts by itself. Any memory size will do."))
    s.append(P('The XEX edition', h2))
    s.append(P("<b>SOTD.XEX</b> is the same complete game, crunched to fit. It needs <b>extended "
               "RAM</b>: a 320K XL/XE, a 576K or 1MB upgrade, an Ultimate 1MB or similar. A stock "
               "130XE is too small. Load it from FujiNet (high-speed SIO is best - it is a large file) "
               "or from a DOS that leaves extended memory alone; a RAM disk would be overwritten."))
    s.append(P('Starting a game', h2))
    s.append(P("The title screen shows Kira and <i>Press Fire to Begin</i>. Below it, push the joystick "
               "left or right to choose a difficulty, then press fire:"))
    s.append(table([['Difficulty', 'What it means'],
                    ['Normal', 'The game as designed. About one creature in eight is a champion.'],
                    ['Hard', 'One creature in four is a champion, every blow you take is half again as '
                             'strong, and creatures leave drops half as often. Shrines work the same.']],
                   [62, W - 2 * M - 62]))
    s.append(Spacer(1, 6))
    s.append(P("A short page of story opens each new level. Press fire to read on."))
    s.append(PageBreak())

    # ---- controls
    s += section('Controls')
    s.append(table([['Control', 'Action'],
                    ['Joystick', 'Walk in four directions. Push into a door to open it, into a block to push it.'],
                    ['Fire', 'Use the armed weapon: the sword thrusts (press again for another thrust), '
                             'the bow shoots an arrow. Fire also closes the map, inventory and pages.'],
                    ['OPTION', 'Switch between sword and bow.'],
                    ['SELECT', 'Choose the next spell you know.'],
                    ['Space', 'Cast the chosen spell.'],
                    ['H', 'Drink a healing potion.'],
                    ['J', 'Drink a mana potion.'],
                    ['M', 'The automap of this level.'],
                    ['I', 'Inventory: weapon, armour, amulet and spells.'],
                    ['R', "Read again the journal pages you have found on this level."],
                    ['P or START', 'Pause. Press either again to carry on.'],
                    ['N', 'Music on or off.'],
                    ['Esc', 'Quit (restarts the computer).']],
                   [62, W - 2 * M - 62]))
    s.append(Spacer(1, 8))
    s.append(P("Walking puts a drawn weapon away. The sword, the bow, Fireball and Frost can all go "
               "diagonally: hold the stick on a diagonal as you press fire or Space."))
    s.append(PageBreak())

    # ---- the screen
    s += section('The Screen')
    s.append(P("The dungeon fills the top of the screen and scrolls with Kira. The panel along the "
               "bottom shows everything she carries:"))
    s.append(table([['Part', 'Shows'],
                    ['HP bar', 'Health. When it falls below a quarter, Kira\'s heart pounds and the bar '
                               'flashes. It turns green while she is poisoned.'],
                    ['MP bar', 'Mana, spent on spells.'],
                    ['Weapon and spell', 'The armed weapon (sword or bow) and the chosen spell.'],
                    ['Potions', 'Red: healing. Blue: mana. She carries at most five of each.'],
                    ['Keys, arrows, gold', 'Keys open locked doors and gates. Arrows feed the bow '
                                           '(at most 99). Gold (at most 150) buys offerings at shrines - '
                                           'and pays the shrine when she falls.'],
                    ['Message bar', 'News: what she picked up, what she learned, what to try.']],
                   [80, W - 2 * M - 80]))
    s.append(P('Fog of war', h2))
    s.append(P("Kira sees about seven paces by torchlight, and not through walls. Black is unexplored; "
               "dim is remembered; full colour is in sight. Creatures and items show only when she "
               "can see them."))
    s.append(PageBreak())

    # ---- exploring
    s += section('Exploring the Deep')
    s.append(P('Doors, keys and gates', h2))
    s.append(P("Walk into a door to open it. Locked doors and iron gates need a key, found somewhere "
               "on the same level. Some gates are sealed by magic or by mechanisms - braziers to light, "
               "switches in the walls, plates to weigh down."))
    s.append(P('Blocks and plates', h2))
    s.append(P("Walk into a stone block to push it one tile. Push one onto a floor plate to open what "
               "the plate controls, or into still water to make a path. If a block jams in a corner, "
               "leave the room and come back: an unsolved block returns to where it started."))
    s.append(P('Hidden passages', h2))
    s.append(P("Cracked walls hide passages. A Fireball breaks them open, and the Reveal spell shows "
               "them. Every hidden passage you find counts toward your secrets."))
    s.append(P('Stairs', h2))
    s.append(P("Each level has a stair down. Step onto it to descend. From the second level on, Kira "
               "arrives standing on a stair up: step off it, then back on, to climb to the level "
               "above. Every level stays as you left it - doors opened, items taken, foes beaten."))
    s.append(P('The automap', h2))
    s.append(P("Press M for a map of everything Kira has seen on this level. The message bar shows the "
               "level's name and how many of its journal pages you have found."))
    s.append(P('Journal pages', h2))
    s.append(P("Sixteen pages lie hidden across the first eight levels, two on each. Walk onto one to "
               "read it; press R to read the level's pages again later. Each counts as a secret."))
    s += shot('journal', "A journal page: words scratched in stone by the crypt's keepers.")
    s.append(PageBreak())

    # ---- combat
    s += section('Combat')
    s.append(P('Sword and bow', h2))
    s.append(P("The sword thrusts in the direction Kira faces. The bow (OPTION to arm it) fires arrows "
               "in a straight line - useful against what you cannot reach. Arrows do 4 damage; the "
               "sword does 4 at first and more as you find better blades."))
    s.append(P('Reading your foes', h2))
    s.append(P("Creatures warn before they strike: they glow red and make a warning sound, then lunge. "
               "Step back as they glow, then strike as they recover. After a hit Kira blinks and "
               "cannot be hurt again for a moment."))
    s.append(P('Champions', h2))
    s.append(P("Now and then a creature is a <b>champion</b>: it pulses red as it moves, has twice the "
               "health and hits half again as hard. A champion always leaves something behind when it "
               "falls."))
    s.append(P('Drops', h2))
    s.append(P("A slain creature sometimes leaves gold, arrows or a potion. Pick it up quickly: drops "
               "blink and fade after a few seconds, and vanish when Kira leaves the room."))
    s.append(P('Poison', h2))
    s.append(P("Crawlers and some other creatures poison. While poisoned, the health bar turns green "
               "and Kira loses health slowly. A healing potion, the Heal spell or a fresh shrine cures it."))
    s.append(P('Ambushes', h2))
    s.append(P("Some rooms are traps. The first time Kira enters, the way out is barred by sealed "
               "gates. They open only when every creature in the room is dead."))
    s += shot('ambush', 'Ambush! The gates have closed behind her.')
    s.append(P('Rewards are earned', h2))
    s.append(P("Weapons, armour, amulets and Hearts of Stone appear only once a room's first creatures "
               "have all been defeated - in a boss's lair, the boss too."))
    s.append(P('Great foes', h2))
    s.append(P("Five levels end in a lair: the Spore Queen, the Iron Guardian, the Flame Serpent, the "
               "Knight Captain and, at the bottom of everything, the Shadow Sorcerer. Each fights in "
               "its own way; watch, learn the pattern, then strike."))
    s += shot('queen', 'The Spore Queen, rooted in her lair.')
    s.append(PageBreak())

    # ---- spells
    s += section('Spells')
    s.append(P("Kira begins knowing Fireball. Each other spell is learned from a spellbook hidden on "
               "the levels. Choose a spell with SELECT and cast it with Space."))
    s.append(table([['Spell', 'Mana', 'Effect'],
                    ['Fireball', '5', 'A bolt of fire (8 damage). Breaks cracked walls and lights braziers.'],
                    ['Heal', '6', 'Restores 25 health and cures poison.'],
                    ['Frost', '5', 'Freezes a creature solid for a few seconds. Freezes still water to '
                                  'walk on and cools lava.'],
                    ['Shield', '6', 'Halves the damage Kira takes for a few seconds, turns arrows aside '
                                   'and protects from scalding steam.'],
                    ['Lightning', '8', 'Strikes every creature in sight. Good against iron.'],
                    ['Reveal', '4', 'Shows the map around Kira and uncovers hidden passages and false walls.']],
                   [58, 32, W - 2 * M - 90]))
    s.append(Spacer(1, 8))
    s.append(P("If you lack the mana, the message bar says so. Mana potions restore 15 mana."))
    s.append(PageBreak())

    # ---- items
    s += section('Items and Equipment')
    s.append(P("Walk over an item to pick it up. Kira always keeps the best weapon and armour she has "
               "found; a lesser one is left behind. Press I to see what she carries."))
    s.append(table([['Item', 'Use'],
                    ['Healing potion', '+30 health (press H). Carry up to five.'],
                    ['Mana potion', '+15 mana (press J). Carry up to five.'],
                    ['Gold', '+10 gold, up to 150. Spent at offering shrines and when Kira falls.'],
                    ['Arrows', '+5 arrows, up to 99.'],
                    ['Key', 'Opens one locked door or gate on its level.'],
                    ['Spellbook', 'Teaches a new spell.'],
                    ['Heart of Stone', 'Raises maximum health by 25. Only two exist.'],
                    ['Journal page', 'A page from the past. Counts as a secret.']],
                   [80, W - 2 * M - 80]))
    s.append(P('Weapons', h2))
    s.append(table([['Sword', 'Damage'],
                    ['Iron Sword (starting)', '4'], ['Steel Sword', '6'], ['Silver Sword', '8'],
                    ['Runic Sword', '10']], [W - 2 * M - 60, 60]))
    s.append(P('Armour', h2))
    s.append(table([['Armour', 'Damage taken'],
                    ['Leather (starting)', 'full'], ['Reinforced Armour', '3 less'],
                    ['Scale Mail', '4 less'], ['Enchanted Chainmail', '6 less']],
                   [W - 2 * M - 80, 80]))
    s.append(P('Amulets', h2))
    s.append(P("Two amulets raise Kira's maximum mana: the small amulet to 30, the large one to 45."))
    s.append(PageBreak())

    # ---- shrines
    s += section('Shrines and Offerings')
    s.append(P('Cyan shrines', h2))
    s.append(P("A cyan crystal marks a shrine. Touching it makes it Kira's <b>checkpoint</b> - where "
               "she returns if she falls. The first touch of each shrine also restores her health and "
               "mana and cures poison; after that it only sets the checkpoint. Each shrine heals once, "
               "so choose your moment."))
    s.append(P('Offering shrines', h2))
    s.append(P("The first shrine on every level has a gold crystal. Besides being a shrine, it accepts "
               "offerings of gold:"))
    s.append(table([['Offering', 'Gold'], ['Healing potion', '30'], ['Mana potion', '30'],
                    ['10 arrows', '15']], [W - 2 * M - 60, 60]))
    s.append(Spacer(1, 4))
    s.append(P("The offering screen opens with <i>Leave</i> chosen, so a stray press of fire in battle "
               "costs nothing."))
    s += shot('offer', 'The offering shrine of the Forgotten Crypt.')
    s.append(P('The price of falling', h2))
    s.append(P("When Kira's health runs out, the shrine brings her back at her checkpoint - for a "
               "price. It takes a quarter of her gold, and never less than 10. If she falls with fewer "
               "than 10 gold there is nothing to offer, and <b>the quest is over</b>. Keep 10 gold in "
               "reserve."))
    s.append(PageBreak())

    # ---- levels
    s += section('The Nine Levels')
    lv = [('1. The Forgotten Crypt', "Tombs, ossuaries and the first secrets. Learn to fight skeletons, "
           "push blocks and light braziers."),
          ('2. The Fungal Caverns', "Glowing mushrooms, poison crawlers and spore beasts. The Spore Queen "
           "waits in her lair."),
          ('3. The Sunken Ruins', "Halls lost to the sea. Rushing channels, still pools that Frost can "
           "freeze, and lurkers beneath the water."),
          ('4. The Abandoned Mines', "Rails, carts, vents of scalding steam and iron that walks. The Iron "
           "Guardian rules the Forge."),
          ('5. The Crystal Grotto', "Singing crystals and the light they bend. Wisps drift between them."),
          ('6. The Burning Depths', "Rivers of lava, rising tides of fire and the Flame Serpent in its "
           "caldera. Molten floor burns terribly - never linger."),
          ("7. The Sorcerer's Labyrinth", "Corridors that change, teleport pads, walls that are only "
           "pictures of walls."),
          ('8. The Obsidian Fortress', "Arrow slits, spiked floors, knights who block and counter, and "
           "the Knight Captain."),
          ('9. The Obsidian Throne', "A short climb to the throne of the Shadow Sorcerer, guarded by "
           "coloured wards.")]
    s.append(table([['Level', 'What awaits'] ] + [[a, b] for a, b in lv], [100, W - 2 * M - 100]))
    s.append(PageBreak())

    # ---- bestiary
    s += section('Bestiary')
    beasts = [('Skeleton Warrior', 'Everywhere', 'Chases when it sees you, glows red, then lunges.'),
              ('Rat', 'Everywhere', 'Small and quick, and rarely alone.'),
              ('Skeleton Archer', 'Everywhere', 'Keeps its distance and shoots. Close in fast.'),
              ('Poison Crawler', 'Caverns and below', 'Scuttles across the floor; its bite poisons.'),
              ('Spore Beast', 'Caverns', 'A lumbering fungus creature.'),
              ('Guardian', 'Ruins', 'Stone sentinel of the drowned halls.'),
              ('Lurker', 'Ruins', 'Waits beneath the water and strikes from it.'),
              ('Cave Bat', 'Mines', 'Erratic and hard to pin down.'),
              ('Iron Golem', 'Mines', 'Slow and heavy; takes a great deal of punishment.'),
              ('Wisp', 'Grotto', 'A drifting light that will not hold still.'),
              ('Crystal Guardian', 'Grotto', 'Living crystal, guarding the grotto\'s treasures.'),
              ('Imp', 'Depths', 'A fiery little horror, quick to harass.'),
              ('Lava Beast', 'Depths', 'Born of the molten rivers.'),
              ('Mage', 'Labyrinth, Fortress', 'Casts from afar.'),
              ('Spirit', 'Labyrinth', 'Restless and hard to see coming.'),
              ('Knight', 'Fortress, Throne', 'Raises his shield to block, then counters. Strike when '
                                             'his guard is down.')]
    s.append(table([['Creature', 'Found', 'Notes']] + [list(b) for b in beasts],
                   [86, 70, W - 2 * M - 156]))
    s.append(Spacer(1, 6))
    s.append(P("Slain creatures return after a while once Kira is out of sight - but a room's reward, "
               "once won, stays won."))
    s.append(PageBreak())

    # ---- hints
    s += section('Hints from Those Who Came Before')
    hints = ["Keep 10 gold in reserve. Always.",
             "Touch every shrine you pass, even when you are healthy: it moves your checkpoint.",
             "Save a shrine's healing for after a hard fight. It only heals once.",
             "When a creature glows red, step back. Then strike.",
             "Arrows reach what the sword cannot - across water and out of reach.",
             "Frost is more than a weapon: it freezes still water and cools lava.",
             "Steam scalds and arrow slits sting - a Shield turns both aside.",
             "Iron shrugs off steel. Lightning does not.",
             "In the Labyrinth, touch before you trust: some walls are only pictures of walls. Reveal shows them.",
             "Wards of colour break only to the matching spell: red to fire, blue to frost, gold to lightning.",
             "The Sorcerer rises again when his body falls. Strike his shadow too.",
             "Your heart pounding means less than a quarter of your health remains. Drink.",
             "Read the journal pages. The dead knew things."]
    for h in hints:
        s.append(P('&bull;&nbsp;&nbsp;' + h, ParagraphStyle('h', parent=body, leftIndent=10,
                                                             firstLineIndent=-8, alignment=0)))
    s.append(PageBreak())

    # ---- credits
    s += section('Credits')
    s.append(Spacer(1, 10))
    for a, b in (('A game designed by', 'Atari8guy'), ('Code by', 'Opus 5.5')):
        s.append(P(a, ParagraphStyle('c1', parent=body, alignment=TA_CENTER, fontName='Times-Italic')))
        s.append(P(b, ParagraphStyle('c2', parent=body, alignment=TA_CENTER, fontName='Head',
                                     fontSize=14, leading=18, textColor=RED)))
        s.append(Spacer(1, 10))
    s.append(Spacer(1, 10))
    s.append(P("When Kira's journey is done, the final page shows the time she took, the gold she "
               "carried, the secrets she found (of 21) and the times she fell. Try for fewer falls, "
               "more secrets - and Hard.", ParagraphStyle('c3', parent=body, alignment=TA_CENTER)))
    s.append(Spacer(1, 30))
    s.append(P("Thank you for playing!", ParagraphStyle('c4', parent=body, alignment=TA_CENTER,
                                                        fontName='Head', fontSize=12, textColor=GOLD)))
    s.append(NextPageTemplate('back'))
    s.append(PageBreak())
    s.append(Spacer(1, 1))
    return s


PAGES = {}


class Doc(BaseDocTemplate):
    def afterFlowable(self, f):
        if isinstance(f, Paragraph) and f.style.name == 'h1':
            PAGES[f.getPlainText()] = self.page - 1


def main():
    for _ in range(2):                  # (twice: the contents learn the page numbers)
        doc = Doc(OUT, pagesize=(W, H), leftMargin=M, rightMargin=M, topMargin=0.7 * inch,
                  bottomMargin=0.65 * inch, title="Shadows of the Deep - Player's Manual",
                  author='Atari8guy')
        fr = Frame(M, 0.65 * inch, W - 2 * M, H - 1.35 * inch, id='f', leftPadding=0, rightPadding=0)
        full = Frame(0, 0, W, H, id='full')
        doc.addPageTemplates([PageTemplate('cover', [full], onPage=cover),
                              PageTemplate('page', [fr], onPage=page),
                              PageTemplate('back', [full], onPage=back)])
        doc.build(content())
    print(OUT)


if __name__ == '__main__':
    main()
