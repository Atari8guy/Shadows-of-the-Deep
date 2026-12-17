from PIL import Image
from palette import PAL
import m5_art, combat_art
items = m5_art.sprites() + [s for s in combat_art.sprites() if s[0] in ('skel0','skel4','bones')]
S=5; cols=10
rows=(len(items)+cols-1)//cols
img=Image.new('RGB',(cols*20*S, rows*28*S),(60,60,70))
for i,(n,gr) in enumerate(items):
    cx=(i%cols)*20; cy=(i//cols)*28
    for y,row in enumerate(gr):
        for x,c in enumerate(row):
            if c:
                for yy in range(S):
                    for xx in range(S): img.putpixel(((cx+1+x)*S+xx,(cy+1+y)*S+yy),PAL[c])
img.save('../build/m5_preview.png')
print(len(items))
