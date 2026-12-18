#!/usr/bin/env python3
"""docs/atlas 정의서에서 이미지 생성 작업 파일을 만든다.

사용: python3 tools/make_gen_tasks.py
결과: art/generate/README.md (작업 목록, 진행 상태) + art/generate/NN_*.md (작업 하나 = 이미지 한 장)

- 각 작업 파일에는 공통 블록({STYLE}, {MOTION}, {FX_STYLE}, {HERO_*})을 모두 풀어 넣은 완성 프롬프트가 들어간다.
- 정의서를 고친 뒤 다시 실행하면 작업 파일도 갱신된다. 진행 상태는 결과 파일이 있는지로 판정한다.
"""
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(ROOT, "docs", "atlas")
OUT = os.path.join(ROOT, "art", "generate")

KNIGHT = "img/픽셀 기사 애니메이션 스프라이트 시트.png"
HERO_MATCH = ("match the exact art style, scale, outline thickness and chibi proportions of the attached reference knight sheet, "
              "same cell size and same row layout")

# (번호, 슬러그, 정의서, 정의서 안 프롬프트 순번, 저장 파일, 첨부할 기준 이미지, extract 시트 키, 메모)
# 순서 = 생성 우선순위 (00_INDEX.md "24~35 추가분")
TASKS = [
    ("01", "hero_mage", "24_hero_mage.md", 0, "img/픽셀 마법사 애니메이션 스프라이트 시트.png", [KNIGHT], "hero_mage",
     "지금 고를 수 있는 직업. 넣으면 바로 게임에 보인다"),
    ("02", "hero_elf", "25_hero_elf.md", 0, "img/픽셀 엘프 애니메이션 스프라이트 시트.png", [KNIGHT], "hero_elf",
     "지금 고를 수 있는 직업"),
    ("03", "portraits", "35_ui_classes.md", 0, "img/직업 초상화.png",
     [KNIGHT, "img/픽셀 마법사 애니메이션 스프라이트 시트.png (01번 결과)", "img/픽셀 엘프 애니메이션 스프라이트 시트.png (02번 결과)"],
     "portraits", "성전사, 네크로맨서는 26·27 정의서의 디자인 고정 사항을 따른다"),
    ("04", "ui_class", "35_ui_classes.md", 1, "img/직업 UI 키트.png", ["img/픽셀 아트 판타지 게임 UI 스프라이트 시트.png"], "ui_class",
     "배치 순서가 ID 순서와 같아야 한다(35번 4장)"),
    ("05", "icons_class", "35_ui_classes.md", 2, "img/직업 무기 아이콘.png", ["img/마젠타 배경 픽셀 무기 아이콘 스프라이트 시트.png"],
     "icons_class", ""),
    ("06", "cls_warrior_axe", "28_class_warrior.md", 0, "img/전사 도끼 스프라이트 시트.png",
     ["img/픽셀 아트 회전 검과 불꽃 잔상 스프라이트 시트.png"], "cls_warrior_axe", ""),
    ("07", "cls_warrior_fx", "28_class_warrior.md", 1, "img/전사 기술 이펙트 시트.png", ["img/보스 스킬 이펙트 픽셀 시트.png"],
     "cls_warrior_fx", ""),
    ("08", "cls_mage_proj", "29_class_mage.md", 0, "img/마법사 투사체 시트.png", ["img/레트로 픽셀 투사체 스프라이트 시트.png"],
     "cls_mage_proj", "적 화염탄과 구분되게(29번 7장)"),
    ("09", "cls_mage_fx", "29_class_mage.md", 1, "img/마법사 착탄 반응 시트.png", ["img/마젠타 픽셀 폭발 이펙트 스프라이트 시트.png"],
     "cls_mage_fx", ""),
    ("10", "cls_mage_meteor", "29_class_mage.md", 2, "img/메테오 시트.png", ["img/마젠타 픽셀 폭발 이펙트 스프라이트 시트.png"],
     "cls_mage_meteor", ""),
    ("11", "cls_elf", "30_class_elf.md", 0, "img/엘프 기술 스프라이트 시트.png",
     ["img/마젠타 배경 몬스터 픽셀 아트 시트.png (적 늑대와 구분 확인용)"], "cls_elf", ""),
    ("12", "cls_elf_focus", "30_class_elf.md", 1, "img/엘프 집중 이펙트 시트.png", ["img/마젠타 배경의 화살 스프라이트 시트.png"],
     "cls_elf_focus", ""),
    ("13", "spirits", "33_spirits.md", 0, "img/정령 요정 스프라이트 시트.png", [KNIGHT + " (크기 비교용)"], "spirits",
     "넣으면 바로 게임에 보인다"),
    ("14", "spirit_fx", "33_spirits.md", 1, "img/정령 공격 이펙트 시트.png", ["img/정령 요정 스프라이트 시트.png (13번 결과)"],
     "spirit_fx", ""),
    ("15", "spirit_icons", "33_spirits.md", 2, "img/정령 아이콘.png", ["img/정령 요정 스프라이트 시트.png (13번 결과)"], "spirit_icons", ""),
    ("16", "equip_mythic", "34_equip_mythic.md", 0, "img/신화 장비 아이콘.png", ["img/픽셀 아트 장비 아이콘 아틀라스 (1).png"],
     "equip_mythic", "넣으면 바로 게임에 보인다"),
    ("17", "hero_paladin", "26_hero_paladin.md", 0, "img/픽셀 성전사 애니메이션 스프라이트 시트.png", [KNIGHT], "hero_paladin",
     "직업 구현과 함께 쓰인다"),
    ("18", "hero_necromancer", "27_hero_necromancer.md", 0, "img/픽셀 네크로맨서 애니메이션 스프라이트 시트.png", [KNIGHT],
     "hero_necromancer", "직업 구현과 함께 쓰인다"),
    ("19", "cls_paladin_hammer", "31_class_paladin.md", 0, "img/성전사 망치 스프라이트 시트.png",
     ["img/픽셀 아트 회전 검과 불꽃 잔상 스프라이트 시트.png"], "cls_paladin_hammer", ""),
    ("20", "cls_paladin_fx", "31_class_paladin.md", 1, "img/성전사 신성 이펙트 시트.png", ["img/픽셀 효과 스프라이트 아틀라스.png"],
     "cls_paladin_fx", ""),
    ("21", "cls_necro", "32_class_necromancer.md", 0, "img/네크로맨서 해골 스프라이트 시트.png",
     ["img/마젠타 배경의 적 몬스터 스프라이트 시트.png (적 해골과 구분 확인용)"], "cls_necro", ""),
    ("22", "cls_necro_fx", "32_class_necromancer.md", 1, "img/네크로맨서 이펙트 시트.png", ["img/마젠타 픽셀 폭발 이펙트 스프라이트 시트.png"],
     "cls_necro_fx", ""),
    ("23", "app_icon", "36_store_title.md", 0, "godot/assets/store/icon_1024.png", [KNIGHT], "",
     "아틀라스에 넣지 않는다. 연결은 36번 4장"),
    ("24", "icon_fg", "36_store_title.md", 1, "godot/assets/store/icon_fg_432.png", ["godot/assets/store/icon_1024.png (23번 결과)"], "", ""),
    ("25", "icon_bg", "36_store_title.md", 2, "godot/assets/store/icon_bg_432.png", [], "", ""),
    ("26", "splash", "36_store_title.md", 3, "godot/assets/store/splash.png", [], "",
     "배경만 생성한 뒤 28번 로고를 가운데에 합성해서 저장"),
    ("27", "title_bg", "36_store_title.md", 4, "godot/assets/title_bg.png", [KNIGHT], "", "넣으면 메인 화면에 바로 보인다"),
    ("28", "title_logo", "36_store_title.md", 5, "art/store_src/title_logo.png", [], "",
     "게임 이름이 '던전 챔피언(DUNGEON CHAMPION)'으로 바뀌어 다시 만든다. 넣은 뒤 prepare_store.py로 타이틀, 스플래시에 합성"),
    ("29", "feature", "36_store_title.md", 6, "godot/assets/store/feature_1024x500.png", [KNIGHT], "", "스토어 등록용"),
    ("30", "skill_icons", "37_skill_icons.md", 0, "img/직업 기술 아이콘.png", ["img/직업 UI 키트.png (궁극기 아이콘 줄)"], "skill_icons",
     "Q, E, R 기술 버튼. 넣으면 바로 게임에 보인다"),
]

# v2 (플레이 피드백 반영 후 추가분) → art/generate_v2/. 순서 = 생성 우선순위
OUT_V2 = os.path.join(ROOT, "art", "generate_v2")
SPIRIT_REF = "img/정령 요정 스프라이트 시트.png"
FXREF = "img/픽셀 효과 스프라이트 아틀라스.png (그림체 기준)"
BOSS_REF = "img/보스 버처 픽셀 아트 스프라이트 시트.png (크기, 외곽선 기준)"
TASKS_V2 = [
    ("01", "boss_spider_queen", "41_bosses_v2.md", 0, "img/보스 거미 여왕.png", [BOSS_REF], "boss_spider_queen", "3스테이지 보스. 넣으면 임시(색 입힌 도살자) 대신 바로 보인다"),
    ("02", "boss_frost_lich", "41_bosses_v2.md", 1, "img/보스 서리 리치.png", [BOSS_REF], "boss_frost_lich", "4스테이지 보스"),
    ("03", "boss_flame_golem", "41_bosses_v2.md", 2, "img/보스 화염 골렘.png", [BOSS_REF], "boss_flame_golem", "5스테이지 보스"),
    ("04", "relics", "39_relics.md", 0, "img/회전 유물 시트.png", ["img/픽셀 아트 회전 검과 불꽃 잔상 스프라이트 시트.png"], "relics",
     "직업마다 다른 회전 유물 15종 + 줍기 상자"),
    ("05", "skill_bash", "43_misc_v2.md", 0, "img/방패 돌진 아이콘.png", ["img/직업 기술 아이콘.png"], "skill_bash", "전사 Q 기술 아이콘"),
    ("06", "spirit_portraits", "40_spirit_portraits.md", 0, "img/정령 초상화.png", [SPIRIT_REF, "img/직업 초상화.png"], "spirit_portraits",
     "정령 만남 대화 창"),
    ("07", "witem_warrior", "38_weapon_items.md", 0, "img/무기 아이템 전사.png", ["img/직업 무기 아이콘.png"], "witem_warrior", "무기고, 무기 획득"),
    ("08", "witem_mage", "38_weapon_items.md", 1, "img/무기 아이템 마법사.png", ["img/무기 아이템 전사.png (07번 결과)"], "witem_mage", ""),
    ("09", "witem_elf", "38_weapon_items.md", 2, "img/무기 아이템 엘프.png", ["img/무기 아이템 전사.png (07번 결과)"], "witem_elf", ""),
    ("10", "witem_paladin", "38_weapon_items.md", 3, "img/무기 아이템 성전사.png", ["img/무기 아이템 전사.png (07번 결과)"], "witem_paladin", ""),
    ("11", "witem_necromancer", "38_weapon_items.md", 4, "img/무기 아이템 네크로맨서.png", ["img/무기 아이템 전사.png (07번 결과)"], "witem_necromancer", ""),
    ("12", "spirit_form2", "44_spirit_forms.md", 0, "img/정령 성장 모습.png", [SPIRIT_REF], "spirit_forms2", "정령 Lv3~4 모습"),
    ("13", "spirit_form3", "44_spirit_forms.md", 1, "img/정령 각성 모습.png", [SPIRIT_REF, "img/정령 성장 모습.png (12번 결과)"], "spirit_forms3",
     "정령 Lv5 각성 모습"),
] + [
    ("%02d" % (14 + k), "floor_stage%d" % (k + 1), "42_stage_floors.md", k, "godot/assets/floors/stage_%d.png" % (k + 1), ["godot/assets/floor.png"], "",
     ["버려진 지하묘지", "피의 도살장", "독거미 늪", "얼어붙은 성채", "용암 협곡", "마왕의 옥좌"][k] + " 바닥 타일(128×128)")
    for k in range(6)
] + [
    ("20", "witem2_warrior", "45_weapon_items2.md", 0, "img/무기 아이템2 전사.png", ["img/무기 아이템 전사.png"], "witem2_warrior", "새 무기 종류 아이콘 11개"),
    ("21", "witem2_mage", "45_weapon_items2.md", 1, "img/무기 아이템2 마법사.png", ["img/무기 아이템 마법사.png"], "witem2_mage", "새 무기 종류 아이콘 11개"),
    ("22", "witem2_elf", "45_weapon_items2.md", 2, "img/무기 아이템2 엘프.png", ["img/무기 아이템 엘프.png"], "witem2_elf", "새 무기 종류 아이콘 11개"),
    ("23", "witem2_paladin", "45_weapon_items2.md", 3, "img/무기 아이템2 성전사.png", ["img/무기 아이템 성전사.png"], "witem2_paladin", "새 무기 종류 아이콘 11개"),
    ("24", "witem2_necromancer", "45_weapon_items2.md", 4, "img/무기 아이템2 네크로맨서.png", ["img/무기 아이템 네크로맨서.png"], "witem2_necromancer", "새 무기 종류 아이콘 11개"),
    ("25", "loot_items", "46_loot_items.md", 0, "img/소모 아이템 시트.png", ["img/회전 유물 시트.png"], "loot_items", "회복 물약, 마나 물약, 궁극의 결정, 행운 아이콘"),
] + [
    ("%02d" % (26 + k), "class_gear_" + c, "48_class_gear.md", k, "img/직업 장비 %s.png" % n, ["img/신화 장비 아이콘.png"] + (["img/직업 장비 전사.png (26번 결과)"] if k else []),
     "cgear_" + c, n + " 장비 29개(투구, 갑옷, 장갑, 장화, 보조 × 5종 + 직업 반지·목걸이 4)")
    for k, (c, n) in enumerate([("warrior", "전사"), ("mage", "마법사"), ("elf", "엘프"), ("paladin", "성전사"), ("necromancer", "네크로맨서")])
] + [
    ("31", "accessories", "49_accessories.md", 0, "img/공용 장신구.png", ["img/신화 장비 아이콘.png"], "accessories", "반지 4 + 목걸이 4 (모든 직업)"),
    ("32", "ally_wolf_motion", "50_ally_motion.md", 0, "img/늑대 움직임 시트.png", ["img/엘프 기술 스프라이트 시트.png"], "ally_wolf_motion",
     "엘프 늑대: 종종걸음, 질주, 앉기, 도약, 울기"),
    ("33", "ally_skel_motion", "50_ally_motion.md", 1, "img/해골 움직임 시트.png", ["img/네크로맨서 해골 스프라이트 시트.png"], "ally_skel_motion",
     "네크로맨서 해골: 비틀걸음, 서 있기, 무너짐 (군주 포함)"),
    ("34", "xp_flask", "51_xp_flask.md", 0, "img/경험치 물약병.png", ["img/직업 UI 키트.png"], "xp_flask",
     "판 중 오른쪽 위 경험치 물약병: 채움 8단계 + 레벨 업 번쩍 4프레임"),
    ("35", "boss_hd_skeleton_king", "52_bosses_hd.md", 0, "img/HD 보스 해골 왕.png", [BOSS_REF], "boss_skeleton_king",
     "1스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다"),
    ("36", "boss_hd_butcher", "52_bosses_hd.md", 1, "img/HD 보스 도살자.png", [BOSS_REF], "boss_butcher",
     "2스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다"),
    ("37", "boss_hd_demon_lord", "52_bosses_hd.md", 2, "img/HD 보스 마왕.png", [BOSS_REF], "boss_demon_lord",
     "6스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다"),
    ("38", "boss_hd_spider_queen", "52_bosses_hd.md", 3, "img/HD 보스 거미 여왕.png", [BOSS_REF], "boss_spider_queen",
     "3스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다"),
    ("39", "boss_hd_frost_lich", "52_bosses_hd.md", 4, "img/HD 보스 서리 리치.png", [BOSS_REF], "boss_frost_lich",
     "4스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다"),
    ("40", "boss_hd_flame_golem", "52_bosses_hd.md", 5, "img/HD 보스 화염 골렘.png", [BOSS_REF], "boss_flame_golem",
     "5스테이지 보스 고해상도(셀 128 게임 픽셀). 넣으면 예전 그림 대신 자동으로 잘린다"),
    ("41", "mon_v3a", "53_monsters_v3.md", 0, "img/새 몬스터 시트 A.png", ["img/마젠타 배경 몬스터 픽셀 아트 시트.png (크기, 외곽선 기준)"], "mon_v3a",
     "장소 1~3 새 몬스터 6종: 망령, 해골 방패병, 구더기 떼, 돼지 도살꾼, 독두꺼비, 독거미"),
    ("42", "mon_v3b", "53_monsters_v3.md", 1, "img/새 몬스터 시트 B.png", ["img/새 몬스터 시트 A.png (41번 결과, 같은 크기)"], "mon_v3b",
     "장소 4~6 새 몬스터 6종: 얼음 정령, 설인, 불도마뱀, 마그마 슬라임, 지옥견, 악마 마법사"),
    ("43", "mid_1", "54_midbosses.md", 0, "img/중간 보스 시트 1.png", [BOSS_REF], "mid_1",
     "중간 보스 무덤지기, 고기 골렘"),
    ("44", "mid_2", "54_midbosses.md", 1, "img/중간 보스 시트 2.png", [BOSS_REF], "mid_2",
     "중간 보스 늪 마녀, 서리 기사"),
    ("45", "mid_3", "54_midbosses.md", 2, "img/중간 보스 시트 3.png", [BOSS_REF], "mid_3",
     "중간 보스 용암 드레이크, 지옥 기사"),
    ("46", "status_fx", "55_status_move_fx.md", 0, "img/상태 이상 효과 시트.png", [FXREF], "status_fx",
     "몬스터 상태: 기절 별, 얼음, 화상, 독, 출혈, 둔화, 묶임, 공포, 저주, 방어 깨짐"),
    ("47", "move_fx", "55_status_move_fx.md", 1, "img/이동 타격 효과 시트.png", [FXREF], "move_fx",
     "점멸, 속도선, 돌진, 구르기, 관통 궤적·출구, 밀쳐내기, 땅 가르기"),
    ("48", "auras", "56_auras.md", 0, "img/주인공 오라 시트.png", [FXREF], "auras",
     "분노·광전사·회복·보호막·힘·마나·바람·리치·저주·반사 오라 (가운데 비움)"),
    ("49", "sx_warrior", "57_class_skill_fx.md", 0, "img/전사 새 기술 효과.png", [FXREF], "sx_warrior",
     "전사 새 기술 9개 + 궁극기 진화 효과"),
    ("50", "sx_mage", "57_class_skill_fx.md", 1, "img/마법사 새 기술 효과.png", [FXREF], "sx_mage",
     "마법사 새 기술 9개 + 궁극기 진화 효과"),
    ("51", "sx_elf", "57_class_skill_fx.md", 2, "img/엘프 새 기술 효과.png", [FXREF], "sx_elf",
     "엘프 새 기술 9개 + 궁극기 진화 효과"),
    ("52", "sx_paladin", "57_class_skill_fx.md", 3, "img/성전사 새 기술 효과.png", [FXREF], "sx_paladin",
     "성전사 새 기술 9개 + 궁극기 진화 효과"),
    ("53", "sx_necromancer", "57_class_skill_fx.md", 4, "img/네크로맨서 새 기술 효과.png", [FXREF], "sx_necromancer",
     "네크로맨서 새 기술 9개 + 궁극기 진화 효과"),
    ("54", "pose_warrior", "58_hero_cast.md", 0, "img/전사 기술 자세.png", ["img/기준 전사 대기.png", "img/픽셀 기사 애니메이션 스프라이트 시트.png"], "pose_warrior",
     "전사 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)"),
    ("55", "pose_mage", "58_hero_cast.md", 1, "img/마법사 기술 자세.png", ["img/기준 마법사 대기.png", "img/픽셀 마법사 애니메이션 스프라이트 시트.png"], "pose_mage",
     "마법사 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)"),
    ("56", "pose_elf", "58_hero_cast.md", 2, "img/엘프 기술 자세.png", ["img/기준 엘프 대기.png", "img/픽셀 엘프 애니메이션 스프라이트 시트.png"], "pose_elf",
     "엘프 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)"),
    ("57", "pose_paladin", "58_hero_cast.md", 3, "img/성전사 기술 자세.png", ["img/기준 성전사 대기.png", "img/픽셀 성전사 애니메이션 스프라이트 시트.png"], "pose_paladin",
     "성전사 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)"),
    ("58", "pose_necromancer", "58_hero_cast.md", 4, "img/네크로맨서 기술 자세.png", ["img/기준 네크로맨서 대기.png", "img/픽셀 네크로맨서 애니메이션 스프라이트 시트.png"], "pose_necromancer",
     "네크로맨서 시전·돌진·힘 모으기·방어 자세. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)"),
    ("59", "skill_icons2", "59_skill_icons2.md", 0, "img/새 기술 아이콘.png", ["img/직업 기술 아이콘.png"], "skill_icons2",
     "새 기술 45개 + 진화 궁극기 5개"),
    ("60", "card_warrior", "60_skill_cards.md", 0, "img/전사 기술 카드.png", ["img/픽셀 기사 애니메이션 스프라이트 시트.png"], "",
     "전사 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/)"),
    ("61", "card_mage", "60_skill_cards.md", 1, "img/마법사 기술 카드.png", ["img/픽셀 마법사 애니메이션 스프라이트 시트.png"], "",
     "마법사 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/)"),
    ("62", "card_elf", "60_skill_cards.md", 2, "img/엘프 기술 카드.png", ["img/픽셀 엘프 애니메이션 스프라이트 시트.png"], "",
     "엘프 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/)"),
    ("63", "card_paladin", "60_skill_cards.md", 3, "img/성전사 기술 카드.png", ["img/픽셀 성전사 애니메이션 스프라이트 시트.png"], "",
     "성전사 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/)"),
    ("64", "card_necromancer", "60_skill_cards.md", 4, "img/네크로맨서 기술 카드.png", ["img/픽셀 네크로맨서 애니메이션 스프라이트 시트.png"], "",
     "네크로맨서 기술 12개 카드 장면 (아틀라스 아님, 검정 줄로 잘라 godot/assets/skillart/)"),
] + [
    ("%02d" % (65 + k), "witem3_" + c, "61_weapon_items3.md", k, "img/무기 아이템3 %s.png" % n, ["img/무기 아이템 %s.png" % n], "witem3_" + c,
     n + " 추가 무기 종류 4개 × 등급 5 = 20개 (없으면 비슷한 그림에 색을 입혀 쓴다)")
    for k, (c, n) in enumerate([("warrior", "전사"), ("mage", "마법사"), ("elf", "엘프"), ("paladin", "성전사"), ("necromancer", "네크로맨서")])
] + [
    ("%02d" % (88 + k), "move_" + c, "65_hero_skill_poses.md", k, "img/%s 기술 동작.png" % n, ["img/기준 %s 대기.png" % n, "img/픽셀 %s 애니메이션 스프라이트 시트.png" % sheet], "move_" + c,
     n + " 기술 고유 동작 6개 × 4칸. 옷차림은 걷는 그림에 맞춘다(2026-12-14 다시 받아 연결)")
    for k, (c, n, sheet) in enumerate([("warrior", "전사", "기사"), ("mage", "마법사", "마법사"), ("elf", "엘프", "엘프"),
                                         ("paladin", "성전사", "성전사"), ("necromancer", "네크로맨서", "네크로맨서")])
] + [
    ("%02d" % (70 + k), "menu_hero_" + c, "62_menu_heroes.md", k, "img/메인 영웅 %s.png" % n, ["img/픽셀 %s 애니메이션 스프라이트 시트.png" % sheet], "",
     n + " 메인 화면 전신 그림 (아틀라스 아님, 배경 지워 godot/assets/ui/hero_" + c + ".png). 참고 시트를 꼭 붙인다")
    for k, (c, n, sheet) in enumerate([("warrior", "전사", "기사"), ("mage", "마법사", "마법사"), ("elf", "엘프", "엘프"),
                                         ("paladin", "성전사", "성전사"), ("necromancer", "네크로맨서", "네크로맨서")])
] + [
    ("%02d" % (75 + k), "aim_" + c, "63_aim_guides.md", k, "img/조준 가이드 %s.png" % n, [], "",
     "기술 조준 가이드: " + d + " (검정 배경, 아틀라스 아님, godot/assets/ui/aim_" + c + ".png)")
    for k, (c, n, d) in enumerate([("band", "띠", "띠 테두리(고정), 가로로 늘려 쓴다"), ("flow", "흐름", "띠 안을 흐르는 화살표 무늬, 이음매 없는 타일"),
                                     ("head", "화살촉", "띠 끝 화살촉, 고동친다"), ("range", "사거리", "최대 사거리 원, 천천히 돈다"),
                                     ("origin", "발밑", "발밑 안쪽 고리, 시계 방향으로 돈다"), ("runes", "룬", "발밑 룬 고리, 반대로 돈다"),
                                     ("spark", "불꽃", "띠 끝 불꽃 8칸 시트")])
] + [
    ("82", "fx_extra_hit", "64_skill_fx_extra.md", 0, "img/추가 타격 이펙트.png", ["img/전사 기술 이펙트 시트.png"], "fx_extra_hit",
     "도끼 타격, 검기, 늑대 물기, 벌레 터짐 (지금은 다른 그림에 색을 입혀 대신 씀)"),
    ("83", "fx_extra_burst", "64_skill_fx_extra.md", 1, "img/추가 폭발 이펙트.png", ["img/마젠타 픽셀 폭발 이펙트 스프라이트 시트.png"], "fx_extra_burst",
     "불꽃 폭발(불벽·불기둥), 전사 분노 폭발, 정령 등장·퇴장"),
    ("84", "fx_extra_vine", "64_skill_fx_extra.md", 2, "img/추가 덩굴 뼈창.png", ["img/네크로맨서 해골 스프라이트 시트.png"], "fx_extra_vine",
     "엘프 덩굴 기술, 네크로맨서 뼈 일제 발사 창"),
    ("85", "fx_special", "64_skill_fx_extra.md", 3, "img/특수기 이펙트.png", ["img/성전사 신성 이펙트 시트.png"], "fx_special",
     "직업 특수기 발동 이펙트 4종(마법사·엘프·성전사·네크로맨서, 전사는 83번 분노 폭발)"),
    ("86", "icons_special", "64_skill_fx_extra.md", 4, "img/특수기 아이콘.png", ["img/직업 기술 아이콘.png"], "icons_special",
     "특수기 버튼 아이콘 5 + 자물쇠 + 금화 주머니"),
    ("87", "ally_skel_tiers", "64_skill_fx_extra.md", 5, "img/해골 등급 시트.png", ["img/네크로맨서 해골 스프라이트 시트.png"], "ally_skel_tiers",
     "네크로맨서 해골 전사(Lv3)·해골 기사(Lv5) 걷기·서기·공격"),
]

BLOCK = re.compile(r"```([a-zA-Z]*)\n(.*?)```", re.S)
DEF = re.compile(r"^\{([A-Z_]+)\}\s*=\s*\n", re.S)


# v3 (2026-12-16): 기술·궁극기를 더 활동적으로 + 수호 칼날 + 해골 기술 + 마법사 회오리, 그 뒤에 v2에서 남은 것
OUT_V3 = os.path.join(ROOT, "art", "generate_v3")
V3_CLS = [("warrior", "전사", "기사", "quake"), ("mage", "마법사", "마법사", "meteor"), ("elf", "엘프", "엘프", "storm"),
          ("paladin", "성전사", "성전사", "divine"), ("necromancer", "네크로맨서", "네크로맨서", "legion")]
TASKS_V3 = []
for k, (c, n, sheet, u) in enumerate(V3_CLS):
    TASKS_V3.append(("%02d" % (1 + k), "ufx_" + u, "66_skill_ult_fx3.md", k, "img/궁극기 연출 %s.png" % n,
                     ["img/%s 새 기술 효과.png" % n, FXREF], "ufx_" + u,
                     "%s 궁극기 5단계(모으기 → 터짐 → 퍼지는 파동 → 지속 타격 → 잔상). 지금은 기존 그림을 키워 쓴다" % n))
for k, (c, n, sheet, u) in enumerate(V3_CLS):
    TASKS_V3.append(("%02d" % (6 + k), "cutin_" + c, "66_skill_ult_fx3.md", 5 + k, "img/궁극기 컷인 %s.png" % n,
                     ["img/기준 %s 대기.png" % n, "img/메인 영웅 %s.png" % n], "",
                     "궁극기 시전 순간 화면을 가로지르는 컷인 띠(아틀라스 아님 → godot/assets/ui/cutin_%s.png)" % c))
for k, (c, n, sheet, u) in enumerate(V3_CLS):
    TASKS_V3.append(("%02d" % (11 + k), "skl_" + c, "66_skill_ult_fx3.md", 10 + k, "img/기술 공용 층 %s.png" % n,
                     ["img/%s 새 기술 효과.png" % n, FXREF], "skl_" + c,
                     "%s 기술 전부에 겹쳐 쓰는 층(시전 섬광, 충격, 파동, 파편, 궤적, 잔상)" % n))
TASKS_V3 += [
    ("16", "guard_ui", "66_skill_ult_fx3.md", 15, "img/수호 칼날 시트.png", ["img/회전 유물 시트.png", "img/특수기 아이콘.png"], "guard_ui",
     "수호 칼날 버튼 아이콘(전사 칼날, 마법사 원소 구슬) + 소환·끝 이펙트"),
    ("17", "skel_skill_fx", "66_skill_ult_fx3.md", 16, "img/해골 기술 이펙트.png", ["img/해골 등급 시트.png", "img/네크로맨서 새 기술 효과.png"], "skel_skill_fx",
     "해골 레벨 기술: 뼈 던지기, 회전 베기, 공포의 울음, 죽음의 폭발"),
    ("18", "move_mage_sky", "66_skill_ult_fx3.md", 17, "img/마법사 회오리 동작.png", ["img/기준 마법사 대기.png", "img/마법사 기술 동작.png"], "move_mage_sky",
     "마법사 회오리 동작 4칸 다시 받기(보라색이 배경과 같이 지워져 깨짐 → 보라 금지)"),
    ("19", "menu_hero_paladin2", "66_skill_ult_fx3.md", 18, "img/메인 영웅 성전사 v2.png", ["img/기준 성전사 대기.png"], "",
     "메인 화면 성전사 전신 그림을 게임 속 모습(날개 투구 중갑, 붉은 방패)에 맞춰 다시 받기 → godot/assets/ui/hero_paladin.png"),
    ("20", "menu_hero_necromancer2", "66_skill_ult_fx3.md", 19, "img/메인 영웅 네크로맨서 v2.png", ["img/기준 네크로맨서 대기.png"], "",
     "메인 화면 네크로맨서 전신 그림을 게임 속 모습(얼굴 없는 검은 두건 망토, 해골 지팡이)에 맞춰 다시 받기 → godot/assets/ui/hero_necromancer.png"),
]


def blocks(path):
    return [(lang, body.strip("\n")) for lang, body in BLOCK.findall(open(path, encoding="utf-8").read())]


def section_block(path, heading):
    t = open(path, encoding="utf-8").read()
    i = t.index(heading)
    lang, body = BLOCK.search(t, i).groups()
    return body.strip("\n")


def common_defs():
    d = {
        "STYLE": section_block(os.path.join(ROOT, "docs", "ASSET_PROMPTS.md"), "### 1.1 STYLE"),
        "MOTION": section_block(os.path.join(DOCS, "00_INDEX.md"), "### 1.2 MOTION"),
        "FX_STYLE": section_block(os.path.join(DOCS, "00_INDEX.md"), "### 1.3 FX_STYLE"),
    }
    return d


def doc_prompts(path, defs):
    """정의서의 ``` 블록 중 정의 블록({X} =)은 defs에 넣고, 파이썬이 아닌 나머지를 프롬프트 목록으로 돌려준다."""
    prompts = []
    for lang, body in blocks(path):
        if lang == "python":
            continue
        m = DEF.match(body)
        if m:
            defs[m.group(1)] = body[m.end():].strip()
            continue
        if "{" not in body and not body.lower().startswith(("pixel", "mobile", "seamless", "game")):
            continue  # 설정 예시 등 프롬프트가 아닌 블록
        prompts.append(body)
    return prompts


def expand(text, defs):
    text = re.sub(r"\}[ \t]+\{", "},\n{", text)  # '{STYLE} {MOTION}' → 블록마다 줄을 나눈다
    for _ in range(3):
        for k, v in defs.items():
            text = text.replace("{" + k + "}", v)
    left = re.findall(r"\{[A-Z_]+\}", text)
    if left:
        raise SystemExit(f"풀리지 않은 블록: {left}")
    return re.sub(r"[ \t]+\n", "\n", text).strip()


def main():
    build(OUT, TASKS, True)
    build(OUT_V2, TASKS_V2, False)
    left = [t for t in TASKS_V2 if not os.path.exists(os.path.join(ROOT, t[4]))]
    v3 = list(TASKS_V3)
    for k, t in enumerate(left):
        v3.append(("%02d" % (len(TASKS_V3) + 1 + k), t[1], t[2], t[3], t[4], t[5], t[6], ("v2 %s번에서 옮김. " % t[0]) + t[7]))
    build(OUT_V3, v3, "v3")


def build(OUT, TASKS, v1):
    os.makedirs(OUT, exist_ok=True)
    for old in os.listdir(OUT):
        if re.match(r"\d\d_.*\.md$", old):
            os.remove(os.path.join(OUT, old))
    base = common_defs()
    rows = []
    for num, slug, doc, idx, out, refs, key, memo in TASKS:
        defs = dict(base)
        prompts = doc_prompts(os.path.join(DOCS, doc), defs)
        prompt = expand(prompts[idx], defs)
        if slug.startswith("hero_"):
            prompt += ",\n" + HERO_MATCH
        done = os.path.exists(os.path.join(ROOT, out))
        name = f"{num}_{slug}.md"
        if v1 == "v3":
            # 파일 통째로 GPT에 넣어 이미지 한 장을 받는다: 영어 지시 + 프롬프트만, 작업 메모는 README에
            att = [r.split(" (")[0] for r in refs]
            body = [
                "Generate exactly ONE image from this file. Do not ask questions, do not split it into several images, do not add text to the image.",
                "",
                "Attached reference images: " + (", ".join(os.path.basename(r) for r in att) if att else "none")
                + (" (match their art style, scale, outline and colors)." if att else "."),
                "",
                "PROMPT:",
                "",
                prompt,
                "",
            ]
            open(os.path.join(OUT, name), "w", encoding="utf-8").write("\n".join(body))
            rows.append((num, slug, doc, out, done, memo, name, att))
            continue
        lines = [
            f"# {num}. {slug}",
            "",
            f"- 상태: {'완료 (파일 있음)' if done else '생성 전'}",
            f"- 정의서: [`docs/atlas/{doc}`](../../docs/atlas/{doc}) — 디자인 고정 사항, 프레임 표, 확정 체크리스트",
            f"- 저장할 파일: `{out}`",
            "- 첨부할 기준 이미지: " + (", ".join(f"`{r}`" for r in refs) if refs else "없음"),
        ]
        if memo:
            lines.append(f"- 메모: {memo}")
        if v1 == "v3":
            lines.append("- 사용법: GPT 이미지 생성에 기준 이미지를 첨부하고 아래 프롬프트를 통째로 붙여 넣는다. 이 파일 하나 = 이미지 한 장.")
        lines += ["", "## 프롬프트 (그대로 복사)", "", "```", prompt, "```", "", "## 받은 뒤"]
        if key:
            lines += [
                "1. 배경이 마젠타(`#FF00FF`)인지, 줄과 칸 수가 정의서 표와 같은지 확인한다.",
                f"2. `{out}` 로 저장한다. (파일 이름의 앞부분으로 시트를 찾는다)",
                f"3. `python3 tools/extract.py {key}` 로 자르고 `art/atlas_src/_contact/{key}.png` 미리보기를 확인한다.",
                "   칸이 어긋나면 `tools/extract.py` `SHEETS`의 `f`(원본 셀 폭 ÷ 목표 셀 폭)를 받은 시트에 맞춘다.",
                "4. `python3 tools/pack_atlas.py` 후 `cd godot && godot --headless --import`.",
                "5. 정의서의 확정 체크리스트를 채운다.",
            ]
        else:
            lines += [
                f"1. 정해진 크기로 `{out}` 에 저장한다(아틀라스에 넣지 않는 단독 이미지).",
                "2. 연결 방법은 `docs/atlas/%s` 참고." % doc,
            ]
        open(os.path.join(OUT, name), "w", encoding="utf-8").write("\n".join(lines) + "\n")
        rows.append((num, slug, doc, out, done, memo, name))

    done_n = sum(1 for r in rows if r[4])
    readme = [
        "# 이미지 생성 작업 폴더",
        "",
        "아직 게임에 없는 그림을 **이미지 한 장 = 작업 파일 한 개**로 정리했습니다. 위에서부터 순서대로 만듭니다.",
        "각 작업 파일의 프롬프트에는 공통 블록(STYLE, MOTION, FX_STYLE, 캐릭터 설명)이 모두 풀려 있어 그대로 복사하면 됩니다.",
        "",
        "- 이 폴더는 `python3 tools/make_gen_tasks.py`가 정의서(`docs/atlas/`)에서 만듭니다. 직접 고치지 말고 정의서를 고친 뒤 다시 실행합니다.",
        "- **완료 표시**는 저장할 파일이 실제로 있는지로 정합니다. 파일을 넣고 다시 실행하면 갱신됩니다.",
        f"- 진행: **{done_n} / {len(rows)}**",
        "",
        "## 공통 작업 방법",
        "1. 작업 파일의 \"첨부할 기준 이미지\"를 함께 올리고 프롬프트를 붙여 넣습니다. 기준 이미지가 있어야 기존 그림과 크기, 외곽선, 색감이 맞습니다.",
        "2. 마음에 드는 결과가 나오면 첫 장을 같은 묶음의 다음 작업에 기준 이미지로 계속 첨부합니다.",
        "3. 칸 하나만 어긋나면 시트 전체를 다시 뽑지 말고 그 칸만 다시 요청합니다.",
        "4. 시트(`img/`)는 저장 후 `python3 tools/extract.py <시트키>` → `python3 tools/pack_atlas.py` → `cd godot && godot --headless --import`.",
        "5. 직업 그림(주인공, 직업 기술)은 패킹할 때 **직업별 아틀라스**(`godot/assets/atlas_<직업>.png`)로 따로 묶입니다. 선택한 직업 것만 불러와 메모리를 아낍니다.",
        "",
        "## 작업 목록 (우선순위 순)",
        "",
        "| # | 작업 | 저장 파일 | 상태 | 메모 |",
        "|---|---|---|---|---|",
    ]
    if v1 == "v3":
        readme[-2] = "| # | 작업 파일 (통째로 GPT에) | 첨부할 기준 이미지 | 받은 그림 저장 | 상태 | 메모 |"
        readme[-1] = "|---|---|---|---|---|---|"
    for r in rows:
        num, slug, doc, out, done, memo, name = r[:7]
        if v1 == "v3":
            att = "<br>".join(f"`{a}`" for a in r[7]) or "없음"
            readme.append(f"| {num} | [{name}]({name}) | {att} | `{out}` | {'✅' if done else '⬜'} | {memo} |")
            continue
        readme.append(f"| {num} | [{slug}]({name}) | `{out}` | {'✅' if done else '⬜'} | {memo} |")
    if v1 == "v3":
        readme[0] = "# 이미지 생성 작업 폴더 (v3: 기술·궁극기 실감 연출 + 남은 그림)"
        readme[2] = "**생성 한 번 = md 파일 하나.** 작업 파일(`NN_*.md`)을 통째로 GPT에 넣고(붙여 넣기 또는 파일 첨부) 표의 기준 이미지를 같이 첨부하면 이미지 한 장이 나옵니다. 작업 파일에는 GPT가 읽을 영어 지시와 프롬프트만 있습니다."
        readme[3] = "받은 그림은 표의 '받은 그림 저장' 이름으로 `img2/`에 넣어 주면 자르고 연결합니다."
        readme += ["", "## 우선순位 이유".replace("位", "위"),
                   "- 01~05: 궁극기 연출. 모으기 → 터짐 → 파동 → 지속 타격 → 잔상 5단계라 지금처럼 한 장을 키워 쓰는 것보다 훨씬 묵직하다.",
                   "- 06~10: 궁극기 컷인. 시전 순간 0.5초 화면을 가로지르는 띠(주인공 얼굴 + 속도선). 아틀라스가 아닌 단독 그림.",
                   "- 11~15: 직업마다 기술 공용 층. 모든 기술에 시전 섬광, 충격, 파동, 파편, 궤적, 잔상을 겹쳐 손맛을 키운다.",
                   "- 16: 수호 칼날 버튼 아이콘과 소환·끝 이펙트(지금은 임시 아이콘).",
                   "- 17: 해골 레벨 기술 4종 이펙트(지금은 기존 이펙트에 색).",
                   "- 18: 마법사 회오리 동작 다시 받기(지금은 깨진 칸을 다른 칸으로 바꿔 씀).",
                   "- 19~: v2에서 아직 안 만든 그림(소모 아이템, 직업 장비, 장신구, 늑대·해골 움직임, 추가 무기 종류). 없어도 대체 그림으로 동작한다.",
                   "- 정의서: `docs/atlas/66_skill_ult_fx3.md`(1~18번). 받은 뒤 `tools/extract.py`에 시트 키와 코드 연결이 필요하다(정의서 2장).",
                   "- **보라·분홍·마젠타 계열 색은 쓰지 않는다**(배경 마젠타와 같이 지워져 그림이 깨진다)."]
        open(os.path.join(OUT, "README.md"), "w", encoding="utf-8").write("\n".join(readme) + "\n")
        print(f"art/generate_v3: 작업 {len(rows)}개, 완료 {done_n}개")
        return
    if not v1:
        readme[0] = "# 이미지 생성 작업 폴더 (v2: 스테이지, 보스, 회전 유물, 무기 아이템, 정령 대화)"
        readme += ["", "## 우선순위 이유",
                   "- 01~03: 새 스테이지 보스. 지금은 다른 보스에 색만 입혀서 가장 눈에 띈다.",
                   "- 04~06: 회전 유물, 방패 돌진, 정령 대화 초상화. 판마다 보인다.",
                   "- 07~11: 직업 무기 아이템 아이콘(무기고).",
                   "- 12~13: 정령 성장(Lv3~4), 각성(Lv5) 모습. 지금은 아기 그림을 키워 쓴다.",
                   "- 14~19: 스테이지 바닥. 지금은 공용 바닥에 색만 입힌다.",
                   "- 시트를 받은 뒤 `tools/extract.py`에 시트 키를 추가해야 한다(각 정의서 4~5장)."]
        open(os.path.join(OUT, "README.md"), "w", encoding="utf-8").write("\n".join(readme) + "\n")
        print(f"art/generate_v2: 작업 {len(rows)}개, 완료 {done_n}개")
        return
    readme += [
        "",
        "## 우선순위 이유",
        "- 01~02: 지금 고를 수 있는 마법사, 엘프가 전사에 색을 입힌 임시 그림입니다. 넣으면 바로 바뀝니다.",
        "- 03~05: 메인 화면, 직업 선택, 레벨업 카드에서 매번 보입니다.",
        "- 06~12: 이미 동작하는 전사·마법사·엘프 기술의 임시 그림을 바꿉니다. 들어오면 코드에서 자동으로 골라 씁니다.",
        "- 13~16: 정령과 신화 장비. 13, 16은 넣으면 바로 보입니다.",
        "- 17~22: 성전사, 네크로맨서. 직업 구현과 함께 쓰입니다.",
        "- 23~29: 출시용(앱 아이콘, 스플래시, 스토어 이미지)과 타이틀 화면. 스크린샷은 생성하지 않고 실제 게임 화면을 캡처합니다.",
    ]
    open(os.path.join(OUT, "README.md"), "w", encoding="utf-8").write("\n".join(readme) + "\n")
    print(f"art/generate: 작업 {len(rows)}개, 완료 {done_n}개")


if __name__ == "__main__":
    main()
