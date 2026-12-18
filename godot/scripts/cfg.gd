class_name Cfg

## 도트 1픽셀을 화면에서 몇 배로 그릴지
const SPRITE_SCALE := 3.0
## 주인공·몬스터·소환수 그림 크기 배율(2026-12-18 사용자 요청 110%). 그림만 키우고 충돌 반경은 그대로
const BODY_K := 1.1
const MAX_MONSTERS := 4000
const MAX_GEMS := 1500
const MAX_DEBRIS := 1500
const MAX_PROJ := 300
## 공간 해시(토러스) 설정. GRID_DIM은 2의 거듭제곱이어야 한다.
const GRID_CELL := 64.0
const GRID_DIM := 64
const PLAYER_SPEED := 167.0  # 2026-12-09 사용자 요청(속도 줄이기): 190 → 167 (×0.88)
const PLAYER_RADIUS := 13.0
const PLAYER_MAX_HP := 100.0
