from PIL import Image
from palette import PAL
import hero_art
fr = hero_art.frames()
S=6
img = Image.new('RGB', (3*(16+4)*S, 4*(24+4)*S), (60,60,70))
for d,row in enumerate(fr):
    for f,g in enumerate(row):
        for y in range(24):
            for x in range(16):
                c=g[y][x]
                if c:
                    for yy in range(S):
                        for xx in range(S):
                            img.putpixel(((f*20+2+x)*S+xx,(d*28+2+y)*S+yy), PAL[c])
img.save('/home/claude/sotd/build/hero_preview.png')
