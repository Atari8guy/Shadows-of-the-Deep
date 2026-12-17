from PIL import Image
from palette import PAL
import combat_art, hero_art
items = combat_art.sprites()
S=5
W=len(items)*22*S
img=Image.new('RGB',(12*22*S, 3*30*S),(60,60,70))
for i,(n,gr) in enumerate(items):
    cx=(i%12)*22; cy=(i//12)*30
    for y,row in enumerate(gr):
        for x,c in enumerate(row):
            if c:
                for yy in range(S):
                    for xx in range(S): img.putpixel(((cx+1+x)*S+xx,(cy+1+y)*S+yy),PAL[c])
img.save('../build/combat_preview.png')
