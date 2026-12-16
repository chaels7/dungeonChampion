#!/usr/bin/env python3
"""art/atlas_src/ 의 프레임을 아틀라스로 묶는다. 공용 그림은 atlas.png 한 장, 직업 그림은 직업별 atlas_<직업>.png.

사용: python3 tools/pack_atlas.py
결과: godot/assets/atlas.png, godot/assets/atlas.json, godot/assets/floor.png

- 프레임 사이 여백 2px, 가장자리 번짐(extrude) 1px
- hero_*, mon_*, boss_* 는 흰색 피격판 `{ID}#w` 를 자동으로 만든다
- 이전 아틀라스의 파티클(fx_dot, fx_puff, fx_spark, fx_shadow)은 그대로 옮긴다
- json: {"w","h","frames":{id:[x,y,w,h]}, "ws":{id:world_scale}, "pv":{id:[px,py]}, "anims":{prefix:count}}
"""
import glob
import json
import os
import sys

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "art", "atlas_src")
OUT = os.path.join(ROOT, "godot", "assets")
PAD = 2
EXT = 1
MAX = 4096
WHITE_PREFIX = ("hero_", "mon_", "boss_", "mid_")
LEGACY = ("fx_dot", "fx_puff", "fx_spark", "fx_shadow")

# 시트별 월드 배율: (기준 그룹, 기준 그룹이 화면에서 차지할 높이 px). 없으면 FX_WS.
TARGET = {
    "hero": ("hero_idle", 50),
    "mon_basic": ("mon_goblin_move", 40),
    "mon_extra": ("mon_ghoul_move", 42),
    "mon_elite": ("mon_goblin_elite_move", 62),
    "boss_skeleton_king": ("boss_skeleton_king_idle", 150),
    "boss_butcher": ("boss_butcher_idle", 150),
    "boss_demon_lord": ("boss_demon_lord_idle", 165),
    "boss_spider_queen": ("boss_spider_queen_idle", 150),
    "boss_frost_lich": ("boss_frost_lich_idle", 150),
    "boss_flame_golem": ("boss_flame_golem_idle", 158),
    # docs/atlas/53~54: 새 몬스터(기존 mon_extra와 같은 높이), 중간 보스(정예 62 < 100 < 보스 150)
    "mon_v3a": ("mon_wraith_move", 42),
    "mon_v3b": ("mon_ice_wisp_move", 42),
    "mid_1": ("mid_gravekeeper_move", 100),
    "mid_2": ("mid_bog_witch_move", 100),
    "mid_3": ("mid_lava_drake_move", 100),
    # docs/atlas/58: 기술 자세는 주인공과 같은 높이(방어 자세 기준)
    "pose_warrior": ("hero_guard", 48), "pose_mage": ("hero_mage_guard", 48), "pose_elf": ("hero_elf_guard", 48),
    "pose_paladin": ("hero_paladin_guard", 48), "pose_necromancer": ("hero_necromancer_guard", 48),
    # docs/atlas/65: 기술 고유 동작도 주인공과 같은 높이(받침이 되는 기본 자세 크기에 맞춘다)
    # 기준은 줄 첫 칸의 서 있는 자세 한 장(무릎 꿇은 자세가 기준이면 몸이 커진다), 주인공 대기 자세와 같은 50
    "move_warrior": ("hero_combo_0", 50), "move_mage": ("hero_mage_point_0", 50), "move_elf": ("hero_elf_wind_0", 50),
    "move_paladin": ("hero_paladin_throw_0", 50), "move_necromancer": ("hero_necromancer_drain_0", 50),
    # 직업 주인공은 전사(hero)와 같은 화면 높이
    "hero_mage": ("hero_mage_idle", 50),
    "hero_elf": ("hero_elf_idle", 50),
    "hero_paladin": ("hero_paladin_idle", 50),
    "hero_necromancer": ("hero_necromancer_idle", 50),
}
# 직업 전용 시트 -> 직업. 한 판에는 직업 하나만 나오므로 선택한 직업 것만 불러온다(메모리 절약, docs/atlas/00_INDEX.md).
# 전사 주인공(hero)은 메뉴와 임시 그림의 기본값이라 공용 아틀라스에 남긴다.
CLASS_OF_SHEET = {
    "cls_warrior_axe": "warrior", "cls_warrior_fx": "warrior",
    "hero_mage": "mage", "cls_mage_proj": "mage", "cls_mage_fx": "mage", "cls_mage_meteor": "mage",
    "hero_elf": "elf", "cls_elf": "elf", "cls_elf_focus": "elf",
    "hero_paladin": "paladin", "cls_paladin_hammer": "paladin", "cls_paladin_fx": "paladin",
    "hero_necromancer": "necromancer", "cls_necro": "necromancer", "cls_necro_fx": "necromancer",
    "ally_wolf_motion": "elf", "ally_skel_motion": "necromancer", "ally_skel_tiers": "necromancer",
    # docs/atlas/57~58: 직업 새 기술 효과, 기술 자세
    **{f"sx_{c}": c for c in ("warrior", "mage", "elf", "paladin", "necromancer")},
    # 전사 주인공은 공용 아틀라스에 있으므로 전사 자세·동작도 공용에 둔다(한 MultiMesh는 한 아틀라스만 쓴다.
    # 예전엔 전사 자세가 전사 아틀라스에 들어가 게임이 찾지 못했다)
    **{f"pose_{c}": c for c in ("mage", "elf", "paladin", "necromancer")},
    **{f"move_{c}": c for c in ("mage", "elf", "paladin", "necromancer")},
    # docs/atlas/66: 궁극기 5단계, 기술 공용 층, 해골 기술, 마법사 회오리 (수호 칼날 guard_ui는 전사·마법사가 같이 써서 공용)
    "ufx_quake": "warrior", "ufx_meteor": "mage", "ufx_storm": "elf", "ufx_divine": "paladin", "ufx_legion": "necromancer",
    **{f"skl_{c}": c for c in ("warrior", "mage", "elf", "paladin", "necromancer")},
    "skel_skill_fx": "necromancer", "move_mage_sky": "mage",
}
CLASSES = ("warrior", "mage", "elf", "paladin", "necromancer")
FX_WS = 2.0
UI_SHEETS = ("icons", "equip", "ui", "font")


def load_frames():
    meta = json.load(open(os.path.join(SRC, "meta.json")))
    frames = {}
    for nm, m in meta.items():
        p = os.path.join(SRC, m["sheet"], nm + ".png")
        if not os.path.exists(p):
            continue
        frames[nm] = dict(img=np.array(Image.open(p).convert("RGBA")), sheet=m["sheet"], pv=m["pv"])
    return frames


def world_scales(frames):
    ws = {}
    by_sheet = {}
    for nm, f in frames.items():
        by_sheet.setdefault(f["sheet"], []).append(nm)
    for sheet, names in by_sheet.items():
        if sheet in TARGET:
            ref, h = TARGET[sheet]
            hs = [frames[n]["img"].shape[0] for n in names if n == ref or n.startswith(ref + "_")]
            s = h / float(np.median(hs)) if hs else FX_WS
        elif sheet in UI_SHEETS:
            s = 1.0
        else:
            s = FX_WS
        for n in names:
            ws[n] = round(s, 4)
    return ws


def pivot(img, pv):
    h, w = img.shape[:2]
    if pv == "b":
        return [round(w / 2.0, 1), float(h)]
    return [round(w / 2.0, 1), round(h / 2.0, 1)]


def legacy_frames():
    """이전 아틀라스에서 파티클 프레임을 잘라 온다(코드가 색을 입히는 흰색 그림)."""
    path = os.path.join(OUT, "atlas.png")
    jpath = os.path.join(OUT, "atlas.json")
    keep = os.path.join(SRC, "_legacy")
    os.makedirs(keep, exist_ok=True)
    out = {}
    if os.path.exists(path) and os.path.exists(jpath):
        j = json.load(open(jpath))
        im = np.array(Image.open(path).convert("RGBA"))
        for nm in LEGACY:
            if nm in j["frames"]:
                x, y, w, h = j["frames"][nm]
                cut = im[y:y + h, x:x + w]
                if cut[..., 3].any():
                    Image.fromarray(cut).save(os.path.join(keep, nm + ".png"))
    for nm in LEGACY:
        p = os.path.join(keep, nm + ".png")
        if os.path.exists(p):
            out[nm] = np.array(Image.open(p).convert("RGBA"))
    return out


def shelf_pack(items, width):
    """items: [(name, w, h)] 높이 내림차순. 위치 dict와 전체 높이를 돌려준다."""
    pos = {}
    x = y = 0
    shelf_h = 0
    for nm, w, h in items:
        cw, ch = w + 2 * EXT + PAD, h + 2 * EXT + PAD
        if x + cw > width:
            x = 0
            y += shelf_h
            shelf_h = 0
        pos[nm] = (x + EXT, y + EXT)
        x += cw
        shelf_h = max(shelf_h, ch)
    return pos, y + shelf_h


def extrude_paste(canvas, img, x, y):
    h, w = img.shape[:2]
    canvas[y:y + h, x:x + w] = img
    canvas[y - 1, x:x + w] = img[0]
    canvas[y + h, x:x + w] = img[-1]
    canvas[y - 1:y + h + 1, x - 1] = canvas[y - 1:y + h + 1, x]
    canvas[y - 1:y + h + 1, x + w] = canvas[y - 1:y + h + 1, x + w - 1]


def build_floor(frames):
    """tile_floor_a/b/c (32x32 근처)를 4x4로 섞어 128x128 반복 타일을 만든다."""
    tiles = []
    for k in "abc":
        f = frames.get("tile_floor_" + k)
        if f is None:
            return None
        src = f["img"]
        # AI 타일 그림의 바깥 테두리(어두운 외곽선)를 잘라 낸다
        b = max(2, src.shape[0] // 14)
        src = src[b:-b, b:-b]
        im = Image.fromarray(src).convert("RGBA").resize((32, 32), Image.NEAREST)
        arr = np.array(im)
        arr[..., 3] = 255
        tiles.append(arr)
    layout = ["aaba", "acaa", "abaa", "aaca"]
    out = np.zeros((128, 128, 4), np.uint8)
    for r, row in enumerate(layout):
        for c, ch in enumerate(row):
            t = tiles["abc".index(ch)]
            # 같은 타일 반복이 눈에 띄지 않게 90도 단위로 돌린다
            t = np.rot90(t, (r * 3 + c) % 4) if ch == "a" else t
            out[r * 32:(r + 1) * 32, c * 32:(c + 1) * 32] = t
    # 어둡게 눌러 스프라이트 가독성 확보
    rgb = out[..., :3].astype(np.float32) * 0.5
    out[..., :3] = np.clip(rgb, 0, 255).astype(np.uint8)
    return out


def pack_one(imgs, ws, pv, name, alias=None, min_width=1024):
    """imgs(ID->RGBA 배열)를 한 장으로 묶어 OUT/name.png, name.json 으로 쓴다."""
    items = sorted(((nm, im.shape[1], im.shape[0]) for nm, im in imgs.items()), key=lambda t: (-t[2], -t[1], t[0]))
    area = sum((w + 2 * EXT + PAD) * (h + 2 * EXT + PAD) for _, w, h in items)
    width = min_width
    while width * width < area * 1.25:
        width *= 2
    pos, height = shelf_pack(items, width)
    if height > width:
        width *= 2
        pos, height = shelf_pack(items, width)
    H = 1
    while H < height:
        H *= 2
    if width > MAX or H > MAX:
        sys.exit(f"{name}: 아틀라스가 너무 큼: {width}x{H}")
    canvas = np.zeros((H, width, 4), np.uint8)
    rects = {}
    for nm, w, h in items:
        x, y = pos[nm]
        extrude_paste(canvas, imgs[nm], x, y)
        rects[nm] = [int(x), int(y), int(w), int(h)]
    for a, b in (alias or {}).items():
        if b in rects and a not in rects:
            rects[a] = rects[b]
            ws[a] = ws.get(b, 1.0)
            pv[a] = pv.get(b)
    # 애니메이션 프레임 수: 접두어 -> 개수
    anims = {}
    for nm in rects:
        if "#" in nm:
            continue
        head, _, tail = nm.rpartition("_")
        if tail.isdigit() and head:
            anims[head] = max(anims.get(head, 0), int(tail) + 1)
    Image.fromarray(canvas).save(os.path.join(OUT, name + ".png"), optimize=True)
    data = {"w": width, "h": H, "frames": rects, "ws": {k: ws[k] for k in rects if k in ws},
            "pv": {k: pv[k] for k in rects if pv.get(k)}, "anims": anims}
    json.dump(data, open(os.path.join(OUT, name + ".json"), "w"), separators=(",", ":"))
    used = area / float(width * H)
    print(f"{name} {width}x{H}, 프레임 {len(rects)}개(별칭 포함), 사용률 {used:.0%}, 애니메이션 {len(anims)}종")


def legacy_alias():
    """이전 코드 호환 별칭 (공용 아틀라스에만)"""
    alias = {
        "hero_warrior_0": "hero_idle_0", "hero_warrior_1": "hero_walk_1",
        "hero_warrior_0#w": "hero_idle_0#w", "hero_warrior_1#w": "hero_walk_1#w",
        "pick_xp": "pick_xp_s_0", "fx_slash_arc": "fx_slash_arc_0",
        "proj_arrow": "proj_arrow_0", "proj_orbit_blade": "proj_orbit_blade_0",
    }
    for i in range(10):
        alias["d%d" % i] = "dn_%d" % i
    for m in ("goblin", "skeleton", "bat", "zombie", "imp"):
        for k, src in ((0, 0), (1, 2)):
            alias[f"mon_{m}_{k}"] = f"mon_{m}_move_{src}"
            alias[f"mon_{m}_{k}#w"] = f"mon_{m}_move_{src}#w"
    for b in ("skeleton_king", "butcher", "demon_lord"):
        for k, src in ((0, 0), (1, 3)):
            alias[f"boss_{b}_{k}"] = f"boss_{b}_walk_{src}"
            alias[f"boss_{b}_{k}#w"] = f"boss_{b}_walk_{src}#w"
    return alias


# 받은 그림의 한 칸이 깨졌을 때 다른 칸으로 바꿔 쓴다: 칸 -> 대신 쓸 칸
# (마법사 회오리 칸은 2026-12-16 move_mage_sky로 다시 받아 비었다)
FRAME_SWAP = {}


def main():
    frames = load_frames()
    for a, b in FRAME_SWAP.items():
        if a in frames and b in frames:
            frames[a] = dict(frames[a], img=frames[b]["img"].copy())
    ws = world_scales(frames)
    pv = {nm: pivot(f["img"], f["pv"]) for nm, f in frames.items()}
    imgs = {nm: f["img"] for nm, f in frames.items() if not nm.startswith("tile_")}
    for nm in list(imgs):
        if nm.startswith(WHITE_PREFIX):
            w = imgs[nm].copy()
            w[w[..., 3] > 0, :3] = 255
            imgs[nm + "#w"] = w
            ws[nm + "#w"] = ws[nm]
            pv[nm + "#w"] = pv[nm]
    # 직업별로 나눈다 (#w 판은 원본과 같은 직업으로)
    owner = {}
    for nm in imgs:
        owner[nm] = CLASS_OF_SHEET.get(frames[nm.split("#")[0]]["sheet"], "")
    base = {nm: im for nm, im in imgs.items() if owner[nm] == ""}
    for nm, im in legacy_frames().items():
        base[nm] = im
        ws[nm] = 1.0
        pv[nm] = [im.shape[1] / 2.0, im.shape[0] / 2.0]
    pack_one(base, ws, pv, "atlas", legacy_alias())
    for cls in CLASSES:
        part = {nm: im for nm, im in imgs.items() if owner[nm] == cls}
        if part:
            pack_one(part, ws, pv, "atlas_" + cls, min_width=256)
        else:
            # 그림이 없는 직업은 예전 결과를 지운다(게임은 공용 아틀라스의 임시 그림을 쓴다)
            for ext in (".png", ".json", ".png.import"):
                p = os.path.join(OUT, "atlas_" + cls + ext)
                if os.path.exists(p):
                    os.remove(p)
    floor = build_floor(frames)
    if floor is not None:
        Image.fromarray(floor).save(os.path.join(OUT, "floor.png"))


if __name__ == "__main__":
    main()
