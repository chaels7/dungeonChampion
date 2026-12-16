#!/usr/bin/env python3
"""궁극기 컷인(docs/atlas/66 4.2): img/궁극기 컷인 <직업>.png → godot/assets/ui/cutin_<직업>.png

마젠타 배경을 가장자리에서 이어진 곳까지 지우고(막힌 안쪽 마젠타 비슷한 색은 남김), 배경과 섞인 분홍 테두리를 덜어 낸 뒤
그림이 있는 띠만 잘라 세로 CUT_H로 줄인다. 없는 직업은 건너뛴다(게임은 컷인 없이 진행)."""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CLS = {"warrior": "전사", "mage": "마법사", "elf": "엘프", "paladin": "성전사", "necromancer": "네크로맨서"}
CUT_H = 256


def keyed(path):
    a = np.asarray(Image.open(path).convert("RGB")).astype(int)
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    mag = (r > 150) & (b > 150) & (g < 110) & (np.abs(r - b) < 90)
    lab, n = ndi.label(mag)
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(edge))
    # 그림에 막힌 안쪽 마젠타(활 시위 안, 후광 안): 프롬프트가 보라·분홍을 금했으니 진한 마젠타 덩어리(30px 이상)도 배경
    deep = (r > 190) & (b > 190) & (g < 90)
    dl, dn = ndi.label(deep)
    if dn:
        sz = ndi.sum(deep, dl, range(1, dn + 1))
        bg |= np.isin(dl, [i + 1 for i, v in enumerate(sz) if v >= 30])
    bg = ndi.binary_opening(bg, iterations=1) | (bg & ~ndi.binary_erosion(~bg, iterations=1))
    # 배경 옆 한 줄: 분홍이 섞인 테두리는 반투명 + 분홍을 덜어 낸다
    rim = ndi.binary_dilation(bg, iterations=2) & ~bg
    alpha = np.where(bg, 0, 255).astype(np.uint8)
    pink = rim & (r > g + 40) & (b > g + 40)
    alpha[pink] = 140
    out = a.copy()
    out[:, :, 2] = np.where(pink, np.minimum(b, g + 30), b)
    out[:, :, 0] = np.where(pink, np.minimum(r, g + 60), r)
    return np.dstack([out.astype(np.uint8), alpha])


def main():
    only = sys.argv[1:]
    for c, kn in CLS.items():
        if only and c not in only:
            continue
        src = os.path.join(ROOT, "img", f"궁극기 컷인 {kn}.png")
        if not os.path.exists(src):
            print(f"{c}: 그림 없음, 건너뜀")
            continue
        rgba = keyed(src)
        ys, xs = np.where(rgba[:, :, 3] > 0)
        im = Image.fromarray(rgba).crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
        w = round(im.width * CUT_H / im.height)
        im = im.resize((w, CUT_H), Image.BOX)
        dst = os.path.join(ROOT, "godot", "assets", "ui", f"cutin_{c}.png")
        im.save(dst)
        print(f"{c}: {dst} {im.size}")


if __name__ == "__main__":
    main()
