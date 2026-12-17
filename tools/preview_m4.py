from PIL import Image
from palette import PAL
import m4_art
items = m4_art.sprites() + m4_art.pickups()
S=5
img=Image.new('RGB',(12*26*S, 3*32*S),(60,60,70))
for i,(n,gr) in enumerate(items):
    cx=(i%12)*26; cy=(i//12)*32
    for y,row in enumerate(gr):
        for x,c in enumerate(row):
            if c:
                for yy in range(S):
                    for xx in range(S): img.putpixel(((cx+1+x)*S+xx,(cy+1+y)*S+yy),PAL[c])
img.save('../build/m4_preview.png')
