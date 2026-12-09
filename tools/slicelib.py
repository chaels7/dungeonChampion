"""img/ 시트 PNG를 프레임으로 자르는 공용 함수. 배경은 마젠타(#F800F8)."""
import numpy as np
from PIL import Image
from scipy import ndimage as ndi


def _long_runs(cond, n):
    out = np.zeros_like(cond)
    for axis in (0, 1):
        c = cond if axis == 1 else cond.T
        o = np.zeros_like(c)
        for y in range(c.shape[0]):
            row = c[y]
            if row.sum() < n:
                continue
            lab, k = ndi.label(row)
            sizes = ndi.sum(row, lab, range(1, k + 1))
            for i, s in enumerate(sizes):
                if s >= n:
                    o[y][lab == i + 1] = True
        out |= o if axis == 1 else o.T
    return ndi.binary_dilation(out, iterations=2)


def load_keyed(path, long_run=200):
    """(rgb, alpha, lines, panel). alpha=배경이 아닌 곳, lines=긴 흰/검은 선, panel=어두운 자주 패널."""
    rgb = np.array(Image.open(path).convert("RGB"))
    r, g, b = [rgb[..., i].astype(np.int32) for i in range(3)]
    d = np.sqrt(((255 - r) ** 2 + g ** 2 + (255 - b) ** 2).astype(np.float32))
    bg = d < 100
    near = ndi.binary_dilation(bg, iterations=2)
    fringe = near & (r > 170) & (b > 150) & (g < 150) & (np.abs(r - b) < 70) & (g < 0.6 * np.minimum(r, b))
    bg = bg | fringe
    lines = np.zeros_like(bg)
    long_run = max(long_run, int(0.38 * min(bg.shape)))
    for cond in ((r > 235) & (g > 235) & (b > 235), (r < 12) & (g < 12) & (b < 12)):
        lines |= _long_runs(cond, long_run)
    panel = (g <= 34) & (r >= 36) & (r <= 175) & (b >= 36) & (b <= 175) & (np.abs(r - b) <= 20)
    return rgb, ~bg, lines, panel


def denoise(mask, min_area):
    if not min_area:
        return mask
    lab, k = ndi.label(mask, structure=np.ones((3, 3)))
    if not k:
        return mask
    sizes = ndi.sum(mask, lab, range(1, k + 1))
    keep = np.zeros(k + 1, bool)
    keep[1:] = sizes >= min_area
    # 얇고 긴 선(셀 구분선 잔재) 제거
    for i, sl in enumerate(ndi.find_objects(lab)):
        h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
        if min(h, w) <= 5 and max(h, w) >= 25 and sizes[i] <= 5.2 * max(h, w):
            keep[i + 1] = False
    return keep[lab]


def bands(mask, axis, gap, min_len=1):
    """mask를 axis 방향으로 투영해 gap 초과로 비어 있는 곳에서 나눈다."""
    prof = mask.any(axis=axis)
    idx = np.flatnonzero(prof)
    if len(idx) == 0:
        return []
    out = []
    s = p = int(idx[0])
    for i in idx[1:]:
        i = int(i)
        if i - p > gap:
            out.append((s, p + 1))
            s = i
        p = i
    out.append((s, p + 1))
    return [(a, b) for a, b in out if b - a >= min_len]


def split_n(mask, axis, n, min_len=3, hi=120):
    """정확히 n개 구간이 되는 가장 큰 gap을 찾는다. 실패하면 None."""
    best = None
    for g in range(hi, 0, -1):
        b = bands(mask, axis, g, min_len)
        if len(b) == n:
            return b
        if len(b) > n and best is None:
            best = b
    # n개보다 많이 나뉘는 경우 가장 가까운 이웃끼리 합친다
    if best is not None and len(best) > n:
        b = list(best)
        while len(b) > n:
            gaps = [b[i + 1][0] - b[i][1] for i in range(len(b) - 1)]
            i = int(np.argmin(gaps))
            b[i:i + 2] = [(b[i][0], b[i + 1][1])]
        return b
    return None
