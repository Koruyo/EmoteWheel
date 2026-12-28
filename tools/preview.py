"""Illustrate the German navigation with the actual textures (Pillow)."""
from PIL import Image,ImageDraw,ImageFont,ImageChops
from math import pi,cos,sin
import re,sys
dragon="--onyxia" in sys.argv
atlas=Image.open('Media/Onyxia/Emotes.tga' if dragon else 'Media/Gold.tga')
page=Image.new('RGBA',(1380,540),'#0a0614' if dragon else '#141210')
d=ImageDraw.Draw(page)
def label(x,y,text,size,color):
    d.text((x,y),text,anchor='mm',font=ImageFont.truetype(('Media/Fonts/Cinzel-Bold.ttf' if y==19 else 'Media/Fonts/AlegreyaSans-Bold.ttf') if dragon else 'DejaVuSans-Bold.ttf',size),fill=color,stroke_width=1,stroke_fill="#100b07")
def art(name,size):
    return Image.open('Media/'+name+('.tga' if name.startswith('Onyxia/') else '.png')).resize((size,size),Image.Resampling.LANCZOS)
def put(img,x,y):
    page.alpha_composite(img,(round(x-img.width/2),round(y-img.height/2)))
def draw(x,title,items,active):
    label(x,19 if dragon else 39,title,19 if dragon else 21,'#f3cf9c' if dragon else '#ffd100')
    put(art('Onyxia/Wheel' if dragon else 'Wheel',460 if dragon else 440),x,298)
    put(art('Onyxia/List' if dragon else 'List',32),x-174,124)
    put(art('Onyxia/Close' if dragon else 'Close',32),x+174,124)
    put(art('Onyxia/Settings' if dragon else 'Settings',30),x-174,472)
    put(art('Onyxia/Resize' if dragon else 'Resize',30),x+174,472)
    if x==230:
        def symbol(token,size,xx,yy):
            icon=int(re.search('token="'+token+'", icon=([0-9]+)',src)[1])
            u,v=(icon%16)*64,(icon//16)*64
            put(atlas.crop((u,v,u+64,v+64)).resize((size,size),Image.Resampling.LANCZOS),xx,yy)
        symbol('AWE',36,x,298)
        for i,token in enumerate('LAUGH WAVE LOVE DANCE SALUTE CRY HUG SMILE'.split()):
            symbol(token,32,x+52*sin(i*pi/4),298-52*cos(i*pi/4))
    else:
        put(art('Onyxia/Hub',109).resize((109,45)) if dragon else art('Icon',41),x,288)
        label(x,318,'Zurück',16 if dragon else 11,'#f3cf9c')
    for i,(icon,name) in enumerate(items):
        a=i*2*pi/len(items)
        bg=art('Sector'+str(len(items)),387 if dragon else 440).rotate(-i*360/len(items),Image.Resampling.BICUBIC)
        tint=(255,189,71,255) if i==active else (117,112,102,255)
        if dragon: tint=(217,33,255,232) if i==active else (150,79,189,135)
        put(ImageChops.multiply(bg,Image.new('RGBA',bg.size,tint)),x,298)
        u,v=(icon%16)*64,(icon//16)*64
        s=53 if i==active else 47
        r=(116 if i==0 else 128) if dragon else 136
        xx,yy=x+r*sin(a),298-r*cos(a)
        put(atlas.crop((u,v,u+64,v+64)).resize((s,s),Image.Resampling.LANCZOS),xx,yy-10)
        label(xx,yy+26,name,15 if dragon else 13,'#ffdea0' if i==active else ('#f4e6d4' if dragon else '#ffd12e'))
src=open('Catalog.lua').read()
groups=[(int(i),t) for i,t in re.findall(r'icon=(\d+), en="[^"]+", de="([^"]+)"',src)]
draw(230,'1   Emotes',[groups[i] for i in [0,5,10,15,21,27,32,37]],1)
draw(690,'2   Spaß',groups[6:10],0)
ids=re.findall(r'token="[A-Z]+", icon=(\d+)',src.split('de="Lachen"')[1])[:8]
draw(1150,'3   Lachen',list(zip(map(int,ids),'Lachen Lächeln Kichern Schmunzeln ROFL Prusten Gackern Feixen'.split())),0)
page.convert('RGB').save('OnyxiaPreview.png' if dragon else 'Preview.png')
