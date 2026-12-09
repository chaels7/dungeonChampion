#!/usr/bin/env python3
"""art/store_src/ 의 생성 원본을 스토어, 타이틀 규격으로 맞춘다 (docs/atlas/36_store_title.md).
사용: python3 tools/prepare_store.py
원본: icon_1024, icon_fg, icon_bg, splash_bg, title_bg, title_logo, feature (.png)
로고(title_logo)가 없으면 스플래시에 게임 이름을 글꼴로 쓴다.
"""
import os
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "art", "store_src")
STORE = os.path.join(ROOT, "godot", "assets", "store")
ASSETS = os.path.join(ROOT, "godot", "assets")


def load(name):
    p = os.path.join(SRC, name + ".png")
    return Image.open(p) if os.path.exists(p) else None


def cover(im, w, h):
    """비율을 유지해 w×h를 꽉 채우고 가운데를 자른다."""
    s = max(w / im.width, h / im.height)
    im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
    x, y = (im.width - w) // 2, (im.height - h) // 2
    return im.crop((x, y, x + w, y + h))


def fit_alpha(im, box):
    """투명 배경 그림의 실제 내용만 box×box 안에 들어가게 줄인다."""
    im = im.convert("RGBA")
    im = im.crop(im.getchannel("A").point(lambda a: 255 if a > 16 else 0).getbbox())
    s = min(box / im.width, box / im.height)
    return im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)


def save(im, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.save(path)
    print(os.path.relpath(path, ROOT), im.size, im.mode)


GAME_NAME = "던전 챔피언"
FONT = os.path.join(ASSETS, "fonts", "Galmuri11.ttf")


def text_logo(bg):
    """로고 그림(title_logo)이 없을 때 스플래시에 게임 글꼴로 이름을 쓴다 (금색 + 그림자 + 외곽선)."""
    from PIL import ImageDraw, ImageFont
    font = ImageFont.truetype(FONT, 150)
    d = ImageDraw.Draw(bg)
    box = d.textbbox((0, 0), GAME_NAME, font=font, stroke_width=10)
    x = (1920 - (box[2] - box[0])) // 2 - box[0]
    y = (1080 - (box[3] - box[1])) // 2 - box[1]
    d.text((x + 10, y + 12), GAME_NAME, font=font, fill=(128, 24, 24), stroke_width=10, stroke_fill=(20, 16, 28))
    d.text((x, y), GAME_NAME, font=font, fill=(248, 208, 64), stroke_width=10, stroke_fill=(20, 16, 28))


def main():
    if (im := load("icon_1024")):
        save(cover(im.convert("RGB"), 1024, 1024), os.path.join(STORE, "icon_1024.png"))
    if (im := load("icon_bg")):
        save(cover(im.convert("RGB"), 432, 432), os.path.join(STORE, "icon_bg_432.png"))
    if (im := load("icon_fg")):
        fg = fit_alpha(im, 288)
        out = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
        out.alpha_composite(fg, ((432 - fg.width) // 2, (432 - fg.height) // 2))
        save(out, os.path.join(STORE, "icon_fg_432.png"))
    logo = load("title_logo")
    if logo:
        lg = fit_alpha(logo, 10_000)
        s = min(960 / lg.width, 320 / lg.height)
        lg = lg.resize((round(lg.width * s), round(lg.height * s)), Image.LANCZOS)
        out = Image.new("RGBA", (960, 320), (0, 0, 0, 0))
        out.alpha_composite(lg, ((960 - lg.width) // 2, (320 - lg.height) // 2))
        save(out, os.path.join(ASSETS, "title_logo.png"))
    if (im := load("title_bg")):
        save(cover(im.convert("RGB"), 1920, 1080), os.path.join(ASSETS, "title_bg.png"))
    if (im := load("splash_bg")):
        bg = cover(im.convert("RGB"), 1920, 1080).convert("RGBA")
        if logo:
            lg = fit_alpha(logo, 10_000)
            s = min(1000 / lg.width, 560 / lg.height)
            lg = lg.resize((round(lg.width * s), round(lg.height * s)), Image.LANCZOS)
            bg.alpha_composite(lg, ((1920 - lg.width) // 2, (1080 - lg.height) // 2))
        else:
            text_logo(bg)
        save(bg.convert("RGB"), os.path.join(STORE, "splash.png"))
    if (im := load("feature")):
        save(cover(im.convert("RGB"), 1024, 500), os.path.join(STORE, "feature_1024x500.png"))


if __name__ == "__main__":
    main()
