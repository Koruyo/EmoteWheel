"""Rebuild Catalog.lua and transparent UI textures using Pillow and Noto Color Emoji."""
from pathlib import Path
import re
from PIL import Image, ImageFont, ImageDraw, ImageOps
from math import sin,cos,pi

font=ImageFont.truetype('/usr/share/fonts/noto/NotoColorEmoji.ttf',109)
icons=[]
def icon(glyph):
    if glyph not in icons:
        icons.append(glyph)
    return icons.index(glyph)

rows=['local _, ns = ...','ns.catalog = {']
groups=0
for line in Path('tools/catalog.txt').read_text().splitlines():
    main=line.startswith('#')
    glyph,title,*items=line.removeprefix('# ').split()
    if main and groups:
        rows.append('    }},')
    groups+=1
    en,de=title.split('|')
    rows.append(('    ' if main else '        ')+f'{{id={groups}, icon={icon(glyph)}, en="{en}", de="{de}", children={{')
    if not main:
        assert len(items)<=8
        for item in items:
            token,glyph=re.fullmatch('([A-Z]+)(.+)',item).groups()
            rows.append(f'            {{token="{token}", icon={icon(glyph)}}},')
        rows.append('        }},')
Path('Catalog.lua').write_text('\n'.join(rows+['    }},','}', '']))
print(groups,len(icons))
def emoji(glyph,size):
    im=Image.new('RGBA',(180,180))
    ImageDraw.Draw(im).text((90,90),glyph,font=font,anchor='mm',embedded_color=True)
    assert im.getbbox(),glyph
    return ImageOps.contain(im.crop(im.getbbox()),(size,size),Image.Resampling.LANCZOS)
def center(im,fg,x,y):
    im.alpha_composite(fg,(int(x-fg.width/2),int(y-fg.height/2)))
atlas=Image.new('RGBA',(1024,1024))
assert len(icons)<=256
for i,glyph in enumerate(icons):
    center(atlas,emoji(glyph,58),32+i%16*64,32+i//16*64)
atlas.save('Media/Emotes.png')

def disk(d,r,color):
    d.ellipse((512-r,512-r,512+r,512+r),fill=color)
def ring(im):
    d=ImageDraw.Draw(im)
    for r,c in [(505,'#100d20'),(497,'#88502a'),(492,'#ffe49c'),(487,'#c5813e'),(480,'#392431'),(472,'#e4ac59'),(469,'#111424')]:
        disk(d,r,c)
    return d
logo=Image.new('RGBA',(1024,1024))
d=ring(logo)
for i in range(8):
    d.pieslice((58,58,966,966),i*45-21,i*45+21,fill='#22ccbc' if i==6 else '#206278')
disk(d,385,'#101831')
center(logo,emoji('😆',690),512,512)
logo.resize((256,256),Image.Resampling.LANCZOS).save('Media/Icon.png')
wheel=Image.new('RGBA',(1024,1024))
d=ring(wheel)
for r,c in [(170,'#976331'),(166,'#ffdb85'),(162,'#362634'),(154,'#152c40')]:
    disk(d,r,c)
wheel.resize((512,512),Image.Resampling.LANCZOS).save('Media/Wheel.png')
for n in range(2,9):
    im=Image.new('RGBA',(1024,1024))
    d=ImageDraw.Draw(im)
    def arc(r,gap):
        a=pi/n-gap/r
        return [(512+r*sin(a*i/90),512-r*cos(a*i/90)) for i in range(-90,91)]
    for inner,outer,gap,color in [(178,461,4,'#98e2ef'),(181,458,7,'#528fba'),(207,456,8,'#4585ad'),(448,456,9,'#b3fffd')]:
        d.polygon(arc(inner,gap)+arc(outer,gap)[::-1],fill=color)
    im.resize((512,512),Image.Resampling.LANCZOS).save(f'Media/Sector{n}.png')

# High-contrast speaker badge, separate from the gold favorite star.
speaker=Image.new('RGBA',(256,256))
d=ImageDraw.Draw(speaker)
d.ellipse((2,2,253,253),fill='#0a1930',outline='#66ffde',width=13)
d.polygon([(43,99),(70,99),(120,60),(120,196),(70,157),(43,157)],fill='white')
for r in (64,102):
    d.arc((108-r,128-r,108+r,128+r),-41,41,fill='#66ffde',width=19)
speaker.resize((64,64),Image.Resampling.LANCZOS).save('Media/Speaker.png')

# Wheel controls.
for name in ('List','Radial','Close','Settings','Resize'):
    im=Image.new('RGBA',(256,256))
    d=ImageDraw.Draw(im)
    d.ellipse((4,4,251,251),fill='#0c192c',outline='#edbd70',width=11)
    if name=='Settings':
        for i in range(8):
            a=i*pi/4
            d.line((128,128,128+85*cos(a),128+85*sin(a)),fill='#ffefc6',width=37)
        for r,c in [(66,'#ffefc6'),(37,'#0c192c'),(24,'#5aefda')]:
            d.ellipse((128-r,128-r,128+r,128+r),fill=c)
    elif name=='Resize':
        for offset in (0,48,96):
            d.line((58+offset,190,190,58+offset),fill='#5aefda' if offset==0 else '#ffefc6',width=19)
    elif name=='Close':
        for y in (78,178):
            d.line((78,y,178,256-y),fill='#ffefc6',width=25)
            for x,cy in ((78,y),(178,256-y)):
                d.ellipse((x-12,cy-12,x+12,cy+12),fill='#ffefc6')
    elif name=='List':
        for y in (80,128,176):
            d.ellipse((50,y-11,72,y+11),fill='#5aefda')
            d.rounded_rectangle((90,y-9,202,y+9),radius=8,fill='#ffefc6')
    else:
        for i in range(8):
            d.pieslice((41,41,215,215),i*45-19,i*45+19,fill='#5aefda' if i==6 else '#ffefc6')
        d.ellipse((88,88,168,168),fill='#0c192c')
        d.ellipse((106,106,150,150),fill='#5aefda')
    im.resize((64,64),Image.Resampling.LANCZOS).save('Media/'+name+'.png')
