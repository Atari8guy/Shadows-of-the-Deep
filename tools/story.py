"""Story pages shown between levels (Shadows of the Deep).

PAGES[n] is shown as level n begins (page 0 is the opening, before the crypt).
ENDING is shown when Kira takes the stair up behind the throne, then CREDITS.  Text is word wrapped by
build_assets.py and drawn in the story font (story_font.py): A-Z, a-z, 0-9 and
. , ' : ! - ?   The first letter of each page becomes an illuminated initial.
"""

PAGES = [
    ('The Forgotten Crypt',
     "Beneath the mountains lies a kingdom no one living remembers. Its people "
     "found a power deep in the earth and built temples and forges to master "
     "it. Then the light went out. Now the wells run black and something stirs "
     "below. Kira, in her red armour, lights her torch at the old crypt door "
     "and descends."),
    ('The Fungal Caverns',
     "Below the last tomb the stonework ends and the earth takes over. The air "
     "is warm and thick with rot. Pale things grow in the dark here, and they "
     "grow toward her."),
    ('The Sunken Ruins',
     "The Queen's spores settle like ash. Beneath her lair, carved steps lead "
     "Kira down toward the sound of water: the old city, half drowned when the "
     "kingdom fell."),
    ('The Abandoned Mines',
     "Past the drowned halls lie rails, carts and dropped picks. The miners "
     "left in a hurry, yet something down here still keeps the machines "
     "running."),
    ('The Crystal Grotto',
     "The Iron Guardian falls silent. Behind it the walls begin to glitter: "
     "the crystal veins that drew the miners down, and the source of the "
     "kingdom's power."),
    ('The Burning Depths',
     "The crystals grow hot to the touch. The deeper Kira goes, the redder the "
     "light. Ahead, the rock itself is burning."),
    ("The Sorcerer's Labyrinth",
     "With the Serpent slain, the fires die back to reveal a door no flame "
     "could open. It bears the mark of the Sorcerer who ruled the kingdom's "
     "last days."),
    ('The Obsidian Fortress',
     "The passages twist back on themselves, then open onto walls of black "
     "glass. This was the Sorcerer's stronghold, and his guards never left "
     "their posts."),
    ('The Obsidian Throne',
     "At the fortress's heart a single stair winds down into silence. Kira "
     "grips her sword. The darkness has been waiting for her."),
]

ENDING = [
    ('The Light Returns',
     "The Shadow Sorcerer falls, and his shadow tears loose from him like smoke "
     "in the wind. The Obsidian Throne splits from crown to step. Deep below, the "
     "power the old kingdom dug for sinks back into the stone, quiet at last."),
    ('The Long Climb',
     "Kira climbs. Through the fortress, where the knights stand empty in their "
     "armour. Past the cooling fires, the dimming crystals and the silent "
     "machines. Through the drowned halls, the caverns, and the crypt where it "
     "all began."),
    ('Morning',
     "She steps out of the old crypt door into a grey dawn. Below the mountains "
     "the wells are running clear again. The kingdom no one remembered will be "
     "remembered now, thanks to Kira."),
]

# shown when Kira dies without the 10 gold a shrine asks to bring her back
GAMEOVER = ('The Quest Ends',
            "You don't have enough gold for an offering. Your quest is over.")

# the last page: centred lines; the game fills in the figures (#: h:mm:ss, gold,
# secrets found, times fallen); NN is the number of secrets in the game
CREDITS = ('Shadows of the Deep', [
    "Kira's journey is done.",
    '',
    'Time  #:##:##',
    'Gold  ###',
    'Secrets found  ## of NN',
    'Times fallen  ###',
    '',
    'A game designed by Atari8guy',
    'Code by Opus 5.5',
    'Thank you for playing!',
])

# Milestone 17: journal pages hidden through the levels (two a level, none on the
# Throne).  Walking onto one shows it; each counts as a secret found.
JOURNAL = {
    'The Forgotten Crypt': [
        ("A Gravedigger's Note",
         "Third burial this week, and the priests say nothing. They carry the "
         "coffins down sealed. Last night I heard knocking from inside one. I have "
         "asked for my wages and I leave at first light."),
        ('Scratched in Stone',
         "Keepers of the dead, hold the doors shut. What walks below is not our "
         "dead. It only wears their faces."),
    ],
    'The Fungal Caverns': [
        ("A Herbalist's Journal",
         "The pale caps down here cure fever, but they move when no one is "
         "watching. This morning one had grown over my lamp in the night. I will "
         "gather no more."),
        ('A Torn Page',
         "The Queen grows from everything that dies in this cave. Burn the spores "
         "before they settle. Never sleep near the green glow."),
    ],
    'The Sunken Ruins': [
        ("The Harbour Master's Log",
         "The water rose in a single night. The Sorcerer opened the deep wells to "
         "feed his forges, and the sea came up through them. We moved the archives "
         "to the high halls. They were not high enough."),
        ("A Child's Letter",
         "Dear Papa, the water came into our house again. Mama says the King will "
         "mend the wells. The guards in gold masks won't let anyone near the gate. "
         "Please come home soon."),
    ],
    'The Abandoned Mines': [
        ("The Foreman's Ledger",
         "Shift four did not come up. The machines run on their own now, and iron "
         "men walk the lower tunnels. The Sorcerer's men say keep digging. The "
         "crystal quota is doubled again."),
        ('Scrawled on a Cart',
         "Do not follow the rails down. Whatever waits at the bottom is awake, and "
         "it is made of the same iron as the rails."),
    ],
    'The Crystal Grotto': [
        ("A Scholar's Notes",
         "The crystals sing when struck, and the song carries power. Gathered "
         "through a prism it could light a city, or burn one. I fear he wants the "
         "second."),
        ('An Unsent Letter',
         "My love, they make me cut lenses for the Sorcerer's tower. Each one hums "
         "louder than the last. If I do not come home, know that I broke the final "
         "prism and hid the pieces."),
    ],
    'The Burning Depths': [
        ("The Smith's Last Order",
         "Forge the obsidian blades in the heart-fire, he said, and quench them in "
         "shadow. The men who carry them stop speaking within a week. They no "
         "longer eat or sleep."),
        ('A Burnt Fragment',
         "...the Serpent was a guardian once, set here by the old kings to keep the "
         "fire asleep. He woke it, and bound it to his will. Frost is all it "
         "fears..."),
    ],
    "The Sorcerer's Labyrinth": [
        ("An Apprentice's Diary",
         "The master changes the corridors each night so no one can find his "
         "rooms. I mark the walls with chalk, but the marks move too. Some walls "
         "are only pictures of walls. Touch before you trust them."),
        ("An Apprentice's Diary",
         "He has taken off his shadow like a cloak and set it to guard the throne. "
         "He laughs more now, but he casts no shape on the floor. I am running "
         "tonight."),
    ],
    'The Obsidian Fortress': [
        ("A Knight's Oath, Defaced",
         "We swore to guard the King. Now we guard the one who ended him. My hands "
         "will not let go of the sword. Whoever reads this: do not pity us. Set us "
         "free."),
        ("The Captain's Orders",
         "No one passes to the throne stair. Not the King's daughter, not the "
         "King's ghost. The master rises again when his body falls, so strike his "
         "shadow too."),
    ],
}

# Milestone 18: first-time help pages (shown once a game)
TUTORIAL = [
    ('Offering Shrines',
     "A gold crystal marks an offering shrine, the first shrine on every level. "
     "Bring it gold and it gives healing potions, mana potions or arrows in "
     "return. Like every shrine, it restores you once and becomes the place you "
     "return to if you fall."),
    ('Shrines',
     "A cyan crystal marks a shrine. The first touch restores your health and "
     "mana and cures poison. Every touch makes it the place you return to if you "
     "fall. Each shrine heals only once, so choose your moment."),
    ('The Price of Falling',
     "Kira has fallen, and the shrine has brought her back. Each time it takes "
     "an offering: a quarter of her gold, and never less than 10. If she falls "
     "with fewer than 10 gold there is nothing to offer, and the quest is over. "
     "Keep 10 gold in reserve."),
]
