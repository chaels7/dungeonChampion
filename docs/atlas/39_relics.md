# 39. 회전 유물 (`relic_<종류>`, `relic_pickup`)

상태: spec / 셀 24×24 / 15종 × 4프레임 + 줍기 아이콘 4프레임 = 64프레임

## 1. 역할과 코드 사용처
- 회전 유물은 기술이 아니라 판 안에서 줍는 특수 아이템이다(정예 20%, 보스 100%). 주인공 주위를 돌며 닿는 적을 때린다. Lv1부터 시작해 같은 유물을 다시 주우면 레벨이 오른다(`relics.gd`).
- 직업마다 도는 물건이 다르다(전사 검·도끼·철퇴, 마법사 불·얼음·번개 구슬, 엘프 잎·씨앗·깃털, 성전사 망치·방패·구슬, 네크로맨서 해골·영혼 불꽃·뼈 칼날).
- 정식 그림 `relic_<종류>`(4프레임 루프)가 아틀라스에 있으면 `skills.gd` `SPRITES`가 자동으로 쓴다. 지금은 기존 투사체에 색을 입힌 임시 그림.
- 칼날류(blade, axe_ring, flail, wind_leaf, hawk_feather, bone_blade)는 **오른쪽을 향하게** 그린다. 코드가 도는 방향으로 돌린다. 구슬류는 방향 없이 그린다.
- `relic_pickup`: 바닥에 떨어진 유물 상자(빛나는 작은 보석 상자), 떠 있는 듯한 4프레임 루프.

## 2. 프레임 목록 (5줄 = 직업, 줄마다 3종 × 4프레임, 마지막 줄 뒤에 pickup)
| 줄 | ID (각 `_0..3`) | 그림 |
|---|---|---|
| 1 전사 | `relic_blade` | 은빛 장검 하나, 칼날이 번쩍임 |
| 1 전사 | `relic_axe_ring` | 양날 전투 도끼, 주황 잔상 |
| 1 전사 | `relic_flail` | 사슬 달린 가시 철퇴 머리, 사슬이 흔들림 |
| 2 마법사 | `relic_fire_orb` | 일렁이는 화염 구슬 |
| 2 마법사 | `relic_frost_shard` | 하늘색 얼음 결정, 빛이 반짝 |
| 2 마법사 | `relic_spark_orb` | 노란 번개가 감도는 구체 |
| 3 엘프 | `relic_wind_leaf` | 날카로운 초록 잎날, 바람 줄무늬 |
| 3 엘프 | `relic_thorn_seed` | 가시 돋은 씨앗, 작은 덩굴이 꿈틀 |
| 3 엘프 | `relic_hawk_feather` | 갈색-흰색 매 깃털, 끝이 빛남 |
| 4 성전사 | `relic_light_hammer` | 금빛 작은 전투 망치, 흰 빛 |
| 4 성전사 | `relic_holy_shield` | 십자 문양 둥근 방패, 금테 |
| 4 성전사 | `relic_stigma_orb` | 하트 문양이 빛나는 금색 구슬 |
| 5 네크로맨서 | `relic_skull` | 턱을 딱딱거리는 해골 머리, 초록 눈 |
| 5 네크로맨서 | `relic_soul_flame` | 청록 영혼 불꽃, 얼굴 모양이 비침 |
| 5 네크로맨서 | `relic_bone_blade` | 휘어진 뼈 칼날 |
| 6 | `relic_pickup` | 금테 두른 작은 보석 상자, 위로 빛이 새어 나옴 |

## 3. 생성 프롬프트
```
{STYLE}
orbiting relic items for a dark fantasy survivor game, 6 rows, image size 1536x1024, magenta background,
4-frame loop animation per item, 24x24 game pixels per cell, small bold silhouettes readable at 24px,
blades and feathers point to the right, orbs have no direction,
row 1 warrior: a silver longsword glinting, a double-bladed battle axe with orange trail, a spiked flail head on a short swinging chain,
row 2 mage: a flickering fire orb, a light blue ice crystal shard sparkling, a sphere crackling with yellow lightning,
row 3 elf: a sharp green leaf blade with wind streaks, a thorny seed with tiny wriggling vines, a brown and white hawk feather with a glowing tip,
row 4 paladin: a small golden war hammer with white glow, a round shield with a cross emblem and gold rim, a golden orb with a glowing heart mark,
row 5 necromancer (green and black, no purple): a chattering skull with green eyes, a teal soul flame with a faint face, a curved bone blade,
row 6: a small gold-rimmed jewel chest floating with light leaking upward, 4 frames
```

## 4. 시트 파일과 추출
- 저장: `img/회전 유물 시트.png`
- `tools/extract.py`에 시트 키 `relics`를 추가한다. rows 예:
```python
"relics": dict(cells=True, file="회전 유물", f=4, K=0.54, labels=False, pv="c", colors=48, rows=[
    R(("relic_blade", 4), ("relic_axe_ring", 4), ("relic_flail", 4)),
    R(("relic_fire_orb", 4), ("relic_frost_shard", 4), ("relic_spark_orb", 4)),
    R(("relic_wind_leaf", 4), ("relic_thorn_seed", 4), ("relic_hawk_feather", 4)),
    R(("relic_light_hammer", 4), ("relic_holy_shield", 4), ("relic_stigma_orb", 4)),
    R(("relic_skull", 4), ("relic_soul_flame", 4), ("relic_bone_blade", 4)),
    R(("relic_pickup", 4))]),
```
- 공용 아틀라스에 넣는다.

## 5. 확정 체크리스트
- [ ] 64프레임이 모두 잘렸고 순서가 표와 같다
- [ ] 칼날류가 오른쪽을 향한다
- [ ] 주인공 옆에서 돌 때 직업마다 확실히 달라 보인다
