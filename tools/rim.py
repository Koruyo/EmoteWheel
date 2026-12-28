"""Rasterize the wheel's move zones and four-way handles in disk coordinates."""
import math
import struct
from pathlib import Path

size = 512
outer = 220
for inner, folder in [(200, Path('Media')), (178, Path('Media/Onyxia'))]:
    pixels = bytearray(struct.pack('<BBB9xHHBB', 0, 0, 2, size, size, 32, 40))
    for j in range(size):
        for i in range(size):
            x, y = sorted(abs((v + .5) * 2 * outer / size - outer) for v in (i, j))
            r = math.hypot(x, y)
            edge = min(outer - r, r - inner)
            a = 0
            c = 255
            if edge > 0:
                a = min(1, edge * 1.6) * (.28 + .66 * math.exp(-((edge - 1.6) / 1.15)**2)
                                         + .2 * math.exp(-edge / 4))
                # Reflect one arrowhead into four directions, with a dark keyline.
                u, v = sorted((x, abs(y - (outer + inner) / 2)))
                dist = min(max(u - 1.15, v - 5), max(4 - v, u + v - 8.6))
                if dist < 1.45:
                    c = round(255 * max(.04, min(1, .6 - dist)))
                    a = max(a, min(1, 1.45 - dist))
            pixels.extend((c, c, c, round(255 * min(1, a))))
    (folder / 'MoveRim.tga').write_bytes(pixels)
