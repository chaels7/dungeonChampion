#!/usr/bin/env python3
"""python3 tools/preview.py 시트키 [배율] -> /tmp/prev_{키}.png : 그룹별 한 줄, 프레임 사이 구분선"""
import sys, os, json, glob
from PIL import Image, ImageDraw
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
key = sys.argv[1]; z = int(sys.argv[2]) if len(sys.argv) > 2 else 3
d = os.path.join(ROOT, "art", "atlas_src", key)
files = sorted(glob.glob(d + "/*.png"))
groups = {}
for f in files:
    n = os.path.basename(f)[:-4]
    g = n.rsplit("_", 1)[0] if n.rsplit("_", 1)[-1].isdigit() else n
    groups.setdefault(g, []).append(f)
def num(f):
    s = os.path.basename(f)[:-4].rsplit("_", 1)[-1]
    return int(s) if s.isdigit() else 0
rows = []
for g, fs in groups.items():
    fs.sort(key=num)
    ims = [Image.open(f).convert("RGBA") for f in fs]
    h = max(i.height for i in ims); w = sum(i.width + 4 for i in ims)
    rows.append((g, ims, w, h))
W = max(r[2] for r in rows) * z; H = sum(r[3] * z + 8 for r in rows)
out = Image.new("RGB", (W, H), (40, 34, 52)); dr = ImageDraw.Draw(out)
y = 0
for g, ims, w, h in rows:
    x = 0
    for im in ims:
        big = im.resize((im.width * z, im.height * z), Image.NEAREST)
        out.paste(big, (x, y), big)
        dr.rectangle([x, y, x + big.width - 1, y + big.height - 1], outline=(90, 80, 110))
        x += big.width + 4 * z
    y += h * z + 8
out.save(f"/tmp/prev_{key}.png"); print(out.size)
