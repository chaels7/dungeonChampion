#!/bin/zsh
# 구글 플레이 업로드용 서명된 AAB를 만든다(gradle 빌드). 키와 비밀번호는 저장소 밖 ~/keys/dungeonchampion-release.env 에 있다(git에 넣지 않는다).
# 사용: tools/android_release.sh   → build/DungeonChampion-release.aab
set -e
ENV_FILE=${DC_KEY_ENV:-$HOME/keys/dungeonchampion-release.env}
[[ -f $ENV_FILE ]] || { echo "키 설정 파일이 없습니다: $ENV_FILE"; exit 1; }
set -a; source "$ENV_FILE"; set +a
cd "${0:A:h}/../godot"
# 결제 영수증 공개키가 없으면 출시 빌드는 구매 골드를 지급하지 못한다
# --no-license: 첫 업로드(결제 상품을 만들기 전, 내부 테스트)만 키 없이 만든다. 이 빌드에서 산 골드는 지급되지 않는다
if [[ "$1" != "--no-license" ]]; then
  grep -q '^const LICENSE_KEY := ""' scripts/iap.gd && { echo "scripts/iap.gd의 LICENSE_KEY가 비어 있습니다(플레이 콘솔 > 수익 창출 설정 > 라이선스). 첫 업로드만은 --no-license"; exit 1; }
fi
godot --headless --export-release "Android Release" ../build/DungeonChampion-release.aab
jarsigner -verify ../build/DungeonChampion-release.aab | tail -1
