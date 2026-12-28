"""Rebuild quieter copies after changing the original effects. Requires ffmpeg."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import subprocess

def render(source):
    args = ['ffmpeg', '-v', 'error', '-y', '-i', str(source)]
    for level in range(10, 100, 10):
        target = source.parent / str(level) / source.name
        target.parent.mkdir(exist_ok=True)
        args.extend(['-af', f'volume={level/100}', '-c:a', 'libvorbis', '-q:a', '4', str(target)])
    subprocess.run(args, check=True)

with ThreadPoolExecutor(max_workers=3) as pool:
    list(pool.map(render, Path('Media/Sounds').glob('*.ogg')))
