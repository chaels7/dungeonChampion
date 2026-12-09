# 이미지 생성 작업 폴더

아직 게임에 없는 그림을 **이미지 한 장 = 작업 파일 한 개**로 정리했습니다. 위에서부터 순서대로 만듭니다.
각 작업 파일의 프롬프트에는 공통 블록(STYLE, MOTION, FX_STYLE, 캐릭터 설명)이 모두 풀려 있어 그대로 복사하면 됩니다.

- 이 폴더는 `python3 tools/make_gen_tasks.py`가 정의서(`docs/atlas/`)에서 만듭니다. 직접 고치지 말고 정의서를 고친 뒤 다시 실행합니다.
- **완료 표시**는 저장할 파일이 실제로 있는지로 정합니다. 파일을 넣고 다시 실행하면 갱신됩니다.
- 진행: **30 / 30**

## 공통 작업 방법
1. 작업 파일의 "첨부할 기준 이미지"를 함께 올리고 프롬프트를 붙여 넣습니다. 기준 이미지가 있어야 기존 그림과 크기, 외곽선, 색감이 맞습니다.
2. 마음에 드는 결과가 나오면 첫 장을 같은 묶음의 다음 작업에 기준 이미지로 계속 첨부합니다.
3. 칸 하나만 어긋나면 시트 전체를 다시 뽑지 말고 그 칸만 다시 요청합니다.
4. 시트(`img/`)는 저장 후 `python3 tools/extract.py <시트키>` → `python3 tools/pack_atlas.py` → `cd godot && godot --headless --import`.
5. 직업 그림(주인공, 직업 기술)은 패킹할 때 **직업별 아틀라스**(`godot/assets/atlas_<직업>.png`)로 따로 묶입니다. 선택한 직업 것만 불러와 메모리를 아낍니다.

## 작업 목록 (우선순위 순)

| # | 작업 | 저장 파일 | 상태 | 메모 |
|---|---|---|---|---|
| 01 | [hero_mage](01_hero_mage.md) | `img/픽셀 마법사 애니메이션 스프라이트 시트.png` | ✅ | 지금 고를 수 있는 직업. 넣으면 바로 게임에 보인다 |
| 02 | [hero_elf](02_hero_elf.md) | `img/픽셀 엘프 애니메이션 스프라이트 시트.png` | ✅ | 지금 고를 수 있는 직업 |
| 03 | [portraits](03_portraits.md) | `img/직업 초상화.png` | ✅ | 성전사, 네크로맨서는 26·27 정의서의 디자인 고정 사항을 따른다 |
| 04 | [ui_class](04_ui_class.md) | `img/직업 UI 키트.png` | ✅ | 배치 순서가 ID 순서와 같아야 한다(35번 4장) |
| 05 | [icons_class](05_icons_class.md) | `img/직업 무기 아이콘.png` | ✅ |  |
| 06 | [cls_warrior_axe](06_cls_warrior_axe.md) | `img/전사 도끼 스프라이트 시트.png` | ✅ |  |
| 07 | [cls_warrior_fx](07_cls_warrior_fx.md) | `img/전사 기술 이펙트 시트.png` | ✅ |  |
| 08 | [cls_mage_proj](08_cls_mage_proj.md) | `img/마법사 투사체 시트.png` | ✅ | 적 화염탄과 구분되게(29번 7장) |
| 09 | [cls_mage_fx](09_cls_mage_fx.md) | `img/마법사 착탄 반응 시트.png` | ✅ |  |
| 10 | [cls_mage_meteor](10_cls_mage_meteor.md) | `img/메테오 시트.png` | ✅ |  |
| 11 | [cls_elf](11_cls_elf.md) | `img/엘프 기술 스프라이트 시트.png` | ✅ |  |
| 12 | [cls_elf_focus](12_cls_elf_focus.md) | `img/엘프 집중 이펙트 시트.png` | ✅ |  |
| 13 | [spirits](13_spirits.md) | `img/정령 요정 스프라이트 시트.png` | ✅ | 넣으면 바로 게임에 보인다 |
| 14 | [spirit_fx](14_spirit_fx.md) | `img/정령 공격 이펙트 시트.png` | ✅ |  |
| 15 | [spirit_icons](15_spirit_icons.md) | `img/정령 아이콘.png` | ✅ |  |
| 16 | [equip_mythic](16_equip_mythic.md) | `img/신화 장비 아이콘.png` | ✅ | 넣으면 바로 게임에 보인다 |
| 17 | [hero_paladin](17_hero_paladin.md) | `img/픽셀 성전사 애니메이션 스프라이트 시트.png` | ✅ | 직업 구현과 함께 쓰인다 |
| 18 | [hero_necromancer](18_hero_necromancer.md) | `img/픽셀 네크로맨서 애니메이션 스프라이트 시트.png` | ✅ | 직업 구현과 함께 쓰인다 |
| 19 | [cls_paladin_hammer](19_cls_paladin_hammer.md) | `img/성전사 망치 스프라이트 시트.png` | ✅ |  |
| 20 | [cls_paladin_fx](20_cls_paladin_fx.md) | `img/성전사 신성 이펙트 시트.png` | ✅ |  |
| 21 | [cls_necro](21_cls_necro.md) | `img/네크로맨서 해골 스프라이트 시트.png` | ✅ |  |
| 22 | [cls_necro_fx](22_cls_necro_fx.md) | `img/네크로맨서 이펙트 시트.png` | ✅ |  |
| 23 | [app_icon](23_app_icon.md) | `godot/assets/store/icon_1024.png` | ✅ | 아틀라스에 넣지 않는다. 연결은 36번 4장 |
| 24 | [icon_fg](24_icon_fg.md) | `godot/assets/store/icon_fg_432.png` | ✅ |  |
| 25 | [icon_bg](25_icon_bg.md) | `godot/assets/store/icon_bg_432.png` | ✅ |  |
| 26 | [splash](26_splash.md) | `godot/assets/store/splash.png` | ✅ | 배경만 생성한 뒤 28번 로고를 가운데에 합성해서 저장 |
| 27 | [title_bg](27_title_bg.md) | `godot/assets/title_bg.png` | ✅ | 넣으면 메인 화면에 바로 보인다 |
| 28 | [title_logo](28_title_logo.md) | `art/store_src/title_logo.png` | ✅ | 게임 이름이 '던전 챔피언(DUNGEON CHAMPION)'으로 바뀌어 다시 만든다. 넣은 뒤 prepare_store.py로 타이틀, 스플래시에 합성 |
| 29 | [feature](29_feature.md) | `godot/assets/store/feature_1024x500.png` | ✅ | 스토어 등록용 |
| 30 | [skill_icons](30_skill_icons.md) | `img/직업 기술 아이콘.png` | ✅ | Q, E, R 기술 버튼. 넣으면 바로 게임에 보인다 |

## 우선순위 이유
- 01~02: 지금 고를 수 있는 마법사, 엘프가 전사에 색을 입힌 임시 그림입니다. 넣으면 바로 바뀝니다.
- 03~05: 메인 화면, 직업 선택, 레벨업 카드에서 매번 보입니다.
- 06~12: 이미 동작하는 전사·마법사·엘프 기술의 임시 그림을 바꿉니다. 들어오면 코드에서 자동으로 골라 씁니다.
- 13~16: 정령과 신화 장비. 13, 16은 넣으면 바로 보입니다.
- 17~22: 성전사, 네크로맨서. 직업 구현과 함께 쓰입니다.
- 23~29: 출시용(앱 아이콘, 스플래시, 스토어 이미지)과 타이틀 화면. 스크린샷은 생성하지 않고 실제 게임 화면을 캡처합니다.
