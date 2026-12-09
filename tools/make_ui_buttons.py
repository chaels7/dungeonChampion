#!/usr/bin/env python3
"""던전 풍 버튼 판 그림(9칸 늘이기용)을 픽셀로 그려 godot/assets/ui/btn_<종류>_<상태>.png 로 만든다.

- 종류: normal(청동 테두리 + 어두운 철판), primary(금 테두리 + 진홍 판, 출정 등 중요한 버튼), tab(얇은 판)
- 상태: normal, hover, pressed, disabled
- 그림 한 칸 = 화면 2픽셀(SCALE). 모서리 리벳과 테두리는 늘어나지 않는 여백(MARGIN) 안에 있다.
- 게임은 ui.gd `btn_style(kind, state)`가 읽는다. 파일이 없으면 예전 버튼 그림(ui_btn_0)을 쓴다.
사용: python3 tools/make_ui_buttons.py
"""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "godot", "assets", "ui")
W, H = 32, 18
SCALE = 2
OUTLINE = (20, 16, 28, 255)


def hexc(s, a=255):
    s = s.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)


def lerp(c1, c2, t):
    return tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(4))


PAL = {
    # 테두리(위 밝게, 옆, 아래 어둡게), 판(위, 아래), 리벳(밝음, 그림자), 판 윗줄 빛
    "normal": dict(b_top="#c9a15e", b_mid="#8c6a3a", b_bot="#4f381f", f_top="#3b2c29", f_bot="#211818", r_hi="#f2cf6a", r_lo="#7a5a24", hl="#5a4438"),
    "normal_hover": dict(b_top="#f0cb78", b_mid="#b38a4a", b_bot="#6a4a26", f_top="#4e3a33", f_bot="#2d201d", r_hi="#fff0a0", r_lo="#9a7430", hl="#715548"),
    "normal_pressed": dict(b_top="#8c6a3a", b_mid="#b38a4a", b_bot="#d9b268", f_top="#1a1312", f_bot="#2a1f1c", r_hi="#f2cf6a", r_lo="#7a5a24", hl="#130e0e"),
    "normal_disabled": dict(b_top="#5d5862", b_mid="#47434d", b_bot="#2e2b33", f_top="#26232a", f_bot="#1b191e", r_hi="#77727d", r_lo="#3a3640", hl="#302c34"),
    "primary": dict(b_top="#ffe08a", b_mid="#d4a24a", b_bot="#7a5220", f_top="#8a2416", f_bot="#4a0f0a", r_hi="#fff4b8", r_lo="#9a6a1c", hl="#b8442a"),
    "primary_hover": dict(b_top="#fff0b0", b_mid="#f0c060", b_bot="#9a6a2a", f_top="#a8321e", f_bot="#5e150d", r_hi="#ffffff", r_lo="#b8862a", hl="#d85a36"),
    "primary_pressed": dict(b_top="#9a6a2a", b_mid="#d4a24a", b_bot="#ffe08a", f_top="#3e0c08", f_bot="#6a1a10", r_hi="#fff4b8", r_lo="#9a6a1c", hl="#2a0806"),
    "primary_disabled": dict(b_top="#6a5a50", b_mid="#4e443e", b_bot="#2e2824", f_top="#3a2624", f_bot="#241818", r_hi="#8a7a70", r_lo="#3e3430", hl="#3a2a28"),
}


def plate(p, w=W, h=H, rivets=True):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    bt, bm, bb = hexc(p["b_top"]), hexc(p["b_mid"]), hexc(p["b_bot"])
    ft, fb = hexc(p["f_top"]), hexc(p["f_bot"])
    for y in range(h):
        for x in range(w):
            # 모서리 한 칸은 깎는다
            corner = (x in (0, w - 1)) and (y in (0, h - 1))
            if corner:
                continue
            if x == 0 or y == 0 or x == w - 1 or y == h - 1:
                px[x, y] = OUTLINE
            elif x in (1, 2) or x in (w - 2, w - 3) or y in (1, 2) or y in (h - 2, h - 3):
                # 테두리 2칸: 위는 밝게, 아래는 어둡게, 옆은 중간
                if y in (1, 2) and 2 < x < w - 3:
                    c = bt if y == 1 else lerp(bt, bm, 0.5)
                elif y in (h - 2, h - 3) and 2 < x < w - 3:
                    c = bb if y == h - 2 else lerp(bm, bb, 0.5)
                else:
                    t = (y - 1) / max(1, h - 3)
                    c = lerp(bt, bb, t) if (x in (1, w - 2)) else lerp(lerp(bt, bm, 0.4), bb, t * 0.8)
                px[x, y] = c
            else:
                t = (y - 3) / max(1, h - 7)
                px[x, y] = lerp(ft, fb, max(0.0, min(1.0, t)))
    # 판 윗줄 빛(눌림은 그림자)
    hl = hexc(p["hl"])
    for x in range(3, w - 3):
        px[x, 3] = hl
    # 안쪽 테두리 어두운 선(판과 테두리를 나눈다)
    for x in range(3, w - 3):
        px[x, h - 4] = lerp(fb, OUTLINE, 0.5)
    if rivets:
        rh, rl = hexc(p["r_hi"]), hexc(p["r_lo"])
        for cx, cy in ((4, 5), (w - 6, 5), (4, h - 7), (w - 6, h - 7)):
            px[cx, cy] = rh
            px[cx + 1, cy] = rl
            px[cx, cy + 1] = rl
            px[cx + 1, cy + 1] = lerp(rl, OUTLINE, 0.4)
    return im


def main():
    os.makedirs(OUT, exist_ok=True)
    n = 0
    for kind in ("normal", "primary"):
        for st in ("normal", "hover", "pressed", "disabled"):
            key = kind if st == "normal" else kind + "_" + st
            im = plate(PAL[key])
            im = im.resize((W * SCALE, H * SCALE), Image.NEAREST)
            im.save(os.path.join(OUT, "btn_%s_%s.png" % (kind, st)))
            n += 1
    # 탭: 리벳 없는 얇은 판
    for st in ("normal", "hover", "pressed", "disabled"):
        key = "normal" if st == "normal" else "normal_" + st
        im = plate(PAL[key], W, 14, rivets=False).resize((W * SCALE, 14 * SCALE), Image.NEAREST)
        im.save(os.path.join(OUT, "btn_tab_%s.png" % st))
        n += 1
    print("buttons=%d → %s (테두리 여백 %dpx)" % (n, OUT, 6 * SCALE))


if __name__ == "__main__":
    main()
