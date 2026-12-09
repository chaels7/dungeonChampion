# 51. 경험치 물약병 (`xp_flask_*`, `xp_flask_lvup_*`)

상태: 완료(img/경험치 물약병.png) / 셀 64×64 / 채움 8단계 + 레벨 업 8프레임 = 16프레임

## 1. 역할과 코드 사용처
- 판 중 오른쪽 위 레벨 자리(`ui.gd` `XpFlask`). 경험치만큼 병 안의 초록 물약이 차오르고, 가득 차면 번쩍이며 레벨이 오른다.
- `xp_flask_0..7`: 채움 0% → 100% 8단계. 코드가 경험치 비율로 단계를 고르고, 병 가운데에 레벨 숫자를 겹쳐 쓴다(병 가운데는 숫자가 읽히도록 너무 복잡하지 않게).
- `xp_flask_lvup_0..3`: 레벨 업 순간. 가득 찬 병이 금빛-흰빛으로 번쩍이고 빛줄기가 퍼졌다가 사라진다.
- 그림이 없으면 코드로 그린 임시 병을 쓴다. 받은 시트는 레벨 업 줄이 8프레임이라 8개를 모두 쓴다(4개만 있어도 동작). 레벨 업 줄의 분홍 번짐(마젠타)은 자른 뒤 금빛으로 바꿨다.
- 레벨이 오르면 화면 전체도 금빛-흰빛으로 번쩍인다(`ui.lvl_flash`, 1초에 한 번).
- 같은 위치·같은 크기로 그려야 단계가 바뀔 때 병이 흔들리지 않는다.

## 2. 프레임 목록 (2줄)
| 줄 | ID | 그림 |
|---|---|---|
| 1 | `xp_flask_0..7` | 같은 둥근 유리 물약병(코르크 마개, 굵은 목), 안의 빛나는 에메랄드 초록 물약이 0%, 14%, 28%, 43%, 57%, 71%, 86%, 100% 높이로 차 있다. 수면은 살짝 물결, 위로 갈수록 밝다 |
| 2 | `xp_flask_lvup_0..3` | 100% 찬 같은 병이 금빛으로 번쩍 → 흰빛 폭발과 빛줄기 8개 → 빛줄기가 퍼짐 → 잔광 |

## 3. 생성 프롬프트
```
{STYLE}
UI experience potion flask for a dark fantasy survivor game HUD, 2 rows x 8 columns, image size 1536x1024, magenta background,
64x64 game pixels per cell, the exact same flask in every cell at the same position and size, centered,
a round-bottomed glass potion flask with a short thick neck and a brown cork, thick dark outline, glossy glass highlight on the upper left,
the empty inside of the glass is dark navy so a white number drawn on top stays readable,
row 1: eight fill stages of glowing emerald green potion liquid inside the flask, from empty to completely full: 0%, 14%, 28%, 43%, 57%, 71%, 86%, 100%, the liquid surface is a slightly wavy bright line, the liquid is brighter at the top and darker at the bottom, a few tiny bubbles,
row 2: four frames of a level-up burst on the completely full flask: the whole flask glows bright gold, then a white flash with eight golden light rays bursting outward, then the rays spread wider and fade, then a soft golden afterglow
```

## 4. 시트 파일과 추출
- 저장: `img/경험치 물약병.png`
- `tools/extract.py` 시트 키 `xp_flask` (공용 아틀라스):
```python
"xp_flask": dict(cells=True, file="경험치 물약병", f=3, K=0.54, labels=False, pv="c", colors=48, rows=[
    R(("xp_flask", 8)),
    R(("xp_flask_lvup", 8))]),
```

## 5. 확정 체크리스트
- [ ] 8단계 병의 위치·크기가 모두 같다(겹쳐 보면 테두리가 일치)
- [ ] 0%는 비어 있고 100%는 목 아래까지 꽉 찬다
- [ ] 병 가운데에 흰 숫자를 올려도 읽힌다
- [ ] 레벨 업 4프레임이 번쩍 → 빛줄기 → 퍼짐 → 잔광 순서다
