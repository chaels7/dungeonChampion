# 47. 희귀 장비 아이콘 (`uitem_<id>`)

상태: 보류 (2026-12 세트 장비가 직업 전용 `u_*@직업`이 되어 원본 반지 부위가 보조 칸으로 바뀜. 세트 장비는 48번 직업 장비 아이콘 + 세트 색으로 보인다) / 셀 32×32 / 18개 정지 아이콘

## 1. 역할과 코드 사용처
- 희귀 장비(`Data.UNIQUE_GEAR`)는 장소마다 3개씩 18개, 장소 보스(1장 25%, 악몽 50%)와 정예(0.3%)만 떨어뜨린다. 3개가 한 세트.
- 정식 아이콘 `uitem_<id>`가 있으면 장비 화면이 바로 쓴다(`ui._mark_unique`). 없으면 같은 종류의 전설 장비 아이콘 + 분홍 테두리.
- 일반 장비 아이콘(`item_<종류>_<등급>`)보다 화려하고, 세트마다 색과 모티프가 같아야 한다.

## 2. 프레임 목록 (6줄 = 장소, 줄마다 3개)
| 줄 | ID | 그림 |
|---|---|---|
| 1 해골왕 | `uitem_u_lich_crown`, `uitem_u_bone_plate`, `uitem_u_grave_ring` | 해골 장식 녹슨 금관 / 갈비뼈 모양 뼈 갑옷 / 해골이 물고 있는 초록 보석 반지 |
| 2 도살자 | `uitem_u_hook_gloves`, `uitem_u_slaughter_boots`, `uitem_u_apron` | 갈고리 달린 피 묻은 가죽 장갑 / 쇠 징 박힌 핏자국 장화 / 피 묻은 가죽 앞치마 |
| 3 거미 여왕 | `uitem_u_eight_eyes`, `uitem_u_fang_gloves`, `uitem_u_silk_boots` | 보라 눈 8개 박힌 검은 투구 / 독니 달린 초록 장갑 / 흰 거미줄 비단 신발 |
| 4 서리 리치 | `uitem_u_frost_crown`, `uitem_u_ice_heart`, `uitem_u_cold_robe` | 얼음 가시 왕관 / 하늘색 하트 보석 반지 / 서리 무늬 청색 로브 |
| 5 화염 골렘 | `uitem_u_lava_fist`, `uitem_u_obsidian`, `uitem_u_ember_ring` | 용암 균열 돌 장갑 / 검은 흑요석 갑옷 + 주황 균열 / 불씨가 타는 반지 |
| 6 마왕 | `uitem_u_demon_horns`, `uitem_u_shadow_step`, `uitem_u_dominion` | 붉은 뿔 검은 관 / 그림자 연기 나는 검은 장화 / 붉은 눈 보석의 금 반지 |

## 3. 생성 프롬프트
```
{STYLE}
legendary unique equipment icons for a dark fantasy survivor game, 6 rows x 3 icons, image size 1536x1024, magenta background,
32x32 game pixels per cell, ornate and more glamorous than normal gear, each row shares one color theme,
row 1 skeleton king (bone white, rusty gold, green gem): a rusty gold crown decorated with skulls, a rib-cage bone breastplate, a ring with a skull biting a green gem,
row 2 butcher (dark red, leather brown, iron): bloody leather gloves with iron hooks, iron-studded boots with blood stains, a blood-stained leather apron,
row 3 spider queen (black, violet, venom green): a black helm with eight violet eyes, green gloves with venom fangs, white silk slippers woven from spider web,
row 4 frost lich (ice blue, white): a crown of ice spikes, a ring with a light blue heart gem, a blue robe with frost patterns,
row 5 flame golem (obsidian black, lava orange): stone gauntlets with glowing lava cracks, black obsidian armor with orange cracks, a ring with a burning ember,
row 6 demon lord (black, crimson, gold): a black crown with red horns, black boots trailing shadow smoke, a gold ring with a red eye gem
```

## 4. 시트 파일과 추출
- 저장: `img/희귀 장비 시트.png`
- `tools/extract.py` 시트 키 `unique_gear` (공용 아틀라스).
