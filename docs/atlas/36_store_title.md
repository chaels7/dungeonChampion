# 36. 앱 아이콘, 스플래시, 스토어 이미지, 타이틀 화면

상태: spec / 아틀라스에 넣지 않는 **단독 이미지** 6장
지금 앱 아이콘은 임시 SVG(`godot/icon.svg`, 128px 도형)이고, 메인 화면은 글자 로고 + 어둡게 깐 바닥 타일입니다.

## 1. 목록
| ID | 크기 | 파일 | 쓰는 곳 |
|---|---|---|---|
| 앱 아이콘 | 1024×1024, 투명 없음, 모서리 둥글림 없음 | `godot/assets/store/icon_1024.png` | iOS 아이콘, Android 기본 아이콘, 스토어 등록 |
| 적응형 아이콘 전경 | 432×432, **투명 배경**, 중앙 288×288 안에 그림 | `godot/assets/store/icon_fg_432.png` | Android 적응형 아이콘(전경) |
| 적응형 아이콘 배경 | 432×432, 불투명 | `godot/assets/store/icon_bg_432.png` | Android 적응형 아이콘(배경) |
| 스플래시 | 1920×1080, 중앙 1000×560 안에 로고 | `godot/assets/store/splash.png` | 앱 실행 직후 Godot 부트 화면 |
| Google Play 대표 이미지 | 1024×500, 글자 없음 권장 | `godot/assets/store/feature_1024x500.png` | 스토어 상단 배너 |
| 타이틀 배경 | 1920×1080(16:9), 가장자리 1/6은 잘려도 되게 | `godot/assets/title_bg.png` | 메인 화면 배경 |
| 타이틀 로고 | 960×320, **투명 배경** | `godot/assets/title_logo.png` | 메인 화면 맨 위 "DUNGEON CHAMPION" |

스크린샷은 생성하지 않는다. 스토어 정책상 **실제 게임 화면을 캡처**한다(`ASSETS.md` 6장).

## 2. 디자인
- 모든 이미지는 게임과 같은 **16비트 도트 + 어두운 던전** 분위기. 도트 격자를 유지하되, 해상도가 커서 게임 픽셀 하나를 8~16px 블록으로 그린다.
- 중심 소재: 전사가 앞에, 뒤로 몬스터 무리(고블린, 해골, 박쥐)가 몰려오고, 횃불의 주황빛. 다섯 직업을 함께 넣는 그림은 대표 이미지와 타이틀 배경에서만 쓴다.
- 앱 아이콘은 **60px로 줄여도 읽혀야** 한다: 전사 얼굴(투구 + 빨간 깃털)과 검 한 자루만 크게. 배경은 단색에 가까운 어두운 보라 `#1e1830` + 주황 테두리 빛.
- 로고: 두꺼운 도트 글자 "DUNGEON CHAMPION", 금 `#f8d040` 면 + 어두운 빨강 `#801818` 그림자 + 검은 외곽선 `#14101c`. 글자 사이에 칼 하나가 비스듬히 지나간다.
- 타이틀 배경은 UI(직업 패널, 메뉴 버튼)가 위에 올라가므로 **중앙과 좌우가 어둡고**, 위쪽 1/4에 로고 자리를 비운다.

## 3. 생성 프롬프트
공통 STYLE 블록은 스프라이트 시트용(마젠타 배경, 글자 금지, 셀 배치)이라 여기서는 쓰지 않는다. 아래 `{STORE_STYLE}`을 쓴다.
```
{STORE_STYLE} =
pixel art, 16-bit dark fantasy dungeon game key art, strict pixel grid where every game pixel is a solid square block,
crisp hard edges, no anti-aliasing, no blur, no gradients, limited palette of at most 32 colors,
1 pixel dark outline color #14101c around characters, light from torches, no watermark, no signature, single illustration (not a sprite sheet)
```
```
{STORE_STYLE}
mobile game app icon, square 1024x1024, no transparency, no rounded corners, no text, no letters,
a pixel art armored knight face with a steel helmet and a small red plume, a glowing steel sword crossing behind,
dark purple background #1e1830 with an orange torch glow rim, bold shapes readable at 60px, each game pixel is a solid 16x16 block
```
```
{STORE_STYLE}
android adaptive icon foreground layer 432x432, transparent background, the subject fits inside the central 288x288 circle:
the same pixel art knight face and sword as the reference app icon, nothing outside the safe circle
```
```
{STORE_STYLE}
android adaptive icon background layer 432x432, opaque, dark purple #1e1830 with a soft orange torch glow at the bottom, no objects
```
```
{STORE_STYLE}
16:9 pixel art splash screen 1920x1080, very dark dungeon background, no text, the game logo placeholder area in the center is empty and dark,
faint torch light at the left and right edges, nothing in the central 1000x560 area except darkness (the logo is composited later)
```
```
{STORE_STYLE}
16:9 pixel art title screen background 1920x1080, no text, a dark dungeon hall seen from a low angle, torches on pillars,
five heroes standing small in the lower center (knight, mage with pointed hat, elf archer, paladin with halo, necromancer in green hood),
a horde of monster silhouettes with glowing eyes in the dark background, the top quarter empty for the logo,
the center and both sides darker so menu buttons stay readable, each game pixel is an 8x8 block
```
```
{STORE_STYLE}
game logo text "DUNGEON CHAMPION" in thick chunky pixel letters, 960x320, transparent background,
gold #f8d040 letters, dark red #801818 drop shadow, black #14101c outline, a steel sword passing diagonally behind the letters
```
```
{STORE_STYLE}
google play feature graphic 1024x500, no text, pixel art: a knight hero in the lower left facing a huge horde of pixel monsters on the right,
a glowing evolved sword slash arc between them, dark dungeon with orange torch light, each game pixel is an 8x8 block
```
스플래시는 배경을 받은 뒤 로고(`title_logo.png`)를 중앙에 합성해서 `splash.png`로 저장한다.

## 4. 연결 방법
- **타이틀 배경과 로고**: 파일을 넣으면 메인 화면이 자동으로 쓴다(`ui.gd` `main_menu`). 없으면 지금처럼 글자 로고.
- **앱 아이콘**: `godot/project.godot` `config/icon="res://assets/store/icon_1024.png"`로 바꾼다.
- **Android 아이콘**: `godot/export_presets.cfg`의 `[preset.0.options]`에 추가한다.
```
launcher_icons/main_192x192="res://assets/store/icon_1024.png"
launcher_icons/adaptive_foreground_432x432="res://assets/store/icon_fg_432.png"
launcher_icons/adaptive_background_432x432="res://assets/store/icon_bg_432.png"
```
- **스플래시**: `project.godot` `[application]`에 `boot_splash/image="res://assets/store/splash.png"`, `boot_splash/fullsize=true`, `boot_splash/bg_color=Color(0.078, 0.063, 0.11, 1)`.
- 위 세 가지는 파일이 생긴 뒤에 바꾼다(없는 파일을 가리키면 내보내기가 실패한다).

## 5. 확정 체크리스트
- [ ] 앱 아이콘을 60px로 줄여도 투구와 검이 보인다
- [ ] 적응형 전경이 중앙 288px 원 안에 들어간다
- [ ] 타이틀 배경의 중앙과 좌우가 어두워 메뉴 글자가 읽힌다
- [ ] 로고 배경이 투명하다
- [ ] 대표 이미지에 글자가 없다
