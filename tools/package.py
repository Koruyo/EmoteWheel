from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import re
import xml.etree.ElementTree as ET

# Every catalog entry must have a visible, theme-specific 64 px tile.
icons={int(n) for n in re.findall(r'icon=(\d+)',Path('Catalog.lua').read_text())}
atlases=[]
for name in ('Onyxia/Emotes','Gold','Original/Emotes'):
    data=Path(f'Media/{name}.tga').read_bytes()
    if len(data)!=18+1024*1024*4 or data[:3]!=bytes([0,0,2]) or data[12:18]!=bytes([0,4,0,4,32,40]):
        raise ValueError(f'Unexpected TGA format in {name}')
    atlases.append(data[18:])
for icon in icons:
    start=4*((icon%16)*64+(icon//16)*64*1024)
    tiles={b''.join(a[i:i+256] for i in range(start,start+64*4096,4096)) for a in atlases}
    if len(tiles)!=3 or any(not any(t[3::4]) for t in tiles):
        raise ValueError(f'Missing or shared icon {icon}')
print(f'Validated {len(icons)} icons per theme')

toc=Path('EmoteWheel.toc')
data=toc.read_text()
version=re.search(r'^## Version: (.+)$',data,re.M)[1]
ET.parse('Bindings.xml')
files=[toc,Path('Bindings.xml'),Path('LICENSE')]
files.extend(Path(line) for line in data.splitlines() if line.endswith('.lua'))
for extension in ('png','jpg','tga','ttf'):
    files.extend(sorted(Path('Media').rglob('*.'+extension)))
files.extend(sorted(Path('Media/Fonts').glob('*-OFL.txt')))
files.append(Path('Media/Noto-LICENSE.txt'))
files.extend(sorted(Path('Media/Sounds').rglob('*.ogg')))
with ZipFile(f'EmoteWheel-{version}.zip','w',ZIP_DEFLATED) as package:
    for file in files:
        package.write(file,'EmoteWheel/'+str(file))
