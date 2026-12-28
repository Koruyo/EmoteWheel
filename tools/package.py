from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import re
import xml.etree.ElementTree as ET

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
