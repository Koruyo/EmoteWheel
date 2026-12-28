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
# Original relief artwork for the radial controls. Keep the 220-unit
# outer radius and 75-unit hub aligned with the hit zones in Wheel.lua.
def metal(d,x,y,r,width,gold=False):
    colors=('#241808','#75451b','#ffd77b','#d39944','#96642b','#593519','#24170c') if gold else (
        '#080707','#3e3832','#d7d1b9','#928f85','#635f59','#373532','#12100e')
    for i,c in enumerate(colors):
        size=r-round(i*width/(len(colors)-1))
        d.ellipse((x-size,y-size,x+size,y+size),fill=c)
    size=r-width//3
    d.arc((x-size,y-size,x+size,y+size),190,285,fill='#fff5cc',width=max(1,width//10))

def ring(im):
    d=ImageDraw.Draw(im)
    metal(d,512,512,507,29)
    metal(d,512,512,478,13,True)
    disk(d,464,'#100d0b')
    for i in range(32):
        angle=i*pi/16
        x,y=round(512+492*sin(angle)),round(512-492*cos(angle))
        d.ellipse((x-8,y-8,x+8,y+8),fill='#30241b')
        d.ellipse((x-5,y-6,x+5,y+4),fill='#c89144')
        d.ellipse((x-4,y-5,x,y-1),fill='#ffe698')
    return d

logo=Image.new('RGBA',(1024,1024))
d=ring(logo)
for i in range(8):
    d.pieslice((58,58,966,966),i*45-21,i*45+21,fill='#ad2411' if i==6 else '#66130e')
disk(d,385,'#21160f')
center(logo,emoji('😆',690),512,512)
logo.resize((256,256),Image.Resampling.LANCZOS).save('Media/Icon.png')
wheel=Image.new('RGBA',(1024,1024))
d=ring(wheel)
metal(d,512,512,172,17,True)
disk(d,155,'#201913')
wheel.resize((512,512),Image.Resampling.LANCZOS).save('Media/Wheel.png')
for n in range(2,9):
    im=Image.new('RGBA',(1024,1024))
    d=ImageDraw.Draw(im)
    def arc(r,gap):
        a=pi/n-gap/r
        return [(512+r*sin(a*i/90),512-r*cos(a*i/90)) for i in range(-90,91)]
    def band(inner,outer,gap,shade):
        d.polygon(arc(inner,gap)+arc(outer,gap)[::-1],fill=(shade,shade,shade))
    # Grayscale relief takes the idle or highlighted tint from the game.
    band(176,462,3,68)
    band(178,460,5,205)
    band(181,457,8,121)
    for r in range(185,454,3):
        value=int(44+61*sin((r-185)/269*pi)**2)
        band(r,r+3,11,value)
    band(445,448,11,168)
    band(190,193,11,142)
    im.resize((512,512),Image.Resampling.LANCZOS).save(f'Media/Sector{n}.png')

# High-contrast speaker badge, separate from the gold favorite star.
speaker=Image.new('RGBA',(256,256))
d=ImageDraw.Draw(speaker)
d.ellipse((2,2,253,253),fill='#2a1a0b',outline='#ffda71',width=13)
d.polygon([(43,99),(70,99),(120,60),(120,196),(70,157),(43,157)],fill='white')
for r in (64,102):
    d.arc((108-r,128-r,108+r,128+r),-41,41,fill='#ffda71',width=19)
speaker.resize((64,64),Image.Resampling.LANCZOS).save('Media/Speaker.png')

# Wheel controls.
for name in ('List','Radial','Close','Settings','Resize'):
    im=Image.new('RGBA',(256,256))
    d=ImageDraw.Draw(im)
    metal(d,128,128,126,22)
    metal(d,128,128,104,10,True)
    for r in range(94,0,-1):
        d.ellipse((128-r,128-r,128+r,128+r),fill=(156-r,21-r//7,12))
    d.arc((39,39,217,217),208,324,fill='#e3522c',width=5)
    if name=='Settings':
        for i in range(8):
            a=i*pi/4
            d.line((128,128,128+85*cos(a),128+85*sin(a)),fill='#ffe391',width=37)
        for r,c in [(66,'#ffe391'),(37,'#451508'),(24,'#ffcf54')]:
            d.ellipse((128-r,128-r,128+r,128+r),fill=c)
    elif name=='Resize':
        for offset in (0,48,96):
            d.line((58+offset,190,190,58+offset),fill='#ffcf54' if offset==0 else '#ffe391',width=19)
    elif name=='Close':
        for y in (78,178):
            d.line((78,y,178,256-y),fill='#ffe391',width=25)
            for x,cy in ((78,y),(178,256-y)):
                d.ellipse((x-12,cy-12,x+12,cy+12),fill='#ffe391')
    elif name=='List':
        for y in (80,128,176):
            d.ellipse((50,y-11,72,y+11),fill='#ffcf54')
            d.rounded_rectangle((90,y-9,202,y+9),radius=8,fill='#ffe391')
    else:
        for i in range(8):
            d.pieslice((41,41,215,215),i*45-19,i*45+19,fill='#ffcf54' if i==6 else '#ffe391')
        d.ellipse((88,88,168,168),fill='#451508')
        d.ellipse((106,106,150,150),fill='#ffcf54')
    im.resize((64,64),Image.Resampling.LANCZOS).save('Media/'+name+'.png')

# Dragonfire wheel controls: dark enamel, molten edge, amber glyph.
for name in ('List','Radial','Close','Settings','Resize'):
    im=Image.new('RGBA',(256,256))
    d=ImageDraw.Draw(im)
    metal(d,128,128,126,27,True)
    for r in range(99,0,-1):
        d.ellipse((128-r,128-r,128+r,128+r),fill=(43+int(50*(r/99)**4),14,9))
    d.arc((33,33,223,223),200,335,fill='#ff7012',width=7)
    d.arc((33,33,223,223),32,144,fill='#dd3c08',width=6)
    if name=='Settings':
        for i in range(8):
            a=i*pi/4
            d.line((128,128,128+77*cos(a),128+77*sin(a)),fill='#ffca76',width=32)
        d.ellipse((68,68,188,188),fill='#ffcf80')
        d.ellipse((90,90,166,166),fill='#38160a')
        d.polygon([(128,98),(150,128),(128,158),(106,128)],fill='#ff8219')
    elif name=='Close':
        for y in (74,182):
            d.line((74,y,182,256-y),fill='#ffce7e',width=27)
    elif name=='Radial':
        for i in range(8):
            d.pieslice((53,53,203,203),i*45-19,i*45+19,fill='#ffc76a')
        d.ellipse((98,98,158,158),fill='#5a1506')
    elif name=='List':
        for y in (84,128,172):
            d.polygon([(68,y-14),(82,y),(68,y+14),(54,y)],fill='#ff9336')
            d.line((98,y,192,y),fill='#ffdb96',width=19)
    else:
        for i in range(3):
            d.line((59+43*i,184,184,59+43*i),fill='#ffca76',width=18)
    im.resize((64,64),Image.Resampling.LANCZOS).save('Media/Dragon/'+name+'.png')
