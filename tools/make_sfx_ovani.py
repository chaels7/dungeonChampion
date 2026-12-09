#!/usr/bin/env python3
"""기술마다 고유 소리 (2026-12-09): 소리를 빌려 쓰던 기술과 소리가 없던 기술에 Ovani Sound
"Sound FX Starter Pack Vol. 1"(로열티 프리, https://ovanisound.com/policies/terms-of-service)에서 어울리는 소리를 잘라 넣는다.

사용: python3 tools/make_sfx_ovani.py <팩 폴더> [--all]
  예: unzip ~/Downloads/Sound_FX_Starter_Pack_Vol._1.zip -d /tmp/ovani
      python3 tools/make_sfx_ovani.py "/tmp/ovani/Sound FX Starter Pack Vol. 1"
- 자르기는 make_sfx_real.make와 같다(모노 44.1kHz, 앞 무음 제거, 끝 페이드, -1dB).
- 이미 있는 파일은 건드리지 않는다(--all이면 다시 만든다). 만든 뒤 tools/make_sfx_punch.py를 돌리면 sfx_sk_*가 세진다.
- 게임에서는 actives.gd가 sfx.skill("sk_<기술 id>", 대체 키)로 부른다.
"""
import os, sys
import numpy as np
from scipy.io import wavfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_sfx_real import decode, make, OUT, R  # noqa: E402

# 출력 이름: (팩 안 상대 경로, 최대 길이 초, 높낮이 배율, 모드)
PICK = {
    # 자기 강화 기술 (예전엔 모두 같은 소리)
    "sfx_sk_bloodlust": ("Magic/Necromantic Attack.wav", 0.9, 0.9, ""),
    "sfx_sk_berserk": ("Medieval/Channel Power Up Loop.wav", 1.1, 0.85, ""),
    "sfx_sk_manashield": ("Sci-Fi/Force Armor.wav", 1.0, 1.0, ""),
    "sfx_sk_overload": ("Motions and Impacts/Riser Distorted Wave.wav", 1.2, 1.1, ""),
    "sfx_sk_poisonarrow": ("Magic/Acid Attack.wav", 0.9, 1.0, ""),
    "sfx_sk_hawkeye": ("Medieval/Weapon Upgrade.wav", 0.9, 1.0, ""),
    "sfx_sk_reflect": ("Medieval/Shield Block.wav", 0.7, 0.95, "peak"),
    "sfx_sk_guardian": ("Magic/Holy Healing.wav", 1.2, 1.0, ""),
    # 다른 소리를 빌려 쓰던 기술
    "sfx_sk_rift": ("Horror/Reality Rift.wav", 1.3, 1.0, ""),
    "sfx_sk_parry": ("Medieval/Parry.wav", 0.6, 1.0, "peak"),
    "sfx_sk_banner": ("Medieval/Power Up.wav", 1.1, 1.0, ""),
    "sfx_sk_iceslide": ("Magic/Ice Attack.wav", 0.8, 1.05, ""),
    "sfx_sk_windwalk": ("Magic/Air Attack.wav", 0.8, 1.0, ""),
    "sfx_sk_shadowroll": ("Motions and Impacts/Whoosh Medieval.wav", 0.6, 1.1, ""),
    "sfx_sk_bigarrow": ("Medieval/Bow Shoot.wav", 0.7, 0.85, ""),
    "sfx_sk_holydash": ("Magic/Holy Missile.wav", 0.9, 1.0, ""),
    "sfx_sk_lightchain": ("Motions and Impacts/Swoosh Thunder.wav", 1.0, 1.0, ""),
    "sfx_sk_purge": ("Magic/Magic Seal.wav", 1.1, 1.0, ""),
    "sfx_sk_sanctum": ("Jingles & Stingers/Full Heal.wav", 1.3, 1.0, ""),
    "sfx_sk_corpsestep": ("Horror/Wind Of Rotting.wav", 0.8, 1.2, ""),
    "sfx_sk_curse": ("Horror/It Laughs At You.wav", 1.2, 1.0, ""),
    # 고유 소리가 없던 기술
    "sfx_sk_slam": ("Motions and Impacts/Impact Vox Hammer.wav", 0.9, 1.0, ""),
    "sfx_sk_pillar": ("Magic/Fire Attack.wav", 1.0, 0.9, ""),
    "sfx_sk_martyr": ("Magic/Resurrection.wav", 1.3, 1.0, ""),
    "sfx_sk_corpseboom": ("Hollywood/Mega Bomb.wav", 1.0, 1.1, ""),
    "sfx_sk_bonevolley": ("Hollywood/Knife Kills.wav", 0.6, 1.15, ""),
    # 추가 무기 종류의 무기 기술 (wtech.gd, 2026-12-09). 자주 나오니 짧게
    "sfx_wt_katana": ("Medieval/Weapon Whoosh.wav", 0.45, 1.15, ""),
    "sfx_wt_flail": ("Motions and Impacts/Impact Metal Hatch.wav", 0.6, 0.9, "peak"),
    "sfx_wt_halberd": ("Motions and Impacts/Impact Axe Fall.wav", 0.6, 0.95, "peak"),
    "sfx_wt_gauntlet": ("Hollywood/Karate Punch.wav", 0.4, 1.0, "peak"),
    "sfx_wt_rod": ("Community Requests/Rolling Thunder.wav", 0.7, 1.2, ""),
    "sfx_wt_crystal": ("Magic/Ice Attack.wav", 0.6, 1.2, ""),
    "sfx_wt_lantern": ("Community Requests/Molotov.wav", 0.7, 1.0, ""),
    "sfx_wt_scroll": ("Sci-Fi/Phase Missile.wav", 0.9, 0.85, ""),
    "sfx_wt_recurve": ("Medieval/Bow Shoot.wav", 0.4, 1.2, ""),
    "sfx_wt_javelin": ("Motions and Impacts/Whoosh Medieval.wav", 0.5, 0.9, ""),
    "sfx_wt_blowgun": ("Retro/Slide.wav", 0.3, 1.4, ""),
    "sfx_wt_chakram": ("Motions and Impacts/Swoosh Machines.wav", 0.6, 1.1, ""),
    "sfx_wt_morningstar": ("Magic/Holy Missile.wav", 0.7, 0.9, ""),
    "sfx_wt_towershield": ("Medieval/Shield Block.wav", 0.5, 0.85, "peak"),
    "sfx_wt_censer": ("Magic/Holy Healing.wav", 0.8, 1.1, ""),
    "sfx_wt_holysword": ("Medieval/Metal Twang.wav", 0.5, 1.0, ""),
    "sfx_wt_bonewand": ("Hollywood/Knife Kills.wav", 0.45, 1.3, ""),
    "sfx_wt_soulchain": ("Steampunk/Crack Turn.wav", 0.6, 0.9, ""),
    "sfx_wt_urn": ("Magic/Necromantic Healing.wav", 0.8, 1.0, ""),
    "sfx_wt_doll": ("Horror/Pain Glitch.wav", 0.7, 1.0, ""),
    # 판 중 레벨 업 징글 (예전 sfx_levelup 대신, main._on_level이 sfx.skill("lvup", "levelup")로 부른다)
    "sfx_lvup": ("Jingles & Stingers/Level Up.wav", 2.0, 1.0, ""),
    # 기술 각성 여진
    "sfx_awk": ("Motions and Impacts/Whoosh Gong.wav", 1.0, 1.2, ""),
}


def main():
    args = [a for a in sys.argv[1:] if a != "--all"]
    if not args:
        print(__doc__)
        sys.exit(1)
    root = os.path.expanduser(args[0])
    redo = "--all" in sys.argv
    made, miss = [], []
    for name, (rel, max_len, pitch, mode) in PICK.items():
        dst = os.path.join(OUT, name + ".wav")
        if not redo and os.path.exists(dst):
            continue
        src = os.path.join(root, rel)
        if not os.path.exists(src):
            miss.append(f"{name} ({rel})")
            continue
        y = make(decode(src), None, max_len, pitch, mode)
        wavfile.write(dst, R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
        made.append(f"{name} {len(y) / R:.2f}s <- {rel}")
    print("\n".join(made))
    print(f"만듦 {len(made)}개, 없음 {len(miss)}개 {miss}")


if __name__ == "__main__":
    main()
