# 62. 메인 화면 영웅 전신 그림 (직업마다 한 장)

상태: spec / 한 장에 영웅 한 명 / 아틀라스 아님

## 1. 역할과 코드 사용처
- 메인 화면 가운데 받침대(`ui.HeroStage`)에 지금 고른 영웅이 서 있다. 지금은 게임 속 40px 스프라이트를 정수 배율로 키워 쓰는데, 크게 늘리면 도트가 뭉개져 보인다(2026-12-11 사용자 지적).
- 이 그림이 있으면 `HeroStage`가 스프라이트 대신 이 그림을 쓴다. 없으면 지금처럼 스프라이트를 키운다(후보 규칙).
- 게임 속 모습과 **같은 캐릭터**여야 한다(사용자 요청: 메인과 게임 디자인 일관성). 반드시 직업 스프라이트 시트를 참고 그림으로 붙이고, 색·갑옷·머리·무기를 그대로 따른다. 새 장식을 더하지 않는다.
- 받으면: 마젠타 배경을 지우고(투명) 테두리를 잘라 `godot/assets/ui/hero_<직업>.png`(세로 512px 안팎, 도트는 `Image.NEAREST`로 줄임)에 넣는다. 화면에서는 받침대 위에 세로 약 230px로 그린다.

| 직업 | 참고 시트 | 저장할 파일 | 게임 파일 |
|---|---|---|---|
| 전사 | `img/픽셀 기사 애니메이션 스프라이트 시트.png` | `img/메인 영웅 전사.png` | `hero_warrior.png` |
| 마법사 | `img/픽셀 마법사 애니메이션 스프라이트 시트.png` | `img/메인 영웅 마법사.png` | `hero_mage.png` |
| 엘프 | `img/픽셀 엘프 애니메이션 스프라이트 시트.png` | `img/메인 영웅 엘프.png` | `hero_elf.png` |
| 성전사 | `img/픽셀 성전사 애니메이션 스프라이트 시트.png` | `img/메인 영웅 성전사.png` | `hero_paladin.png` |
| 네크로맨서 | `img/픽셀 네크로맨서 애니메이션 스프라이트 시트.png` | `img/메인 영웅 네크로맨서.png` | `hero_necromancer.png` |

## 2. 공통 규칙
- 한 장에 한 명, 머리부터 발끝까지 전신. 가운데에 서고 위아래 여백은 같게, 발은 그림 아래 10% 위에 둔다.
- 자세: 대기 자세(무기를 든 당당한 서 있기), 오른쪽을 보는 3/4 옆모습(게임 스프라이트와 같은 방향).
- 도트: 캐릭터 키가 약 160 게임 픽셀(게임 스프라이트의 약 4배 해상도). 칸은 반듯한 정사각형, 흐림·그라데이션·안티에일리어싱 없음.
- 배경: 단색 마젠타 #FF00FF. 받침대, 바닥, 그림자, 글자, 테두리 없음.

## 3. 생성 프롬프트

### 전사
```
pixel art character portrait for a mobile game main menu, high resolution pixel art, 16-bit dark fantasy style,
EXACTLY the same warrior as the attached sprite sheet: same armor shapes, same colors, same hair and helmet, same sword and shield, do not redesign or add new ornaments,
one single full-body character from head to feet, standing idle pose holding the weapon proudly, three-quarter view facing right,
character about 160 game pixels tall, every game pixel a crisp solid square, 1 pixel dark outline #14101c, flat 3-4 tone shading, light from the top-left,
no anti-aliasing, no blur, no gradients, no glow halo,
image size 1024x1024, character centered with equal margins, feet at 90% height,
solid flat magenta background #FF00FF, no ground, no pedestal, no shadow, no text, no frame, no watermark
```

### 마법사
```
pixel art character portrait for a mobile game main menu, high resolution pixel art, 16-bit dark fantasy style,
EXACTLY the same mage as the attached sprite sheet: same robe and hat shapes, same colors, same hair, same staff, do not redesign or add new ornaments,
one single full-body character from head to feet, standing idle pose with the staff raised a little and a small flame floating over the free hand, three-quarter view facing right,
character about 160 game pixels tall, every game pixel a crisp solid square, 1 pixel dark outline #14101c, flat 3-4 tone shading, light from the top-left,
no anti-aliasing, no blur, no gradients, no glow halo,
image size 1024x1024, character centered with equal margins, feet at 90% height,
solid flat magenta background #FF00FF, no ground, no pedestal, no shadow, no text, no frame, no watermark
```

### 엘프
```
pixel art character portrait for a mobile game main menu, high resolution pixel art, 16-bit dark fantasy style,
EXACTLY the same elf archer as the attached sprite sheet: same hood and leather armor, same colors, same hair and pointed ears, same bow and quiver, do not redesign or add new ornaments,
one single full-body character from head to feet, standing idle pose holding the bow at the side with one arrow ready, three-quarter view facing right,
character about 160 game pixels tall, every game pixel a crisp solid square, 1 pixel dark outline #14101c, flat 3-4 tone shading, light from the top-left,
no anti-aliasing, no blur, no gradients, no glow halo,
image size 1024x1024, character centered with equal margins, feet at 90% height,
solid flat magenta background #FF00FF, no ground, no pedestal, no shadow, no text, no frame, no watermark
```

### 성전사
```
pixel art character portrait for a mobile game main menu, high resolution pixel art, 16-bit dark fantasy style,
EXACTLY the same paladin as the attached sprite sheet: same heavy plate armor, same colors, same helmet, same hammer and shield, do not redesign or add new ornaments,
one single full-body character from head to feet, standing idle pose with the hammer resting on the shoulder and the shield in front, three-quarter view facing right,
character about 160 game pixels tall, every game pixel a crisp solid square, 1 pixel dark outline #14101c, flat 3-4 tone shading, light from the top-left,
no anti-aliasing, no blur, no gradients, no glow halo,
image size 1024x1024, character centered with equal margins, feet at 90% height,
solid flat magenta background #FF00FF, no ground, no pedestal, no shadow, no text, no frame, no watermark
```

### 네크로맨서
```
pixel art character portrait for a mobile game main menu, high resolution pixel art, 16-bit dark fantasy style,
EXACTLY the same necromancer as the attached sprite sheet: same dark hooded robe, same colors, same skull ornaments, same scythe or staff, do not redesign or add new ornaments,
one single full-body character from head to feet, standing idle pose with a small green soul flame floating over the free hand, three-quarter view facing right,
character about 160 game pixels tall, every game pixel a crisp solid square, 1 pixel dark outline #14101c, flat 3-4 tone shading, light from the top-left,
no anti-aliasing, no blur, no gradients, no glow halo,
image size 1024x1024, character centered with equal margins, feet at 90% height,
solid flat magenta background #FF00FF, no ground, no pedestal, no shadow, no text, no frame, no watermark
```
