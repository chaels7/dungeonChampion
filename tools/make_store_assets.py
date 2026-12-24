#!/usr/bin/env python3
"""구글 플레이 등록에 올릴 그림을 store/google_play/ 에 모은다.

- icon_512.png          앱 아이콘 512x512 (godot/assets/store/icon_1024.png 를 줄임)
- feature_1024x500.png  그래픽 이미지 (godot/assets/store/feature_1024x500.png 복사)
- screenshots/ko/NN_*.png  스크린샷 1920x1080 (16:9). 위쪽 띠에 한 줄 설명을 얹는다.
  휴대전화, 7인치 태블릿, 10인치 태블릿 칸에 같은 파일을 올려도 된다(짧은 변 1080 이상).

원본 스크린샷은 art/store_src/shots/NN_*.png (게임을 1920x1080으로 실행해 --clean --shot 으로 찍은 것).
다시 찍는 명령 예: godot --path godot --resolution 1920x1080 -- --clean --auto --bot --god --hp=100
  --char=elf --stage=13 --stress=1500 --skills --skevo --ult --shot=<경로> --shot-after=85 --quit-after=90
사용: python3 tools/make_store_assets.py
"""
import os
import shutil
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "art/store_src/shots")
OUT = os.path.join(ROOT, "store/google_play")
FONT_B = os.path.join(ROOT, "godot/assets/fonts/Galmuri11-Bold.ttf")
FONT = os.path.join(ROOT, "godot/assets/fonts/Galmuri11.ttf")

W, H = 1920, 1080
BAND = 168           # 위쪽 설명 띠 높이
GOLD = (242, 194, 90)
TEXT = (239, 230, 216)
DIM = (190, 175, 155)

# 파일 이름 앞부분 -> (큰 글, 작은 글)
CAPTIONS = {
    "ko": {
        "01": ("인터넷 없이, 어디서나", "몰려오는 수천 마리 몬스터를 한 번에 쓸어 버려라"),
        "02": ("화면을 뒤덮는 궁극기", "직업마다 다른 필살기와 컷인 연출"),
        "03": ("성격이 확실히 다른 다섯 영웅", "전사 · 마법사 · 엘프 · 성전사 · 네크로맨서"),
        "04": ("쓰러진 적을 해골 군단으로", "기술 60종, 진화와 각성"),
        "05": ("손맛 가득한 타격감", "히트스톱과 진동, 한꺼번에 터지는 쾌감"),
        "06": ("36개 스테이지, 6개의 장", "단계마다 새 패턴을 꺼내는 보스"),
        "07": ("무기·장비 수집과 합성", "대장간에서 전설과 신화 등급까지"),
        "08": ("로그인 없이 바로 시작", "기록은 내 폰에만, 데이터 걱정 없이"),
    },
}


def _bg() -> Image.Image:
    """어두운 세로 그라데이션 배경"""
    bg = Image.new("RGB", (W, H))
    top, bot = (34, 22, 40), (14, 10, 12)
    px = bg.load()
    for y in range(H):
        t = y / (H - 1)
        c = tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(3))
        for x in range(W):
            px[x, y] = c
    return bg


def compose(shot_path: str, big: str, small: str) -> Image.Image:
    img = _bg()
    d = ImageDraw.Draw(img)
    fb = ImageFont.truetype(FONT_B, 66)
    fs = ImageFont.truetype(FONT, 34)
    # 설명 글(가운데)
    for text, font, y, col in ((big, fb, 22, GOLD), (small, fs, 108, TEXT)):
        w = d.textlength(text, font=font)
        x = (W - w) / 2
        d.text((x + 3, y + 4), text, font=font, fill=(0, 0, 0))
        d.text((x, y), text, font=font, fill=col)
    # 게임 화면: 남은 공간에 16:9로, 금색 테두리
    sh = Image.open(shot_path).convert("RGB")
    avail_h = H - BAND - 18
    sw = int(avail_h * 16 / 9)
    sh = sh.resize((sw, avail_h), Image.LANCZOS)
    x0 = (W - sw) // 2
    y0 = BAND
    d.rectangle((x0 - 6, y0 - 6, x0 + sw + 5, y0 + avail_h + 5), fill=(74, 53, 35))
    d.rectangle((x0 - 3, y0 - 3, x0 + sw + 2, y0 + avail_h + 2), fill=GOLD)
    img.paste(sh, (x0, y0))
    return img


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    # 아이콘 512 (플레이 규격: 512x512 PNG, 1MB 이하)
    icon = Image.open(os.path.join(ROOT, "godot/assets/store/icon_1024.png")).convert("RGBA")
    icon.resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, "icon_512.png"), optimize=True)
    shutil.copyfile(os.path.join(ROOT, "godot/assets/store/feature_1024x500.png"), os.path.join(OUT, "feature_1024x500.png"))
    shots = sorted(f for f in os.listdir(SRC) if f.endswith(".png"))
    for lang, caps in CAPTIONS.items():
        od = os.path.join(OUT, "screenshots", lang)
        os.makedirs(od, exist_ok=True)
        for f in shots:
            key = f[:2]
            if key not in caps:
                continue
            big, small = caps[key]
            out = os.path.join(od, f.replace(".png", ".jpg"))
            compose(os.path.join(SRC, f), big, small).save(out, quality=92)
            print(out)


if __name__ == "__main__":
    main()
