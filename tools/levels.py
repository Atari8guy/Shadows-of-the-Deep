"""All levels, in order.  Each module has NAME, ROOMS, START_ROOM, MIN_W, MIN_H and
optionally PALETTE (colour name -> '#rrggbb' overrides for that level)."""
import rooms as crypt
import rooms_caverns as caverns
import rooms_ruins as ruins
import rooms_mines as mines
import rooms_grotto as grotto
import rooms_depths as depths
import rooms_laby as laby
import rooms_fortress as fortress
import rooms_throne as throne

crypt.NAME = 'The Forgotten Crypt'
LEVELS = [crypt, caverns, ruins, mines, grotto, depths, laby, fortress, throne]
