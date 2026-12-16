#!/usr/bin/env python3
"""img/ 의 AI 시트를 프레임으로 잘라 art/atlas_src/ 에 저장한다.

사용: python3 tools/extract.py [시트키...]    (생략하면 전부)
결과: art/atlas_src/{시트}/{ID}.png, art/atlas_src/meta.json, art/atlas_src/_contact/{시트}.png
"""
import glob
import json
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

sys.path.insert(0, os.path.dirname(__file__))
import slicelib as S  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "atlas_src")

# ---------------------------------------------------------------- 사양
# f: 원본 px → 아틀라스 px 축소 배율, K: 원본 1px 가 게임 화면에서 차지하는 월드 px
# rows: 각 행. groups=[(ID 접두, 개수)], stack=행 안에서 위아래로 쌓인 줄 수, ids=직접 지정, skip=건너뜀
# pv: 'b'(발바닥 중앙) 또는 'c'(중앙)
MON = ["goblin", "skeleton", "bat", "zombie", "imp"]
EXTRA = ["ghoul", "wolf", "skeleton_archer", "fishman", "succubus", "necromancer"]
ALL11 = MON + EXTRA


def R(*groups, **kw):
    d = {"groups": list(groups)}
    d.update(kw)
    return d


SHEETS = {
    "hero": dict(file="픽셀 기사", f=3, K=0.54, labels=True, pv="b", colors=40, rows=[
        R(("hero_idle", 4)), R(("hero_walk", 6)), R(("hero_atk", 5)), R(("hero_shoot", 3)),
        R(("hero_hurt", 2)), R(("hero_levelup", 4)), R(("hero_die", 7))]),
    "mon_basic": dict(file="마젠타 배경의 적 몬스터", f=3, K=0.54, labels=False, cells=True, pv="b", colors=48, rows=[
        R((f"mon_{m}_move", 4), (f"mon_{m}_die", 3), pv=("c" if m == "bat" else "b")) for m in MON]),
    "mon_extra": dict(file="마젠타 배경 몬스터 픽셀", f=3, K=0.54, labels=True, pv="b", colors=48, rows=[
        R(("mon_ghoul_move", 4), ("mon_ghoul_die", 3)),
        R(("mon_wolf_move", 4), ("mon_wolf_die", 3)),
        R(("mon_skeleton_archer_move", 4), ("mon_skeleton_archer_atk", 2), ("mon_skeleton_archer_die", 3)),
        R(("mon_fishman_move", 4), ("mon_fishman_atk", 2), ("mon_fishman_die", 3)),
        R(("mon_succubus_move", 4), ("mon_succubus_die", 3), pv="c"),
        R(("mon_necromancer_move", 4), ("mon_necromancer_atk", 2), ("mon_necromancer_die", 3))]),
    "mon_elite": dict(cells=True, file="엘리트 몬스터", f=3, K=0.54, labels=True, pv="b", colors=64, rows=[R((f"mon_{s}_elite_move", 4), (f"mon_{s}_elite_die", 2), pv=("c" if s in ("bat", "succubus") else "b"))
                         for s in ALL11]),
    "boss_skeleton_king": dict(file="해골 왕 보스", f=3, K=0.85, labels=True, pv="b", colors=48, rows=[
        R(("boss_skeleton_king_idle", 4)), R(("boss_skeleton_king_walk", 6)), R(("boss_skeleton_king_atk", 5)),
        R(("boss_skeleton_king_skill", 5)), R(("boss_skeleton_king_hurt", 1)),
        R(("boss_skeleton_king_die", 8), stack=2)]),
    "boss_butcher": dict(cells=True, file="보스 버처", f=3, K=0.85, labels=True, pv="b", colors=48, rows=[
        R(("boss_butcher_idle", 4)), R(("boss_butcher_walk", 6)), R(("boss_butcher_atk", 5)),
        R(("boss_butcher_skill", 5)), R(("boss_butcher_hurt", 1)), R(("boss_butcher_die", 8), stack=2)]),
    "boss_demon_lord": dict(file="날개 달린 악마", ycuts=[140, 281, 429, 581, 704, 832], f=3, K=0.85, labels=True, pv="b", colors=48, rows=[
        R(("boss_demon_lord_idle", 4)), R(("boss_demon_lord_walk", 6)), R(("boss_demon_lord_atk", 5)),
        R(("boss_demon_lord_skill", 5)), R(("boss_demon_lord_hurt", 1)), R(("boss_demon_lord_die", 8), stack=2)]),
    "wpn_slash": dict(file="초승달 베기", f=12, K=0.54, labels=False, pv="c", colors=16, rgap=20, rows=[
        R(("fx_slash_arc", 6))]),
    "wpn_slash_b": dict(file="검기 잔상", f=12, K=0.54, labels=False, pv="c", colors=16, rgap=20, rows=[
        R(("fx_slash_arcb", 6))]),
    "wpn_slash_evo": dict(file="마법 베기", f=10, K=0.54, labels=False, pv="c", colors=24, rgap=20, rows=[
        R(("fx_slash_evo", 6))]),
    "wpn_slash_wind": dict(file="속도선", f=12, K=0.54, labels=False, pv="c", colors=12, rgap=20, rows=[
        R(("fx_slash_wind", 3))]),
    "wpn_slash_hit": dict(cells=True, file="반짝임 효과 패널", f=10, K=0.54, labels=False, pv="c", colors=12, rgap=20, rows=[
        R(("fx_slash_hit", 3))]),
    "wpn_orbit": dict(cells=True, file="회전 검과", f=4, K=0.54, labels=True, pv="c", colors=40, rows=[
        R(("proj_orbit_blade", 4)), R(("fx_orbit_trail", 4)), R(("proj_orbit_blade_evo", 4)),
        R(("fx_orbit_trail_evo", 4))]),
    "wpn_arrow": dict(file="화살 스프라이트", f=5, K=0.54, labels=True, pv="c", colors=32, rows=[
        R(("proj_arrow", 3)), R(("proj_arrow_evo", 4)), R(("fx_arrow_muzzle", 3)), R(("fx_arrow_hit", 4)),
        R(("fx_arrow_hit_evo", 4))]),
    "wpn_lightning": dict(cells=True, file="번개 효과", f=8, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("fx_bolt_seg", 4), ("fx_bolt_seg_evo", 4)), R(("fx_bolt_node", 4), ("fx_bolt_node_evo", 4)),
        R(("fx_bolt_origin", 4)), R(("fx_bolt_strike", 6), pv="b")]),
    "fx_hit": dict(cells=True, file="레트로 픽셀 효과", f=6, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("fx_hit_spark", 4), ("fx_hit_crit", 6)), R(("fx_hit_slashmark", 5), ("fx_hit_ring", 5)),
        R(("fx_blood_splat", 6), ("fx_blood_drop", 4)), R(("fx_dust", 6))]),
    "fx_death": dict(cells=True, file="폭발 이펙트", f=3, K=0.54, labels=True, pv="c", colors=48, rows=[
        R(("fx_death_bone", 6)), R(("fx_death_flesh", 6)), R(("fx_death_soul", 6)), R(("fx_death_smoke", 6)),
        R(("fx_death_fire", 6)), R(("fx_death_elite", 8)), R(("fx_death_boss", 10), stack=2),
        R(("fx_spawn", 6))]),
    "pickups": dict(file="아이템 스프라이트 차트", f=5, K=0.54, labels=True, pv="c", colors=48, rows=[
        R(ids=["pick_xp_s_0", "pick_xp_s_1", "pick_xp_s_2", "pick_xp_m_0", "pick_xp_m_1", "pick_xp_m_2",
               "pick_xp_l_0", "pick_xp_l_1", "pick_xp_l_2"], stack=3, groups=[("x", 9)]),
        R(("pick_gold", 6)), R(("pick_heart", 4)), R(("pick_chest", 4)), R(("fx_pick_flash", 4)),
        R(("fx_xp_trail", 3))]),
    "enemy_proj": dict(cells=True, file="투사체 스프라이트", f=7, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("es_fireball", 4), ("es_fireball_trail", 4)), R(("es_aimed", 4)),
        R(("es_bone", 4), ("es_arrow", 2)), R(("es_orb", 4), ("es_hit", 2))]),
    "fx_boss": dict(cells=True, file="보스 스킬 이펙트", f=3, K=0.54, labels=True, pv="c", colors=48, rows=[
        R(("fx_boss_warn", 4)), R(("fx_telegraph_dash", 4)), R(("fx_summon_portal", 6)),
        R(("fx_summon_rune", 4)), R(("fx_enrage_aura", 4)), R(("fx_ground_crack", 5)), R(("fx_dash_trail", 3))]),
    "fx_player": dict(file="픽셀 효과 스프라이트 아틀라스", ycuts=[210, 290, 464, 625, 750, 880], f=4, K=0.54, labels=True, pv="c", colors=48, rows=[
        R(("fx_levelup_pillar", 8), pv="b"), R(("fx_levelup_ring", 5)), R(("fx_evolve", 8), stack=2),
        R(("fx_guard", 4)), R(("fx_heal", 6)), R(("fx_run_dust", 4))]),
    "font": dict(file="폰트 스타일표", f=9, K=0.54, labels=False, pv="b", colors=12, rgap=10, rows=[
        R(ids=[f"{p}_{g}" for g in list("0123456789") + ["plus", "minus", "bang", "k"]], groups=[("x", 14)])
        for p in ("dn", "dc", "dh", "dx")]),
    "icons": dict(cells=True, file="무기 아이콘", f=5, K=0.54, labels=True, pv="c", colors=64, rows=[
        R(ids=["icon_slash", "icon_orbit_blade", "icon_arrow", "icon_lightning"], groups=[("x", 4)]),
        R(ids=[f"icon_{n}_evo_{i}" for i in (0, 1) for n in ("slash", "orbit_blade", "arrow", "lightning")],
          groups=[("x", 8)], stack=2),
        R(ids=[f"icon_{n}" for n in ("might", "haste", "vitality", "magnet", "swift", "area", "crit")],
          groups=[("x", 7)]),
        R(ids=[f"icon_{n}" for n in ("heal", "gold", "chest", "kills", "time")], groups=[("x", 5)])]),
    "equip": dict(file="장비 아이콘 아틀라스 (1)", f=5, K=0.54, labels=True, pv="c", colors=64, rows=[
        R(ids=[f"item_{k}_{t}" for t in (1, 2, 3, 4)] + [f"item_{k}_4_glow"], groups=[("x", 5)])
        for k in ("helm", "armor", "gloves", "boots", "ring")] + [R(skip=True)]),
    "ui": dict(file="판타지 게임 UI", order=True, raw=True, labels=False, f=5, K=0.54, pv="c", colors=48, rows=[], min_area=30,
               ids=['ui_card_0', 'ui_card_1', 'ui_card_2', 'ui_card_3', 'ui_card_sel_0', 'ui_card_sel_1', 'ui_tag_new', 'ui_tag_up', 'ui_hp_frame', 'ui_hp_fill_0', 'ui_hp_fill_1', 'ui_hp_fill_2', 'ui_hp_fill_3', 'ui_xp_frame', 'ui_xp_fill_0', 'ui_xp_fill_1', 'ui_xp_fill_2', 'ui_xp_fill_3', 'ui_boss_frame', 'ui_boss_fill_0', 'ui_boss_fill_1', 'ui_boss_fill_2', 'ui_boss_fill_3', 'ui_slot', 'ui_slot_sel', 'ui_joy_base', 'ui_joy_knob_0', 'ui_joy_knob_1', 'ui_btn_0', 'ui_btn_1', 'ui_btn_pause_0', 'ui_btn_pause_1', 'ui_btn_settings_0', 'ui_btn_settings_1', 'ui_stat_power', 'ui_stat_speed', 'ui_stat_hp', 'ui_stat_magnet', 'ui_stat_crit', 'ui_toast']),
    "props": dict(file="던전 픽셀 아트 타일셋", order=True, raw=True, labels=False, f=5.8, K=0.54, pv="b", colors=64, rows=[], min_area=30,
                  rowh=120, big=600, ids=None,
                  anchors=[('tile_floor_a', (47, 67)), ('tile_floor_b', (259, 67)), ('tile_floor_c', (471, 67)), ('prop_torch_0', (706, 34)), ('prop_torch_1', (821, 58)), ('prop_torch_2', (931, 77)), ('prop_torch_3', (1040, 58)), ('prop_candle_0', (1181, 118)), ('prop_candle_1', (1264, 93)), ('prop_candle_2', (1347, 123)), ('prop_candle_3', (1428, 103)), ('prop_pillar', (41, 305)), ('prop_bones_0', (307, 361)), ('prop_bones_1', (505, 355)), ('prop_bones_2', (692, 356)), ('prop_barrel_0', (931, 330)), ('prop_barrel_1', (1127, 325)), ('prop_barrel_2', (1312, 350)), ('prop_altar_0', (310, 568)), ('prop_altar_1', (607, 518)), ('prop_altar_2', (905, 516)), ('prop_altar_3', (1202, 570)), ('prop_crack_0', (53, 828)), ('prop_crack_1', (317, 816)), ('prop_crack_2', (567, 825)), ('prop_blood_0', (816, 847)), ('prop_blood_1', (1070, 840)), ('prop_blood_2', (1341, 859))]),
    # ---- 직업 확장 (docs/atlas/24~35). 정의서의 시트 규칙을 그대로 옮겼다. f는 받은 시트에 맞춰 조정한다.
    # 24_hero_mage.md
    "hero_mage": dict(ycuts=[150, 291, 432, 555, 669, 817], grid_len=90, file="픽셀 마법사", f=3, K=0.54, labels=True, pv="b", colors=40, rows=[
        R(("hero_mage_idle", 4)), R(("hero_mage_walk", 6)), R(("hero_mage_atk", 5)), R(("hero_mage_shoot", 3)),
        R(("hero_mage_hurt", 2)), R(("hero_mage_levelup", 4)), R(("hero_mage_die", 7))]),
    # 25_hero_elf.md
    "hero_elf": dict(ycuts=[139, 277, 431, 558, 663, 811], file="픽셀 엘프", f=3, K=0.54, labels=True, pv="b", colors=40, rows=[
        R(("hero_elf_idle", 4)), R(("hero_elf_walk", 6)), R(("hero_elf_atk", 5)), R(("hero_elf_shoot", 3)),
        R(("hero_elf_hurt", 2)), R(("hero_elf_levelup", 4)), R(("hero_elf_die", 7))]),
    # 26_hero_paladin.md
    "hero_paladin": dict(ycuts=[139, 274, 408, 532, 649, 790], file="픽셀 성전사", f=3, K=0.54, labels=True, pv="b", colors=40, rows=[
        R(("hero_paladin_idle", 4)), R(("hero_paladin_walk", 6)), R(("hero_paladin_atk", 5)), R(("hero_paladin_shoot", 3)),
        R(("hero_paladin_hurt", 2)), R(("hero_paladin_levelup", 4)), R(("hero_paladin_die", 7))]),
    # 27_hero_necromancer.md
    "hero_necromancer": dict(ycuts=[141, 274, 426, 536, 639, 786], file="픽셀 네크로맨서", f=3, K=0.54, labels=True, pv="b", colors=40, rows=[
        R(("hero_necromancer_idle", 4)), R(("hero_necromancer_walk", 6)), R(("hero_necromancer_atk", 5)),
        R(("hero_necromancer_shoot", 3)), R(("hero_necromancer_hurt", 2)), R(("hero_necromancer_levelup", 4)),
        R(("hero_necromancer_die", 7))]),
    # 28_class_warrior.md
    "cls_warrior_axe": dict(cells=True, file="전사 도끼", f=6, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("proj_axe", 4)), R(("proj_axe_evo", 4))]),
    "cls_warrior_fx": dict(cells=True, file="전사 기술 이펙트", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("fx_shield_dash", 3)), R(("fx_shield_bash", 4)), R(("ult_quake", 6), pv="b"),
        R(("ult_quake_rock", 4), ("fx_rage_aura", 4), ("fx_rage_gain", 3))]),
    # 29_class_mage.md
    "cls_mage_proj": dict(cells=True, file="마법사 투사체", f=6, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("proj_orb_fire", 4)), R(("proj_orb_ice", 4)), R(("proj_orb_shock", 4)), R(("proj_fireball", 4)), R(("proj_fireball_evo", 4))]),
    "cls_mage_fx": dict(cells=True, file="마법사 착탄 반응", f=3, K=0.54, labels=False, pv="c", colors=40, rgap=12, rows=[
        R(("fx_orb_pop_fire", 4), ("fx_orb_pop_ice", 4), ("fx_orb_pop_shock", 4)),
        R(("fx_fire_patch", 4), ("fx_frost_ring", 5)),
        R(("fx_react_steam", 6), ("fx_react_overload", 6)),
        R(("fx_react_supercond", 5), ("fx_status_fire", 4), ("fx_status_ice", 4), ("fx_status_shock", 4))]),
    "cls_mage_meteor": dict(cells=True, file="메테오", f=4, K=0.54, labels=False, pv="c", colors=40, rgap=12, rows=[
        R(("ult_meteor", 3)), R(("ult_meteor_hit", 6), pv="b")]),
    # 30_class_elf.md
    "cls_elf": dict(cells=True, file="엘프 기술", f=5, K=0.54, labels=False, pv="b", colors=40, rgap=12, rows=[
        R(("skill_trap", 2), ("skill_trap_evo", 3)), R(("ally_wolf_run", 4), ("ally_wolf_bite", 3)),
        R(("ult_arrow_rain", 3), pv="c"), R(("fx_trap_snap", 4), ("fx_arrow_rain_hit", 4), pv="c")]),
    "cls_elf_focus": dict(cells=True, file="엘프 집중", f=5, K=0.54, labels=False, pv="c", colors=24, rgap=12, rows=[
        R(("fx_focus_ready", 4), pv="b"), R(("proj_focus_arrow", 3), ("fx_focus_hit", 5)), R(("fx_momentum", 3), pv="b")]),
    # 31_class_paladin.md
    "cls_paladin_hammer": dict(cells=True, file="성전사 망치", f=6, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("proj_hammer", 4)), R(("proj_hammer_evo", 4))]),
    "cls_paladin_fx": dict(cells=True, file="성전사 신성", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("fx_hammer_hit", 4), ("fx_hammer_burst", 5)), R(("fx_holy_aura", 4), pv="b"), R(("skill_sanctuary", 4), pv="b"),
        R(("ult_divine_pillar", 6), pv="b"), R(("ult_divine_shield", 4), ("fx_faith_block", 4), ("fx_faith_gain", 3))]),
    # 32_class_necromancer.md
    "cls_necro": dict(cells=True, file="네크로맨서 해골", f=5, K=0.54, labels=False, pv="b", colors=40, rgap=12, rows=[
        R(("proj_bone_spear", 2), ("ally_skeleton_rise", 5)), R(("ally_skeleton_walk", 4), ("ally_skeleton_atk", 3)),
        R(("ally_skeleton_lord_walk", 4), ("ally_skeleton_lord_atk", 3)), R(("fx_corpse", 2), ("fx_soul_wisp", 4))]),
    # 50_ally_motion.md: 동료 움직임 (늑대 = 엘프, 해골 = 네크로맨서 아틀라스)
    "ally_wolf_motion": dict(cells=True, file="늑대 움직임", f=5, K=0.54, labels=False, pv="b", colors=40, rgap=12, rows=[
        R(("ally_wolf_trot", 6)), R(("ally_wolf_gallop", 6)), R(("ally_wolf_idle", 4)), R(("ally_wolf_leap", 4)), R(("ally_wolf_howl", 4))]),
    "ally_skel_motion": dict(file="해골 움직임", ycuts=[490], even=True, grid_len=2000, xcuts=[
        [122, 222, 320, 413, 509, 609, 726, 815, 905, 994, 1107, 1217, 1303, 1406],
        [123, 226, 324, 416, 509, 611, 726, 814, 903, 994, 1106, 1230, 1321, 1419]], f=5, K=0.54, labels=False, pv="b", colors=40, rgap=12, rows=[
        R(("ally_skeleton_shamble", 6), ("ally_skeleton_idle", 4), ("ally_skeleton_die", 5)),
        R(("ally_skeleton_lord_shamble", 6), ("ally_skeleton_lord_idle", 4), ("ally_skeleton_lord_die", 5))]),
    # 64_skill_fx_extra.md: 빠진 이펙트, 직업 특수기, 해골 등급 (2026-12-11)
    "fx_extra_hit": dict(cells=True, file="추가 타격 이펙트", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("fx_axe_hit", 5)), R(("fx_slash_wave", 5)), R(("fx_bite", 4)), R(("fx_death_bug", 5))]),
    "fx_extra_burst": dict(cells=True, file="추가 폭발 이펙트", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("fx_fire_burst", 6)), R(("fx_rage_burst", 6)), R(("fx_spirit_appear", 6)), R(("fx_spirit_vanish", 5))]),
    "fx_extra_vine": dict(cells=True, file="추가 덩굴 뼈창", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("sx_vines", 6), pv="b"), R(("proj_bonespear", 2))]),
    "fx_special": dict(file="특수기 이펙트", ycuts=[270, 507, 758], even=True, f=3, K=0.54, labels=False, pv="c", colors=40, rgap=12, rows=[
        R(("fx_special_mage", 6)), R(("fx_special_elf", 6)), R(("fx_special_paladin", 6)), R(("fx_special_necromancer", 6))]),
    "icons_special": dict(cells=True, file="특수기 아이콘", f=3, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=[f"icon_special_{c}" for c in ("warrior", "mage", "elf", "paladin", "necromancer")] + ["icon_lock", "item_gold_pouch"], groups=[("x", 7)])]),
    "ally_skel_tiers": dict(cells=True, file="해골 등급", f=5, K=0.54, labels=False, pv="b", colors=40, rgap=12, rows=[
        R(("ally_skeleton_t1_walk", 6), ("ally_skeleton_t1_idle", 4), ("ally_skeleton_t1_atk", 3)),
        R(("ally_skeleton_t2_walk", 6), ("ally_skeleton_t2_idle", 4), ("ally_skeleton_t2_atk", 3))]),
    "cls_necro_fx": dict(cells=True, file="네크로맨서 이펙트", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("fx_bone_hit", 4)), R(("fx_corpse_explode", 6)), R(("ult_legion_rift", 5), pv="b"), R(("fx_bone_shield", 4))]),
    # 33_spirits.md
    "spirits": dict(cells=True, file="정령 요정", f=6, K=0.54, labels=False, pv="c", colors=40, rgap=12, rows=[
        R(("spirit_fire_idle", 4)), R(("spirit_water_idle", 4)), R(("spirit_wind_idle", 4)), R(("spirit_earth_idle", 4))]),
    "spirit_fx": dict(cells=True, file="정령 공격", f=3, K=0.54, labels=False, pv="c", colors=32, rgap=12, rows=[
        R(("proj_spirit_fire", 4), ("fx_spirit_fire_burst", 5)), R(("fx_spirit_heal", 5)), R(("fx_spirit_gust", 5)),
        R(("fx_spirit_shield", 4), ("fx_spirit_shield_break", 4))]),
    "spirit_icons": dict(cells=True, file="정령 아이콘", f=13, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(ids=["icon_spirit_fire", "icon_spirit_water", "icon_spirit_wind", "icon_spirit_earth"], groups=[("x", 4)])]),
    # 34_equip_mythic.md
    "equip_mythic": dict(cells=True, file="신화 장비", f=5, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=[f"item_{k}_5" for k in ("helm", "armor", "gloves", "boots", "ring")], groups=[("x", 5)]),
        R(ids=[f"item_{k}_5_glow" for k in ("helm", "armor", "gloves", "boots", "ring")], groups=[("x", 5)])]),
    # 35_ui_classes.md
    "portraits": dict(cells=True, file="직업 초상화", f=4, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=[f"portrait_{c}" for c in ("warrior", "mage", "elf", "paladin", "necromancer")], groups=[("x", 5)])]),
    "ui_class": dict(file="직업 UI 키트", order=True, raw=True, labels=False, f=5, K=0.54, pv="c", colors=0, rows=[], min_area=30,
        # 받은 시트에서 세로 중심 순서로 매겨지는 순서 (키 큰 자물쇠, 패널, 주먹 아이콘이 같은 줄 낮은 그림보다 앞)
        ids=["ui_lock", "ui_panel", "ui_row_0", "ui_row_1", "ui_gauge_icon_rage", "ui_gauge_frame",
             "ui_gauge_fill_rage", "ui_gauge_fill_element", "ui_gauge_fill_focus", "ui_gauge_fill_faith", "ui_gauge_fill_corpse",
             "ui_gauge_icon_element", "ui_gauge_icon_focus", "ui_gauge_icon_faith", "ui_gauge_icon_corpse",
             "ui_ult_frame_0", "ui_ult_frame_1",
             "ui_ult_quake", "ui_ult_meteor", "ui_ult_storm", "ui_ult_divine", "ui_ult_legion"]),
    "icons_class": dict(cells=True, file="직업 무기 아이콘", min_area=40, dil=0, f=5, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=["icon_axe", "icon_axe_evo", "icon_shield", "icon_orb", "icon_orb_evo", "icon_fireball", "icon_fireball_evo", "icon_frost"],
          groups=[("x", 8)]),
        R(ids=["icon_trap", "icon_trap_evo", "icon_wolf", "icon_hammer", "icon_hammer_evo", "icon_aura", "icon_sanctuary",
               "icon_bonespear", "icon_skeleton", "icon_skeleton_evo", "icon_corpse"], groups=[("x", 11)])]),
    # 37_skill_icons.md (직업 기술 아이콘 48×48, 줄마다 직업 하나)
    "skill_icons": dict(cells=True, file="직업 기술 아이콘", min_area=40, dil=0, f=5, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=[f"skill_icon_{s}" for s in row], groups=[("x", 3)]) for row in (
            ("leap", "whirl", "warcry"), ("blink", "ball", "prison"), ("vault", "snipe", "vines"),
            ("nova", "taunt", "release"), ("harvest", "plague", "golem"))]),
    # ---- v2 (docs/atlas/38~44, art/generate_v2)
    # 41_bosses_v2.md: 줄 이름표 없음, 줄 사이 보라 구분선
    **{f"boss_{b}": dict(cells=True, file=fn, f=3, K=0.85, labels=False, pv="b", colors=48, rows=[
        R((f"boss_{b}_idle", 3 if b == "frost_lich" else 4)), R((f"boss_{b}_walk", 6)), R((f"boss_{b}_atk", 5)),
        R((f"boss_{b}_skill", 5)), R((f"boss_{b}_hurt", 1)), R((f"boss_{b}_die", 8))])
       for b, fn in (("spider_queen", "보스 거미 여왕"), ("frost_lich", "보스 서리 리치"), ("flame_golem", "보스 화염 골렘"))},
    # 39_relics.md
    "relics": dict(cells=True, file="회전 유물", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("relic_blade", 4), ("relic_axe_ring", 4), ("relic_flail", 4)),
        R(("relic_fire_orb", 4), ("relic_frost_shard", 4), ("relic_spark_orb", 4)),
        R(("relic_wind_leaf", 4), ("relic_thorn_seed", 4), ("relic_hawk_feather", 4)),
        R(("relic_light_hammer", 4), ("relic_holy_shield", 4), ("relic_stigma_orb", 4)),
        R(("relic_skull", 4), ("relic_soul_flame", 4), ("relic_bone_blade", 4)),
        R(("relic_pickup", 4))]),
    "loot_items": dict(cells=True, file="소모 아이템", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("item_mana_potion", 4)),
        R(("item_ult_crystal", 4)),
        R(("icon_luck", 1), ("icon_ult_scroll", 1), ("icon_mana_potion", 1), ("icon_luck_charm", 1)),
        R(("item_heal_potion", 4))]),
    "unique_gear": dict(cells=True, file="희귀 장비", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("uitem_u_lich_crown", 1), ("uitem_u_bone_plate", 1), ("uitem_u_grave_ring", 1)),
        R(("uitem_u_hook_gloves", 1), ("uitem_u_slaughter_boots", 1), ("uitem_u_apron", 1)),
        R(("uitem_u_eight_eyes", 1), ("uitem_u_fang_gloves", 1), ("uitem_u_silk_boots", 1)),
        R(("uitem_u_frost_crown", 1), ("uitem_u_ice_heart", 1), ("uitem_u_cold_robe", 1)),
        R(("uitem_u_lava_fist", 1), ("uitem_u_obsidian", 1), ("uitem_u_ember_ring", 1)),
        R(("uitem_u_demon_horns", 1), ("uitem_u_shadow_step", 1), ("uitem_u_dominion", 1))]),
    # 48_class_gear.md, 49_accessories.md: 직업 장비(줄 = 종 0~2, 칸 = 투구, 갑옷, 장갑, 장화, 보조), 공용 장신구
    "cgear_warrior": dict(cells=True, file="직업 장비 전사", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("gear_warrior_helm_0", 1), ("gear_warrior_armor_0", 1), ("gear_warrior_gloves_0", 1), ("gear_warrior_boots_0", 1), ("gear_warrior_offhand_0", 1)),
        R(("gear_warrior_helm_1", 1), ("gear_warrior_armor_1", 1), ("gear_warrior_gloves_1", 1), ("gear_warrior_boots_1", 1), ("gear_warrior_offhand_1", 1)),
        R(("gear_warrior_helm_2", 1), ("gear_warrior_armor_2", 1), ("gear_warrior_gloves_2", 1), ("gear_warrior_boots_2", 1), ("gear_warrior_offhand_2", 1)),
        R(("gear_warrior_helm_3", 1), ("gear_warrior_armor_3", 1), ("gear_warrior_gloves_3", 1), ("gear_warrior_boots_3", 1), ("gear_warrior_offhand_3", 1)),
        R(("gear_warrior_helm_4", 1), ("gear_warrior_armor_4", 1), ("gear_warrior_gloves_4", 1), ("gear_warrior_boots_4", 1), ("gear_warrior_offhand_4", 1)),
        R(("gear_warrior_ring_0", 1), ("gear_warrior_ring_1", 1), ("gear_warrior_neck_0", 1), ("gear_warrior_neck_1", 1))]),
    "cgear_mage": dict(cells=True, file="직업 장비 마법사", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("gear_mage_helm_0", 1), ("gear_mage_armor_0", 1), ("gear_mage_gloves_0", 1), ("gear_mage_boots_0", 1), ("gear_mage_offhand_0", 1)),
        R(("gear_mage_helm_1", 1), ("gear_mage_armor_1", 1), ("gear_mage_gloves_1", 1), ("gear_mage_boots_1", 1), ("gear_mage_offhand_1", 1)),
        R(("gear_mage_helm_2", 1), ("gear_mage_armor_2", 1), ("gear_mage_gloves_2", 1), ("gear_mage_boots_2", 1), ("gear_mage_offhand_2", 1)),
        R(("gear_mage_helm_3", 1), ("gear_mage_armor_3", 1), ("gear_mage_gloves_3", 1), ("gear_mage_boots_3", 1), ("gear_mage_offhand_3", 1)),
        R(("gear_mage_helm_4", 1), ("gear_mage_armor_4", 1), ("gear_mage_gloves_4", 1), ("gear_mage_boots_4", 1), ("gear_mage_offhand_4", 1)),
        R(("gear_mage_ring_0", 1), ("gear_mage_ring_1", 1), ("gear_mage_neck_0", 1), ("gear_mage_neck_1", 1))]),
    "cgear_elf": dict(cells=True, file="직업 장비 엘프", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("gear_elf_helm_0", 1), ("gear_elf_armor_0", 1), ("gear_elf_gloves_0", 1), ("gear_elf_boots_0", 1), ("gear_elf_offhand_0", 1)),
        R(("gear_elf_helm_1", 1), ("gear_elf_armor_1", 1), ("gear_elf_gloves_1", 1), ("gear_elf_boots_1", 1), ("gear_elf_offhand_1", 1)),
        R(("gear_elf_helm_2", 1), ("gear_elf_armor_2", 1), ("gear_elf_gloves_2", 1), ("gear_elf_boots_2", 1), ("gear_elf_offhand_2", 1)),
        R(("gear_elf_helm_3", 1), ("gear_elf_armor_3", 1), ("gear_elf_gloves_3", 1), ("gear_elf_boots_3", 1), ("gear_elf_offhand_3", 1)),
        R(("gear_elf_helm_4", 1), ("gear_elf_armor_4", 1), ("gear_elf_gloves_4", 1), ("gear_elf_boots_4", 1), ("gear_elf_offhand_4", 1)),
        R(("gear_elf_ring_0", 1), ("gear_elf_ring_1", 1), ("gear_elf_neck_0", 1), ("gear_elf_neck_1", 1))]),
    "cgear_paladin": dict(cells=True, file="직업 장비 성전사", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("gear_paladin_helm_0", 1), ("gear_paladin_armor_0", 1), ("gear_paladin_gloves_0", 1), ("gear_paladin_boots_0", 1), ("gear_paladin_offhand_0", 1)),
        R(("gear_paladin_helm_1", 1), ("gear_paladin_armor_1", 1), ("gear_paladin_gloves_1", 1), ("gear_paladin_boots_1", 1), ("gear_paladin_offhand_1", 1)),
        R(("gear_paladin_helm_2", 1), ("gear_paladin_armor_2", 1), ("gear_paladin_gloves_2", 1), ("gear_paladin_boots_2", 1), ("gear_paladin_offhand_2", 1)),
        R(("gear_paladin_helm_3", 1), ("gear_paladin_armor_3", 1), ("gear_paladin_gloves_3", 1), ("gear_paladin_boots_3", 1), ("gear_paladin_offhand_3", 1)),
        R(("gear_paladin_helm_4", 1), ("gear_paladin_armor_4", 1), ("gear_paladin_gloves_4", 1), ("gear_paladin_boots_4", 1), ("gear_paladin_offhand_4", 1)),
        R(("gear_paladin_ring_0", 1), ("gear_paladin_ring_1", 1), ("gear_paladin_neck_0", 1), ("gear_paladin_neck_1", 1))]),
    "cgear_necromancer": dict(cells=True, file="직업 장비 네크로맨서", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("gear_necromancer_helm_0", 1), ("gear_necromancer_armor_0", 1), ("gear_necromancer_gloves_0", 1), ("gear_necromancer_boots_0", 1), ("gear_necromancer_offhand_0", 1)),
        R(("gear_necromancer_helm_1", 1), ("gear_necromancer_armor_1", 1), ("gear_necromancer_gloves_1", 1), ("gear_necromancer_boots_1", 1), ("gear_necromancer_offhand_1", 1)),
        R(("gear_necromancer_helm_2", 1), ("gear_necromancer_armor_2", 1), ("gear_necromancer_gloves_2", 1), ("gear_necromancer_boots_2", 1), ("gear_necromancer_offhand_2", 1)),
        R(("gear_necromancer_helm_3", 1), ("gear_necromancer_armor_3", 1), ("gear_necromancer_gloves_3", 1), ("gear_necromancer_boots_3", 1), ("gear_necromancer_offhand_3", 1)),
        R(("gear_necromancer_helm_4", 1), ("gear_necromancer_armor_4", 1), ("gear_necromancer_gloves_4", 1), ("gear_necromancer_boots_4", 1), ("gear_necromancer_offhand_4", 1)),
        R(("gear_necromancer_ring_0", 1), ("gear_necromancer_ring_1", 1), ("gear_necromancer_neck_0", 1), ("gear_necromancer_neck_1", 1))]),
    "accessories": dict(cells=True, file="공용 장신구", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("gear_any_ring_0", 1), ("gear_any_ring_1", 1), ("gear_any_ring_2", 1), ("gear_any_ring_3", 1)),
        R(("gear_any_neck_0", 1), ("gear_any_neck_1", 1), ("gear_any_neck_2", 1), ("gear_any_neck_3", 1))]),
    # 51_xp_flask.md: 경험치 물약병 채움 8단계 + 레벨 업 4프레임
    "xp_flask": dict(cells=True, file="경험치 물약병", f=3, K=0.54, labels=False, pv="c", colors=48, rows=[
        R(("xp_flask", 8)),
        R(("xp_flask_lvup", 8))]),
    # 43_misc_v2.md (한 장짜리 그림을 아이콘으로)
    "skill_bash": dict(file="방패 돌진 아이콘", f=10, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=["skill_icon_bash"], groups=[("x", 1)])]),
    # 40_spirit_portraits.md
    "spirit_portraits": dict(file="정령 초상화", f=4, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=[f"portrait_spirit_{s}" for s in ("fire", "water", "wind", "earth")], groups=[("x", 4)])]),
    # 38_weapon_items.md: 4, 4, 3 줄. ID 순서는 정의서 표 순서
    **{f"witem_{c}": dict(cells=True, file=f"무기 아이템 {kn}", min_area=40, f=5, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=[f"witem_w_{p}_{t}" for t in ("1a", "1b", "2a", "2b")], groups=[("x", 4)]),
        R(ids=[f"witem_w_{p}_{t}" for t in ("3a", "3b", "4a", "4b")], groups=[("x", 4)]),
        R(ids=[f"witem_w_{p}_{t}" for t in ("5a", "5b", "6")], groups=[("x", 3)])])
       for c, kn, p in (("warrior", "전사", "war"), ("mage", "마법사", "mag"), ("elf", "엘프", "elf"),
                        ("paladin", "성전사", "pal"), ("necromancer", "네크로맨서", "nec"))},
    # 44_spirit_forms.md: 성장(f2), 각성(f3). 줄마다 정령 하나, 4칸
    **{f"spirit_forms{k}": dict(cells=True, file=fn, f=fv, K=0.54, labels=False, pv="c", colors=48, rgap=12, rows=[
        R((f"spirit_{s}_f{k}_idle", 4)) for s in ("fire", "water", "wind", "earth")])
       for k, fn, fv in ((2, "정령 성장 모습", 3.5), (3, "정령 각성 모습", 3.5))},
    # 45_weapon_items2.md: 새 무기 종류 (c, d 줄과 두 번째 전설)
    **{f"witem2_{c}": dict(cells=True, file=f"무기 아이템2 {kn}", min_area=40, f=5, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=[f"witem_w_{p}_{t}" for t in ("1c", "1d", "2c", "2d")], groups=[("x", 4)]),
        R(ids=[f"witem_w_{p}_{t}" for t in ("3c", "3d", "4c", "4d")], groups=[("x", 4)]),
        R(ids=[f"witem_w_{p}_{t}" for t in ("5c", "5d", "6b")], groups=[("x", 3)])])
       for c, kn, p in (("warrior", "전사", "war"), ("mage", "마법사", "mag"), ("elf", "엘프", "elf"),
                        ("paladin", "성전사", "pal"), ("necromancer", "네크로맨서", "nec"))},
    # 61_weapon_items3.md: 추가 종류 4개 × 등급 5 (줄마다 종류 하나)
    **{f"witem3_{c}": dict(cells=True, file=f"무기 아이템3 {kn}", min_area=40, f=5, K=0.54, labels=False, pv="c", colors=64, rows=[
        R(ids=[f"witem_w_{p}_{g}{t}" for g in range(1, 6)], groups=[("x", 5)]) for t in "efgh"])
       for c, kn, p in (("warrior", "전사", "war"), ("mage", "마법사", "mag"), ("elf", "엘프", "elf"),
                        ("paladin", "성전사", "pal"), ("necromancer", "네크로맨서", "nec"))},
}

# ---- v3 (docs/atlas/52~54, art/generate_v2 35~)
# 53_monsters_v3.md: 줄마다 몬스터 하나(move 4, atk 2, die 3)
V3A = ["wraith", "bone_guard", "maggot", "pig_butcher", "toad", "spider"]
V3B = ["ice_wisp", "yeti", "salamander", "magma_slime", "hellhound", "demon_mage"]
for _k, _fn, _ms in (("mon_v3a", "새 몬스터 시트 A", V3A), ("mon_v3b", "새 몬스터 시트 B", V3B)):
    SHEETS[_k] = dict(cells=True, grid_len=2000, file=_fn, f=3, K=0.54, labels=False, pv="b", colors=48, rows=[
        R((f"mon_{m}_move", 4), (f"mon_{m}_atk", 2), (f"mon_{m}_die", 3), pv=("c" if m in ("wraith", "ice_wisp") else "b"))
        for m in _ms])
# 54_midbosses.md: 한 장에 둘(move 6, atk, die 6). 받은 시트 1·2는 atk가 6칸, 3은 4칸
for _i, (_pair, _na) in enumerate(((("gravekeeper", "flesh_golem"), 6), (("bog_witch", "frost_knight"), 6), (("lava_drake", "hell_knight"), 4))):
    SHEETS[f"mid_{_i + 1}"] = dict(cells=True, file=f"중간 보스 시트 {_i + 1}", grid_len=2000, f=2.5, K=0.6, labels=False, pv="b", colors=64,
                                   rows=[R((f"mid_{m}_{a}", n)) for m in _pair for a, n in (("move", 6), ("atk", _na), ("die", 6))])
# 52_bosses_hd.md: img/에 'HD 보스 <이름>' 파일이 있으면 같은 시트 키를 고해상도 설정으로 자른다
# 받은 시트(1254px)의 줄 경계(빈 가로줄 가운데)를 잰 값
HD_BOSS = {"skeleton_king": ("해골 왕", [214, 390, 592, 802, 1038]),
           "butcher": ("도살자", [224, 411, 639, 841, 1071]),
           "demon_lord": ("마왕", [208, 398, 592, 809, 1024]),
           "spider_queen": ("거미 여왕", [216, 403, 608, 825, 1048]),
           "frost_lich": ("서리 리치", [210, 407, 611, 806, 1043]),
           "flame_golem": ("화염 골렘", [207, 406, 615, 813, 1027])}
for _b, (_nm, _cuts) in HD_BOSS.items():
    _d1 = 5 if _b == "flame_golem" else 4
    if glob.glob(os.path.join(ROOT, "img", f"*HD 보스 {_nm}*.png")):
        SHEETS[f"boss_{_b}"] = dict(file=f"HD 보스 {_nm}", ycuts=_cuts, even=True, grid_len=2000, f=2.5, K=0.6, labels=False, pv="b", colors=64, rows=[
            R((f"boss_{_b}_idle", 4), (f"boss_{_b}_hurt", 1)), R((f"boss_{_b}_walk", 6)), R((f"boss_{_b}_atk", 5)),
            R((f"boss_{_b}_skill", 5)),
            # 죽음 두 줄: 화염 골렘만 5 + 4칸, 나머지는 4 + 4칸
            R(ids=[f"boss_{_b}_die_{i}" for i in range(_d1)], groups=[("x", _d1)]),
            R(ids=[f"boss_{_b}_die_{_d1 + i}" for i in range(4)], groups=[("x", 4)])])


# ---------------------------------------------------------------- 엔진
def find_file(key):
    fs = sorted(glob.glob(os.path.join(ROOT, "img", "*.png")))
    # 이름이 key로 시작하는 파일을 먼저 찾는다('전사 기술 자세'가 '성전사 기술 자세'를 잡지 않게)
    for f in fs:
        if os.path.basename(f).startswith(key):
            return f
    for f in fs:
        if key in os.path.basename(f):
            return f
    raise FileNotFoundError(key)


def panel_chrome(panel, rgb):
    """패널 색 픽셀 중 라벨/캡슐/표 테두리처럼 균일한 사각형 또는 긴 선인 성분만 chrome으로 인정한다.
    (스프라이트 자체의 어두운 보라색 픽셀은 남긴다.)"""
    lab, k = ndi.label(panel, structure=np.ones((3, 3)))
    out = np.zeros_like(panel)
    for i, sl in enumerate(ndi.find_objects(lab)):
        ys, xs = sl
        h, w = ys.stop - ys.start, xs.stop - xs.start
        m = lab[sl] == i + 1
        area = int(m.sum())
        if area < 40:
            continue
        fill = ndi.binary_fill_holes(m).sum() / float(h * w)
        thin = min(h, w) <= 8 and max(h, w) >= 60 and fill >= 0.75
        block = (area >= 700 and fill >= 0.55 and w >= 60 and h >= 20) or (area >= 300 and fill >= 0.6 and w >= 40 and h >= 10 and w >= 2.5 * h)
        if not (thin or block):
            continue
        col = rgb[sl][m].astype(np.float32)
        if col.std(axis=0).max() > 24:
            continue
        out[sl] |= ndi.binary_fill_holes(m)
    return ndi.binary_dilation(out, iterations=1)


def left_x0(panel):
    """왼쪽 라벨 패널의 오른쪽 끝 x (없으면 0). 열마다 패널 밀도를 보고 높은 구간이 끝나는 곳."""
    dens = ndi.uniform_filter1d(panel.mean(axis=0).astype(np.float32), 5)
    if dens[:40].max() < 0.18:
        return 0
    x = int(np.argmax(dens[:40] > 0.18))
    while x < len(dens) - 1 and (dens[x] > 0.18 or dens[x:x + 6].max() > 0.18):
        x += 1
    return x + 3


def comps(mask, dil):
    grown = ndi.binary_dilation(mask, iterations=dil) if dil else mask
    lab, k = ndi.label(grown, structure=np.ones((3, 3)))
    lab = np.where(mask, lab, 0)
    info = {}
    for i, sl in enumerate(ndi.find_objects(lab)):
        if sl is None:
            continue
        m = lab[sl] == i + 1
        n = int(m.sum())
        if n == 0:
            continue
        ys, xs = sl
        info[i + 1] = dict(y0=ys.start, y1=ys.stop, x0=xs.start, x1=xs.stop, n=n,
                           cy=(ys.start + ys.stop) / 2.0, cx=(xs.start + xs.stop) / 2.0)
    return lab, info


def _bdist(a, b):
    dx = max(a["x0"] - b["x1"], b["x0"] - a["x1"], 0)
    dy = max(a["y0"] - b["y1"], b["y0"] - a["y1"], 0)
    return dx * dx + dy * dy


def group_comps(info, n, axis):
    """컴포넌트를 axis(0=y로 행, 1=x로 열) 방향으로 n개 묶음으로 나눈다. [[id...]...] 또는 None."""
    ids = list(info)
    if len(ids) < n:
        return None
    lo, hi, c = ("y0", "y1", "cy") if axis == 0 else ("x0", "x1", "cx")
    # 1) 투영 방식
    ranges = sorted((info[i][lo], info[i][hi]) for i in ids)
    for gap in range(160, 0, -1):
        bs, s, e = [], ranges[0][0], ranges[0][1]
        for a, b in ranges[1:]:
            if a - e > gap:
                bs.append((s, e)); s, e = a, b
            else:
                e = max(e, b)
        bs.append((s, e))
        if len(bs) == n:
            out = [[] for _ in bs]
            for i in ids:
                for k, (a, b) in enumerate(bs):
                    if a <= info[i][c] < b:
                        out[k].append(i); break
            if all(out):
                return out
            break
    # 2) 큰 컴포넌트의 중심 간격으로 나눈다. 작은 조각은 가장 가까운 큰 조각을 따라간다.
    areas = sorted(info[i]["n"] for i in ids)
    ref = areas[int(len(areas) * 0.85)]
    big = [i for i in ids if info[i]["n"] >= max(20, 0.1 * ref)]
    if len(big) < n:
        big = sorted(ids, key=lambda i: -info[i]["n"])[:n]
    big.sort(key=lambda i: info[i][c])
    gaps = [(info[big[k + 1]][c] - info[big[k]][c], k) for k in range(len(big) - 1)]
    cuts = sorted(k for _, k in sorted(gaps, reverse=True)[:n - 1])
    groups, st = [], 0
    for k in cuts + [len(big) - 1]:
        groups.append(big[st:k + 1]); st = k + 1
    if len(groups) != n or not all(groups):
        return None
    owner = {i: gi for gi, g in enumerate(groups) for i in g}
    for i in ids:
        if i in owner:
            continue
        j = min(big, key=lambda t: _bdist(info[i], info[t]))
        owner[i] = owner[j]
    out = [[] for _ in groups]
    for i, gi in owner.items():
        out[gi].append(i)
    return out


def drop_text_holes(panel):
    """패널 안쪽의 작은 구멍(캡슐 라벨의 글자)을 chrome으로 돌린다."""
    d = ndi.binary_dilation(panel, iterations=1)
    filled = ndi.binary_fill_holes(d)
    holes = filled & ~d
    lab, k = ndi.label(holes)
    out = np.zeros_like(panel)
    for i, sl in enumerate(ndi.find_objects(lab)):
        ys, xs = sl
        if (ys.stop - ys.start) < 60 and (lab[sl] == i + 1).sum() < 9000:
            out[sl] |= lab[sl] == i + 1
    return ndi.binary_dilation(out, iterations=1)


def valley_split(sub, n):
    """붙어 있는 프레임을 열 투영의 골짜기에서 자른다. 프레임 마스크 n개 또는 None."""
    h, w = sub.shape
    prof = sub.sum(axis=0).astype(float)
    prof = ndi.uniform_filter1d(prof, 3)
    cuts = []
    for k in range(1, n):
        c = w * k / n
        lo, hi = int(c - 0.35 * w / n), int(c + 0.35 * w / n)
        lo, hi = max(lo, (cuts[-1] + 2) if cuts else 1), min(hi, w - 1)
        if hi <= lo:
            return None
        cuts.append(lo + int(np.argmin(prof[lo:hi])))
    edges = [0] + cuts + [w]
    out = []
    for a, b in zip(edges[:-1], edges[1:]):
        m = np.zeros_like(sub)
        m[:, a:b] = sub[:, a:b]
        if not m.any():
            return None
        out.append(m)
    return out


def _runs(flags, min_len):
    idx = np.flatnonzero(flags)
    out = []
    if len(idx) == 0:
        return out
    s0 = p = idx[0]
    for i in idx[1:]:
        if i != p + 1:
            out.append((s0, p + 1)); s0 = i
        p = i
    out.append((s0, p + 1))
    return [r for r in out if r[1] - r[0] >= min_len]


def find_cells(alpha, rgb, min_size=18):
    """표 격자선(배경이 아니고 색이 균일한 곧은 선)으로 칸을 찾는다. 칸 = (x0, y0, x1, y1, None)."""
    H, W = alpha.shape
    nb = alpha.astype(np.float32)
    f = rgb.astype(np.float32)
    def uni(arr, axis):
        med = np.median(arr, axis=axis, keepdims=True)
        return (np.abs(arr - med).max(axis=2) < 36).mean(axis=axis)
    hl = (nb.mean(axis=1) >= 0.80) & (uni(f, 1) >= 0.72)
    bands = _runs(~hl, min_size)
    cells = []
    for (y0, y1) in bands:
        band = nb[y0:y1]
        vl = (band.mean(axis=0) >= 0.92) & (uni(f[y0:y1], 0) >= 0.85)
        for (x0, x1) in _runs(~vl, min_size):
            sub = alpha[y0:y1, x0:x1]
            if (~sub).mean() < 0.25:
                continue
            cells.append((x0 + 2, y0 + 2, x1 - 2, y1 - 2, None))
    if len(cells) <= 1:
        return []
    return cells


def cell_rows(cells):
    cells = sorted(cells, key=lambda c: (c[1] + c[3]) / 2)
    rows = []
    for c in cells:
        cy = (c[1] + c[3]) / 2
        if rows and abs(cy - rows[-1][0]) < 6:
            rows[-1][1].append(c)
        else:
            rows.append([cy, [c]])
    return [sorted(r[1], key=lambda c: c[0]) for r in rows]


def split_region(m, n, fdil, even=False):
    """m(불리언)을 x 방향으로 n개 프레임 마스크로 나눈다.
    even=True면 m의 폭이 칸 전체이고 프레임이 고르게 놓였다고 보고, 빈 열로 정확히 n개가 안 나뉘면 골짜기 분할을 쓴다."""
    if n == 1:
        return [m]
    b = S.bands(m, 0, 1, 1)
    for gap in range(1, 200):
        b = S.bands(m, 0, gap, 1)
        if len(b) <= n:
            break
    ok = len(b) == n
    if ok and even:
        slot = m.shape[1] / float(n)
        for k, (a, c) in enumerate(b):
            if abs((a + c) / 2.0 - slot * (k + 0.5)) > 0.32 * slot or (c - a) > 1.15 * slot:
                ok = False
                break
    if ok:
        out = []
        for a, c in b:
            q = np.zeros_like(m); q[:, a:c] = m[:, a:c]; out.append(q)
        return out
    slot = m.shape[1] / float(n)
    for fd in (fdil, 3, 1, 0):
        l2, i2 = comps(m, fd)
        cg = group_comps(i2, n, 1)
        if cg is None:
            continue
        parts = [np.isin(l2, g) for g in cg]
        if even:
            wide = False
            for q in parts:
                xs = np.flatnonzero(q.any(axis=0))
                if xs[-1] - xs[0] > 1.3 * slot:
                    wide = True
            if wide:
                break
        return parts
    return valley_split(m, n)


def process_cells(name, sh, log, rgb, mask, cells):
    cells = [c for c in cells if mask[c[1]:c[3], c[0]:c[2]].sum() >= 20]
    vrows = cell_rows(cells)
    frames = {}
    vi = 0
    fdil = sh.get("dil", 6)
    for ri, row in enumerate(sh["rows"]):
        stack = row.get("stack", 1)
        vr = vrows[vi:vi + stack]
        vi += stack
        if row.get("skip"):
            continue
        groups = row["groups"]
        total = sum(n for _, n in groups)
        per = total // stack
        seq = []
        for cs in vr:
            # 칸 하나하나의 프레임 마스크(전체 좌표)
            def cmask(c):
                x0, y0, x1, y1, fm = c
                m = np.zeros_like(mask)
                m[y0:y1, x0:x1] = mask[y0:y1, x0:x1]
                return m
            if len(cs) == per:
                parts = [cmask(c) for c in cs]
            elif len(cs) == len(groups) and stack == 1:
                parts = []
                for c, (_, n) in zip(cs, groups):
                    cm = cmask(c)
                    ya, yb, xa, xb = c[1], c[3], c[0], c[2]
                    sp = split_region(cm[ya:yb, xa:xb], n, fdil, even=True)
                    if sp is None:
                        parts = None; break
                    for q in sp:
                        full = np.zeros_like(mask); full[ya:yb, xa:xb] = q; parts.append(full)
                if parts is None:
                    log.append(f"[{name}] 행{ri} 칸 내부 분할 실패"); break
            else:
                xa, xb = min(c[0] for c in cs), max(c[2] for c in cs)
                ya, yb = min(c[1] for c in cs), max(c[3] for c in cs)
                cm = np.zeros_like(mask)
                cm[ya:yb, xa:xb] = mask[ya:yb, xa:xb]
                sp = split_region(cm[ya:yb, xa:xb], per, fdil, even=True)
                if sp is None:
                    log.append(f"[{name}] 행{ri} 칸 {len(cs)}개, 분할 실패"); break
                parts = []
                for q in sp:
                    full = np.zeros_like(mask); full[ya:yb, xa:xb] = q; parts.append(full)
                if len(cs) != 1:
                    log.append(f"[{name}] 행{ri} 칸 {len(cs)}개 != {per}, 합쳐서 분할")
            for fm in parts:
                ys, xs = np.where(fm)
                if len(ys) == 0:
                    log.append(f"[{name}] 행{ri} 빈 프레임"); continue
                ya, yb, xa, xb = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
                seq.append(dict(x0=int(xa), x1=int(xb), y0=int(ya), y1=int(yb), mask=(fm[ya:yb, xa:xb], int(xa), int(ya))))
        if len(seq) != total:
            log.append(f"[{name}] 행{ri} 프레임 {len(seq)} != {total}")
            continue
        _assign(frames, row, sh, seq)
    if vi != len(vrows):
        log.append(f"[{name}] 칸 행 {len(vrows)}개 중 {vi}개 사용")
    return dict(rgb=rgb, alpha=mask, groups=frames, f=sh["f"], K=sh["K"], colors=sh.get("colors", 32))


def _assign(frames, row, sh, seq):
    if row.get("ids"):
        for nm, fr in zip(row["ids"], seq):
            frames[nm] = dict(boxes=[fr], names=[nm], pv=row.get("pv", sh["pv"]))
    else:
        k = 0
        for pre, n in row["groups"]:
            frames[pre] = dict(boxes=seq[k:k + n], names=[f"{pre}_{i}" for i in range(n)], pv=row.get("pv", sh["pv"]))
            k += n


def label_bands(panel):
    """왼쪽 라벨 패널들의 y 구간 목록(위에서 아래)."""
    lab, k = ndi.label(panel)
    out = []
    for i, sl in enumerate(ndi.find_objects(lab)):
        ys, xs = sl
        if xs.start < 80 and (lab[sl] == i + 1).sum() > 1500 and (xs.stop - xs.start) > 60:
            out.append((ys.start, ys.stop))
    out.sort()
    merged = []
    for a, b in out:
        if merged and a < merged[-1][1] - 2:
            merged[-1] = (merged[-1][0], max(b, merged[-1][1]))
        else:
            merged.append((a, b))
    return merged


def _attach_small(info, row_of):
    """큰 조각만 행을 정하고, 작은 조각은 가장 가까운 큰 조각의 행을 따른다."""
    areas = sorted(c["n"] for c in info.values())
    if not areas:
        return row_of
    ref = areas[int(len(areas) * 0.9)]
    big = [i for i, c in info.items() if c["n"] >= 0.12 * ref]
    for i, c in info.items():
        if i in big:
            continue
        j = min(big, key=lambda t: _bdist(c, info[t]))
        row_of[i] = row_of[j]
    return row_of


def rows_by_labels(info, bands):
    """라벨 사이 빈 공간의 가운데를 행 경계로 삼아 컴포넌트를 배정한다."""
    cuts = [(bands[k][1] + bands[k + 1][0]) / 2.0 for k in range(len(bands) - 1)]
    row_of = {i: int(np.searchsorted(cuts, c["cy"])) for i, c in info.items()}
    row_of = _attach_small(info, row_of)
    out = [[] for _ in bands]
    for i, r in row_of.items():
        out[r].append(i)
    return out


def process_order(name, sh, log, rgb, mask):
    """큰 조각을 (행, x) 순서로 정렬해 ids 순서대로 이름을 붙인다. 작은 조각은 가장 가까운 큰 조각에 붙는다."""
    lab, info = comps(mask, sh.get("odil", 2))
    big = [i for i, c in info.items() if c["n"] > sh.get("big", 150)]
    rowh = sh.get("rowh", 60)
    big.sort(key=lambda i: (round(info[i]["cy"] / rowh), info[i]["x0"]))
    ids = sh["ids"]
    if sh.get("anchors"):
        # 지정 좌표(x0, y0)에 가장 가까운 큰 조각을 그 ID로 쓴다
        big = [i for i, c in info.items() if c["n"] > sh.get("big", 150)]
        chosen = []
        for nm, (ax, ay) in sh["anchors"]:
            j = min(big, key=lambda t: (info[t]["x0"] - ax) ** 2 + (info[t]["y0"] - ay) ** 2)
            chosen.append(j)
        big = chosen
        ids = [nm for nm, _ in sh["anchors"]]
    if len(big) != len(ids):
        log.append(f"[{name}] 조각 {len(big)}개 != ID {len(ids)}개")
        return {}
    owner = {i: k for k, i in enumerate(big)}
    for i, c in info.items():
        if i not in owner:
            j = min(big, key=lambda t: _bdist(c, info[t]))
            if _bdist(c, info[j]) < 40 ** 2:
                owner[i] = owner[j]
    frames = {}
    groups = {}
    for k, nm in enumerate(ids):
        if nm is None:
            continue
        mem = [i for i, o in owner.items() if o == k]
        fm = np.isin(lab, mem)
        ys, xs = np.where(fm)
        ya, yb, xa, xb = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        fr = dict(x0=int(xa), x1=int(xb), y0=int(ya), y1=int(yb), mask=(fm[ya:yb, xa:xb], int(xa), int(ya)))
        g = nm.rsplit("_", 1)[0] if nm.rsplit("_", 1)[-1].isdigit() else nm
        groups.setdefault(g, []).append((nm, fr))
    for g, lst in groups.items():
        frames[g] = dict(boxes=[f for _, f in lst], names=[n for n, _ in lst], pv=sh["pv"])
    return dict(rgb=rgb, alpha=mask, groups=frames, f=sh["f"], K=sh["K"], colors=sh.get("colors", 32))


def process(name, sh, log):
    path = find_file(sh["file"])
    rgb, alpha, lines, panel = S.load_keyed(path)
    if sh.get("despill"):
        # 반투명 빛이 마젠타 배경과 섞여 분홍이 된 픽셀: 빨강·파랑이 초록보다 둘 다 크게 높으면 파랑을 초록까지 내린다(→ 금빛·주황)
        c = rgb.astype(int)
        pink = (c[:, :, 0] > c[:, :, 1] + 30) & (c[:, :, 2] > c[:, :, 1] + 30)
        if sh["despill"] == "gold":
            # 금빛 시트(성전사, 엘프): 초록도 빨강 가까이 올려 노란 금빛으로
            c[:, :, 1] = np.where(pink, np.maximum(c[:, :, 1], (c[:, :, 0] * 0.82).astype(int)), c[:, :, 1])
        c[:, :, 2] = np.where(pink, np.minimum(c[:, :, 2], c[:, :, 1] // 2 + 60), c[:, :, 2])
        rgb = c.astype(rgb.dtype)
    raw_panel = panel
    panel = panel_chrome(panel, rgb)
    h, w = alpha.shape
    x0 = left_x0(raw_panel) if sh["labels"] else 0
    holes = drop_text_holes(panel) if sh["labels"] else np.zeros_like(panel)
    mask = alpha & ~lines & ~panel & ~holes
    mask[:, :x0] = False
    # 표 격자선: 150px 이상 곧은 선이면서 두께 6px 이하
    L = sh.get("grid_len", 150)
    for st in () if sh.get("cells") else (np.ones((1, L), bool), np.ones((L, 1), bool)):
        ln = ndi.binary_opening(mask, structure=st)
        if ln.any():
            thick = ndi.binary_opening(ln, structure=np.ones((7, 7), bool))
            mask &= ~ndi.binary_dilation(ln & ~thick, iterations=1)
    mask = S.denoise(mask, sh.get("min_area", 6))
    if sh.get("raw_mask"):
        # 작은 네모 반짝이가 패널 테두리로 오인되어 지워지는 시트: 배경 키만 쓴다
        mask = S.denoise(alpha, sh.get("min_area", 6))
    if sh.get("even") and sh.get("ycuts"):
        # 줄 경계를 넘는 효과(위아래 줄이 닿은 시트)는 경계에서 잘라 각 줄에 나눈다
        for c in sh["ycuts"]:
            mask[c, :] = False
    if sh.get("order"):
        if sh.get("raw"):
            mask = S.denoise(alpha, sh.get("min_area", 6))
        return process_order(name, sh, log, rgb, mask)
    if sh.get("cells"):
        cells = find_cells(alpha, rgb)
        if cells:
            return process_cells(name, sh, log, rgb, mask, cells)
        log.append(f"[{name}] 칸을 찾지 못해 일반 분할")
    rows_spec = sh["rows"]
    R = sum(r.get("stack", 1) for r in rows_spec)
    rg = None
    if sh.get("ycuts"):
        lab, info = comps(mask, 0)
        cuts = sh["ycuts"]
        row_of = {i: int(np.searchsorted(cuts, c["cy"])) for i, c in info.items()}
        row_of = _attach_small(info, row_of)
        rg = [[] for _ in range(len(cuts) + 1)]
        for i, r in row_of.items():
            rg[r].append(i)
    elif sh["labels"]:
        lb = label_bands(raw_panel)
        # 먼저 빈 줄(투영)로 정확히 나뉘면 그대로 쓴다
        Rtot = sum(r.get("stack", 1) for r in rows_spec)
        pb = S.split_n(mask, 1, Rtot, min_len=6, hi=60)
        exact = pb is not None and len(S.bands(mask, 1, min(b2[0] - a2[1] for a2, b2 in zip(pb[:-1], pb[1:])) if len(pb) > 1 else 1, 6)) == Rtot
        if exact:
            lab, info = comps(mask, 0)
            row_of = {}
            for i, c in info.items():
                row_of[i] = min(range(len(pb)), key=lambda k: 0 if pb[k][0] <= c["cy"] < pb[k][1] else min(abs(c["cy"] - pb[k][0]), abs(c["cy"] - pb[k][1])))
            rg = [[] for _ in pb]
            for i, r in row_of.items():
                rg[r].append(i)
            if not all(rg):
                rg = None
            lb = []
        if rg is None and len(lb) == len(rows_spec):
            lab, info = comps(mask, 0)
            byl = rows_by_labels(info, lb)
            rg = []
            for ri, row in enumerate(rows_spec):
                st = row.get("stack", 1)
                if st == 1:
                    rg.append(byl[ri])
                else:
                    sub = {i: info[i] for i in byl[ri]}
                    parts = group_comps(sub, st, 0)
                    if parts is None:
                        rg = None
                        break
                    rg.extend(parts)
        elif rg is None:
            log.append(f"[{name}] 왼쪽 라벨 {len(lb)}개 != 행 {len(rows_spec)}")
    for rd in ((sh.get("rdil", 7), 4, 2, 0) if rg is None else ()):
        lab, info = comps(mask, rd)
        rg = group_comps(info, R, 0)
        if rg is not None:
            break
    if rg is None:
        log.append(f"[{name}] 행 {R}개로 나누지 못함")
        return {}
    fdil = sh.get("dil", 6)
    frames = {}
    ptr = 0
    for ri, row in enumerate(rows_spec):
        stack = row.get("stack", 1)
        clusters = rg[ptr:ptr + stack]
        ptr += stack
        if row.get("skip"):
            continue
        total = sum(n for _, n in row["groups"])
        per = total // stack
        seq = []
        for ci, cl in enumerate(clusters):
            rm = np.isin(lab, cl)
            if sh.get("even") and sh.get("ycuts"):
                # 줄 높이 띠 안의 마스크 전부(작은 반짝이 조각도 버리지 않는다)
                bnds = [0] + list(sh["ycuts"]) + [mask.shape[0]]
                k0 = ptr - stack + ci
                rm = np.zeros_like(mask)
                rm[bnds[k0]:bnds[k0 + 1]] = mask[bnds[k0]:bnds[k0 + 1]]
            ys, xs = np.where(rm)
            ya, yb, xa, xb = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
            sub = rm[ya:yb, xa:xb]
            cg = None
            if sh.get("even"):
                # 줄 내용 폭을 per칸으로 나누되, 고른 위치 근처(±35%)에서 가장 빈 세로줄을 경계로 삼는다
                # (붙은 이펙트가 옆 칸과 이어져도 나뉜다). 칸 안의 작은 점(가장 큰 덩어리의 2% 미만)은 버린다
                W = sub.shape[1]
                cw = W / per
                proj = sub.sum(0)
                bnd = [0]
                for j in range(1, per):
                    c = j * cw
                    lo, hi = int(max(bnd[-1] + 1, c - 0.35 * cw)), int(min(W - 1, c + 0.35 * cw))
                    seg = proj[lo:hi + 1]
                    cand = np.where(seg == seg.min())[0] + lo
                    bnd.append(int(cand[np.argmin(np.abs(cand - c))]))
                bnd.append(W)
                if sh.get("xcuts"):
                    # 줄마다 정해 준 세로 경계(원본 x). 큰 무기가 옆 칸에 겹치는 시트
                    bnd = [0] + [min(W, max(0, x - xa)) for x in sh["xcuts"][k0]] + [W]
                fms = []
                for j in range(per):
                    fm = sub.copy()
                    fm[:, :bnd[j]] = False
                    fm[:, bnd[j + 1]:] = False
                    l3, n3 = ndi.label(fm, structure=np.ones((3, 3)))
                    if n3:
                        areas = ndi.sum(fm, l3, range(1, n3 + 1))
                        keep = [i + 1 for i, a in enumerate(areas) if a >= max(4, 0.02 * areas.max())]
                        fm = np.isin(l3, keep)
                    if fm.any():
                        fms.append(fm)
                for fm in fms:
                    fy, fx = np.where(fm)
                    seq.append(dict(x0=xa + int(fx.min()), x1=xa + int(fx.max()) + 1,
                                    y0=ya + int(fy.min()), y1=ya + int(fy.max()) + 1,
                                    mask=(fm, xa, ya)))
                continue
            for fd in (fdil, 3, 1, 0):
                l2, i2 = comps(sub, fd)
                cg = group_comps(i2, per, 1)
                if cg is not None:
                    break
            if cg is None:
                vm = valley_split(sub, per)
                log.append(f"[{name}] 행{ri} 열 {per}개: 컴포넌트 {len(i2)}개라 골짜기 분할 사용")
                if vm is None:
                    break
                fms = vm
            else:
                fms = [np.isin(l2, g) for g in cg]
            for fm in fms:
                fy, fx = np.where(fm)
                seq.append(dict(x0=xa + int(fx.min()), x1=xa + int(fx.max()) + 1,
                                y0=ya + int(fy.min()), y1=ya + int(fy.max()) + 1,
                                mask=(fm, xa, ya)))
        if len(seq) != total:
            log.append(f"[{name}] 행{ri} 프레임 {len(seq)} != {total}")
            continue
        if row.get("ids"):
            for nm, fr in zip(row["ids"], seq):
                frames[nm] = dict(boxes=[fr], names=[nm], pv=row.get("pv", sh["pv"]))
        else:
            k = 0
            for pre, n in row["groups"]:
                frames[pre] = dict(boxes=seq[k:k + n], names=[f"{pre}_{i}" for i in range(n)],
                                   pv=row.get("pv", sh["pv"]))
                k += n
    return dict(rgb=rgb, alpha=mask, groups=frames, f=sh["f"], K=sh["K"], colors=sh.get("colors", 32))


def fill_rgb(rgb, alpha):
    """투명 픽셀의 색을 가장 가까운 불투명 픽셀 색으로 채워 축소 때 마젠타가 번지지 않게 한다."""
    if alpha.all() or not alpha.any():
        return rgb
    idx = ndi.distance_transform_edt(~alpha, return_distances=False, return_indices=True)
    return rgb[idx[0], idx[1]]


def shrink(rgb, alpha, f):
    h, w = alpha.shape
    ow, oh = max(1, int(round(w / f))), max(1, int(round(h / f)))
    rgbf = fill_rgb(rgb, alpha)
    c = Image.fromarray(rgbf).resize((ow, oh), Image.LANCZOS)
    a = Image.fromarray((alpha * 255).astype(np.uint8)).resize((ow, oh), Image.BOX)
    arr = np.array(a) >= 128
    out = np.dstack([np.array(c), (arr * 255).astype(np.uint8)])
    return out


def render_groups(sheet):
    """그룹마다 공통 크롭(앵커 정렬) 후 축소하고, 시트 단위 팔레트로 줄인다."""
    out = {}
    f = sheet["f"]
    rgb, alpha = sheet["rgb"], sheet["alpha"]
    for gname, g in sheet["groups"].items():
        boxes = g["boxes"]
        W = max(b["x1"] - b["x0"] for b in boxes)
        Y0 = min(b["y0"] for b in boxes)
        Y1 = max(b["y1"] for b in boxes)
        for nm, b in zip(g["names"], boxes):
            cx = (b["x0"] + b["x1"]) / 2.0
            x0 = int(round(cx - W / 2.0))
            fm, mx, my = b["mask"]
            crop_rgb = np.zeros((Y1 - Y0, W, 3), np.uint8)
            crop_a = np.zeros((Y1 - Y0, W), bool)
            # 프레임 마스크만 복사
            ys, xs = np.where(fm)
            gy, gx = ys + my, xs + mx
            ok = (gy >= Y0) & (gy < Y1) & (gx - x0 >= 0) & (gx - x0 < W)
            gy, gx = gy[ok], gx[ok]
            crop_rgb[gy - Y0, gx - x0] = rgb[gy, gx]
            crop_a[gy - Y0, gx - x0] = True
            out[nm] = dict(img=shrink(crop_rgb, crop_a, f), pv=g["pv"])
    imgs = [v["img"] for v in out.values()]
    if imgs and sheet["colors"]:
        opaque = np.concatenate([im[im[..., 3] > 0][:, :3] for im in imgs if (im[..., 3] > 0).any()])
        side = int(np.ceil(np.sqrt(len(opaque))))
        mos = np.zeros((side * side, 3), np.uint8)
        mos[:len(opaque)] = opaque
        mos[len(opaque):] = opaque[0]
        pal = Image.fromarray(mos.reshape(side, side, 3)).quantize(colors=sheet["colors"], method=Image.MEDIANCUT, dither=Image.NONE)
        for v in out.values():
            im = v["img"]
            q = Image.fromarray(im[..., :3]).quantize(palette=pal, dither=Image.NONE).convert("RGB")
            arr = np.array(q)
            v["img"] = np.dstack([arr, im[..., 3]])
            v["img"][im[..., 3] == 0, :3] = 0
    return out


def contact(frames, path, bg=(34, 30, 44)):
    if not frames:
        return
    items = list(frames.items())
    cw = max(v["img"].shape[1] for _, v in items) + 6
    ch = max(v["img"].shape[0] for _, v in items) + 6
    cols = max(1, min(14, 1600 // cw))
    rows = (len(items) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * cw, rows * ch), bg)
    for i, (nm, v) in enumerate(items):
        im = Image.fromarray(v["img"])
        sheet.paste(im, ((i % cols) * cw + 3, (i // cols) * ch + 3), im)
    s = 2 if sheet.width * 2 <= 1800 else 1
    sheet = sheet.resize((sheet.width * s, sheet.height * s), Image.NEAREST)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    sheet.save(path)


# ---- v4 기술 연출 (docs/atlas/55~59, art/generate_v2 46~59). 칸이 고른 시트라 줄은 같은 높이로 나누고(ycuts),
# 줄 안은 even=True(가장 빈 세로줄에서 자름), 큰 효과 안 곧은 선이 지워지지 않게 grid_len=2000
def _eq(file, n):
    """줄 경계: 거의 빈 가로줄 묶음(틈) 중 넓은 것 n-1개의 가운데. 틈이 모자라면 n등분 근처에서 가장 빈 줄"""
    try:
        a = np.asarray(Image.open(find_file(file)).convert("RGB")).astype(int)
    except FileNotFoundError:
        return [1536 * i // n for i in range(1, n)]
    fg = ~((a[:, :, 0] > 170) & (a[:, :, 1] < 100) & (a[:, :, 2] > 170))
    proj = fg.sum(1)
    h = len(proj)
    rh = h / n
    for frac in (0.004, 0.01, 0.02, 0.04):
        empty = proj <= max(2, proj.max() * frac)
        lab, k = ndi.label(empty)
        gaps = []
        for sl in ndi.find_objects(lab):
            a0, a1 = sl[0].start, sl[0].stop
            if a0 == 0 or a1 == h:
                continue
            gaps.append((a1 - a0, (a0 + a1) // 2))
        gaps.sort(reverse=True)
        cuts = []
        for w, c in gaps:
            if all(abs(c - d) > 0.45 * rh for d in cuts):
                cuts.append(c)
            if len(cuts) == n - 1:
                return sorted(cuts)
    cuts = []
    for i in range(1, n):
        c = i * rh
        lo, hi = int(max((cuts[-1] + 1) if cuts else 0, c - 0.35 * rh)), int(min(h - 1, c + 0.35 * rh))
        seg = proj[lo:hi + 1]
        cand = np.where(seg == seg.min())[0] + lo
        cuts.append(int(cand[np.argmin(np.abs(cand - c))]))
    return cuts


def _fx(file, rows, f, pv="c", cuts=None, colors=48, min_area=6, raw_mask=False):
    return dict(file=file, ycuts=cuts or _eq(file, len(rows)), even=True, grid_len=2000, f=f, K=0.54, min_area=min_area, raw_mask=raw_mask,
                labels=False, pv=pv, colors=colors, rows=[R((i, n)) for i, n in rows])


SHEETS["status_fx"] = _fx("상태 이상 효과 시트", [("st_stun", 6)] + [(f"st_{k}", 4) for k in
                          ("freeze", "burn", "poison", "bleed", "slow", "root", "fear", "curse", "break")], 3)
SHEETS["move_fx"] = _fx("이동 타격 효과 시트", [("mv_blink_out", 5), ("mv_blink_in", 5), ("mv_speed", 4), ("mv_dash", 5),
                        ("mv_roll", 4), ("hx_pierce_trail", 4), ("hx_pierce_exit", 5), ("hx_knock", 5), ("hx_rift", 6)], 3.5,
                        min_area=1, raw_mask=True)
SHEETS["auras"] = _fx("주인공 오라 시트", [(f"au_{k}", 6) for k in
                      ("rage", "berserk", "heal", "shield", "power", "mana", "wind", "lich", "curse", "reflect")], 3.5)
SX = {"warrior": ("전사", 6, ["hook", "rift", "parry", "slam", "bloodlust", "combo", "berserk", "execute", "banner"], "worldbreak"),
      "mage": ("마법사", 6, ["firewall", "manashield", "iceslide", "chain", "pillar", "missile", "blizzard", "overload", "gravity"], "starfall"),
      "elf": ("엘프", 5, ["windwalk", "bombtrap", "shadowroll", "arrowrain", "poisonarrow", "bigarrow", "wolfking", "hawkeye", "grove"], "skyhunt"),
      "paladin": ("성전사", 5, ["holydash", "lightchain", "hammerthrow", "judgment", "reflect", "purge", "guardian", "sanctum", "martyr"], "descent"),
      "necromancer": ("네크로맨서", 6, ["corpseboom", "bonewall", "corpsestep", "bonevolley", "drain", "curse", "scythe", "lich", "deadgate"], "deathlord")}
for _c, (_kn, _n, _ids, _u) in SX.items():
    SHEETS[f"sx_{_c}"] = _fx(f"{_kn} 새 기술 효과", [(f"sx_{i}", _n) for i in _ids] + [(f"ux_{_u}", _n)], 3.5)
# 58_hero_cast.md: 2026-12-14 다시 받은 시트(1536x1024)는 4줄이 같은 간격이라 줄 경계 None(같은 간격).
# 첫 시트에서 잰 값: 전사 [266, 490, 773], 마법사 [260, 481, 764], 엘프 [268, 478, 768], 성전사 [289, 495, 768], 네크로맨서 [292, 486, 769]
POSE = {"warrior": ("전사", "hero", None), "mage": ("마법사", "hero_mage", None),
        "elf": ("엘프", "hero_elf", None), "paladin": ("성전사", "hero_paladin", None),
        "necromancer": ("네크로맨서", "hero_necromancer", None)}
for _c, (_kn, _h, _cuts) in POSE.items():
    SHEETS[f"pose_{_c}"] = _fx(f"{_kn} 기술 자세", [(f"{_h}_cast", 4), (f"{_h}_dash", 3), (f"{_h}_power", 4), (f"{_h}_guard", 2)],
                               4.5, pv="b", cuts=_cuts, colors=40)
# 65_hero_skill_poses.md: 기술 고유 동작 6줄 × 4칸 (줄 경계는 같은 간격, 받은 뒤 확인)
MOVES = {"warrior": ["lunge", "throw", "chop", "parry", "combo", "roar"], "mage": ["blink", "slam", "barrier", "point", "zap", "sky"],
         "elf": ["flip", "wind", "plant", "aim", "volley", "call"], "paladin": ["slam", "throw", "taunt", "sky", "barrier", "pray"],
         "necromancer": ["raise", "sweep", "drain", "hurl", "curse", "roar"]}
for _c, _mv in MOVES.items():
    _kn, _h = POSE[_c][0], POSE[_c][1]
    SHEETS[f"move_{_c}"] = _fx(f"{_kn} 기술 동작", [(f"{_h}_{m}", 4) for m in _mv], 4.5, pv="b", colors=40)
    if _c == "warrior":
        # 받은 시트에 검은 칸 선이 있어 칸 상자로 자른다(2026-12-14 다시 받은 시트: 전사만)
        SHEETS[f"move_{_c}"].update(cells=True)
        del SHEETS[f"move_{_c}"]["ycuts"]
# 66_skill_ult_fx3.md (2026-12-16 v3): 궁극기 5단계, 기술 공용 층, 수호 칼날, 해골 기술, 마법사 회오리 다시 그림
UFX = {"warrior": ("전사", "quake"), "mage": ("마법사", "meteor"), "elf": ("엘프", "storm"),
       "paladin": ("성전사", "divine"), "necromancer": ("네크로맨서", "legion")}
for _c, (_kn, _u) in UFX.items():
    SHEETS[f"ufx_{_u}"] = _fx(f"궁극기 연출 {_kn}", [(f"ufx_{_u}_{k}", 6) for k in ("charge", "burst", "wave", "tick", "linger")], 3.5)
    SHEETS[f"skl_{_c}"] = _fx(f"기술 공용 층 {_kn}", [(f"skl_{_c}_{k}", 6) for k in ("cast", "impact", "wave", "debris", "trail", "linger")], 3.5)
    if _c in ("warrior", "paladin"):
        # 받은 시트에 검은 칸 선이 있다
        SHEETS[f"skl_{_c}"].update(cells=True)
        del SHEETS[f"skl_{_c}"]["ycuts"]
for _k in ("ufx_divine", "skl_paladin", "ufx_quake", "skl_warrior", "ufx_meteor", "ufx_storm", "skl_elf"):
    SHEETS[_k]["despill"] = "gold" if _k in ("ufx_divine", "skl_paladin", "ufx_storm", "skl_elf") else True
SHEETS["guard_ui"] = _fx("수호 칼날 시트", [("icon_guard", 2), ("fx_guard_summon", 6), ("fx_guard_end", 6)], 3.5)
SHEETS["guard_ui"]["rows"][0] = R(ids=["icon_guard_blade", "icon_guard_orb"], groups=[("x", 2)])
SHEETS["skel_skill_fx"] = _fx("해골 기술 이펙트", [("skx_bone_proj", 4), ("skx_bone_hit", 5), ("skx_spin", 6), ("skx_howl", 6), ("skx_burst", 7)], 3.5)
SHEETS["move_mage_sky"] = _fx("마법사 회오리 동작", [("hero_mage_sky", 4)], 4.5, pv="b", colors=40, cuts=[])
# 새 시트의 마법사가 옛 동작 시트보다 1.17배 크게 그려져 같은 화면 크기가 되게 K를 줄인다(ws = K × f는 옛 시트와 같게)
SHEETS["move_mage_sky"].update(f=5.27, K=0.46)
# 회오리 칸은 move_mage_sky가 맡는다(옛 시트의 깨진 칸은 다른 이름으로)
if True:
    SHEETS["move_mage"]["rows"][-1] = R(("hero_mage_skyold", 4))

# 59_skill_icons2.md
SHEETS["skill_icons2"] = dict(file="새 기술 아이콘", ycuts=_eq("새 기술 아이콘", 6), even=True, grid_len=2000, min_area=40, f=2.6, K=0.54,
                              labels=False, pv="c", colors=64, rows=[
                                  R(ids=[f"skill_icon_{i}" for i in v[2]], groups=[("x", 9)]) for v in SX.values()] + [
                                  R(ids=[f"ult_icon_{v[3]}" for v in SX.values()], groups=[("x", 5)])])


def main():
    keys = sys.argv[1:] or list(SHEETS)
    meta = {}
    meta_path = os.path.join(OUT, "meta.json")
    if os.path.exists(meta_path):
        meta = json.load(open(meta_path))
    log = []
    explicit = bool(sys.argv[1:])
    for key in keys:
        sh = SHEETS[key]
        try:
            find_file(sh["file"])
        except FileNotFoundError:
            if explicit:
                raise SystemExit(f"{key}: img/ 에 '{sh['file']}' 가 들어간 파일이 없습니다")
            continue
        res = process(key, sh, log)
        if not res or not res["groups"]:
            continue
        frames = render_groups(res)
        d = os.path.join(OUT, key)
        os.makedirs(d, exist_ok=True)
        for old in glob.glob(os.path.join(d, "*.png")):
            os.remove(old)
        for nm, v in frames.items():
            Image.fromarray(v["img"]).save(os.path.join(d, nm + ".png"))
            meta[nm] = dict(sheet=key, ws=round(res["K"] * res["f"], 4), pv=v["pv"],
                            w=int(v["img"].shape[1]), h=int(v["img"].shape[0]))
        contact(frames, os.path.join(OUT, "_contact", key + ".png"))
        print(f"{key}: {len(frames)}장", sorted({(v['img'].shape[1], v['img'].shape[0]) for v in frames.values()})[:4])
    json.dump(meta, open(meta_path, "w"), ensure_ascii=False, indent=1)
    for line in log:
        print("!!", line)


if __name__ == "__main__":
    main()
