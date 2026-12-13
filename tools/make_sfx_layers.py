#!/usr/bin/env python3
"""기술·기본 공격·궁극기에 겹치는 소리 층 (2026-12-13 "스킬과 기본기 효과음을 풍성하고 실감나게").

기술마다 고유 소리(sfx_sk_*)는 그대로 두고, 그 위에 겹칠 층을 만든다:
- sfx_cl_<직업>_N   직업 시전음(기술을 쓸 때마다): 전사 칼바람, 마법사 마력, 엘프 바람·활, 성전사 성가, 네크로맨서 사령
- sfx_vo_<직업>_N   기합(전사, 엘프만. 가끔)
- sfx_imp_<직업>_N  기술 타격음(시전 0.12초 뒤)
- sfx_ba_<종류>_N   기본 공격: 검격 타격, 활 시위·화살 꽂힘, 원소 구(불·얼음·번개), 망치, 뼈창, 해골 일으키기
- sfx_ul_<직업>_N   궁극기 덧소리
원본: Ovani Sound FX Starter Pack Vol.1, Sonniss GDC 2026 묶음 1·2 (모두 로열티 프리, 상업 사용 가능).
게임에서는 sfx.layer(키)로 부르고, 파일이 없으면 조용히 건너뛴다.

사용: python3 tools/make_sfx_layers.py <원본 폴더> [<원본 폴더> ...]
  예: unzip ~/Downloads/Sound_FX_Starter_Pack_Vol._1.zip -d /tmp/ov
      unzip -j ~/Downloads/Sonniss.com-GDC2026-GameAudioBundle2of5.zip '*.wav' -d /tmp/s2
      python3 tools/make_sfx_layers.py /tmp/ov ~/Downloads/Sonniss.com-GDC2026-GameAudioBundle1of5 /tmp/s2
"""
import os, sys
import numpy as np
from scipy.io import wavfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_sfx_real import find, decode, make, R, OUT  # noqa: E402

# 출력 이름: (원본 이름 앞부분, 조각, 최대 길이 초, 높낮이, 모드, 크기 배율)
PICK = {
    # 직업 시전음
    "sfx_cl_warrior_1": ("DSGNStngr_Action Deploy Units Sword Slice", None, 0.55, 1.0, "", 1.0),
    "sfx_cl_warrior_2": ("Weapon Whoosh", None, 0.45, 0.9, "", 1.0),
    "sfx_cl_mage_1": ("Magic Seal", None, 0.6, 1.15, "", 1.0),
    "sfx_cl_mage_2": ("magic, energy flow, astonishment", None, 0.7, 1.1, "", 1.0),
    "sfx_cl_elf_1": ("Air Attack", None, 0.5, 1.2, "", 1.0),
    "sfx_cl_elf_2": ("Bow Shoot", None, 0.45, 1.1, "", 1.0),
    "sfx_cl_paladin_1": ("Holy Missile", None, 0.6, 1.1, "", 1.0),
    "sfx_cl_paladin_2": ("Impact Hit Rapid Chord Reverb", None, 0.8, 1.15, "", 1.0),
    "sfx_cl_necromancer_1": ("Necromantic Attack", None, 0.6, 1.0, "", 1.0),
    "sfx_cl_necromancer_2": ("magic, action gesture, evil presence", None, 0.7, 1.0, "", 1.0),
    # 기합
    "sfx_vo_warrior_1": ("VOXMale_Male Adventurer, Active Yell", None, 0.6, 1.0, "", 1.0),
    "sfx_vo_warrior_2": ("VOXMale_Warrior Opponent Attack", None, 0.5, 0.95, "", 1.0),
    "sfx_vo_elf_1": ("VOXFem_Anime, Warrior Elf Princess Aggressive Yell", None, 0.6, 1.0, "", 1.0),
    "sfx_vo_elf_2": ("VOXFem_Anime, Schoolgirl Fight Exhale", None, 0.4, 1.0, "", 1.0),
    # 기술 타격음
    "sfx_imp_warrior_1": ("METLImpt_METAL SWING HIT", None, 0.45, 1.0, "peak", 1.0),
    "sfx_imp_warrior_2": ("Impact Axe Fall", None, 0.45, 1.0, "peak", 1.0),
    "sfx_imp_mage_1": ("ELECMisc_Impact Electric", None, 0.5, 1.1, "", 1.0),
    "sfx_imp_mage_2": ("Fire Attack", None, 0.5, 1.15, "", 1.0),
    "sfx_imp_elf_1": ("Arrow Hit Rattle", None, 0.35, 1.0, "", 1.0),
    "sfx_imp_elf_2": ("Arrow Hit", None, 0.3, 0.95, "peak", 1.0),
    "sfx_imp_paladin_1": ("Hammer Fall", None, 0.5, 1.0, "peak", 1.0),
    "sfx_imp_paladin_2": ("Impact Vox Hammer", None, 0.5, 1.05, "", 1.0),
    "sfx_imp_necromancer_1": ("GORESplt_Gore Designed", None, 0.4, 0.9, "peak", 1.0),
    "sfx_imp_necromancer_2": ("Necromantic Healing", None, 0.5, 0.85, "", 1.0),
    # 기본 공격
    "sfx_ba_slash_1": ("METLImpt_METAL SWING HIT", None, 0.3, 1.1, "peak", 1.0),
    "sfx_ba_slash_2": ("WEAPSwrd_Sword Slide Cuts", 1, 0.3, 1.05, "", 1.0),
    "sfx_ba_slash_3": ("Knife Kills", None, 0.28, 1.2, "", 1.0),
    "sfx_ba_bow_1": ("Bow Shoot", None, 0.32, 1.25, "", 1.0),
    "sfx_ba_bow_2": ("Bow Shoot", None, 0.32, 1.4, "", 1.0),
    "sfx_ba_arrowhit_1": ("Arrow Hit", None, 0.22, 1.15, "peak", 1.0),
    "sfx_ba_arrowhit_2": ("Arrow Hit Rattle", None, 0.25, 1.2, "", 1.0),
    "sfx_ba_orbfire_1": ("Fire Attack", None, 0.35, 1.3, "", 1.0),
    "sfx_ba_orbice_1": ("Ice Attack", None, 0.35, 1.3, "", 1.0),
    "sfx_ba_orbzap_1": ("Swoosh Thunder", None, 0.35, 1.35, "", 1.0),
    "sfx_ba_hammer_1": ("Impact Axe Fall", None, 0.4, 0.9, "peak", 1.0),
    "sfx_ba_hammer_2": ("Hammer Fall", None, 0.4, 1.0, "peak", 1.0),
    "sfx_ba_bone_1": ("Knife Kills", None, 0.3, 1.35, "", 1.0),
    "sfx_ba_raise_1": ("Resurrection", None, 0.7, 1.15, "", 1.0),
    "sfx_ba_raise_2": ("Necromantic Attack", None, 0.6, 0.8, "", 1.0),
    # 궁극기 덧소리
    "sfx_ul_warrior_1": ("Earth Attack", None, 1.2, 0.85, "", 1.0),
    "sfx_ul_mage_1": ("STORM_Texas Rain Thunder Initial Crash", None, 1.6, 1.0, "", 1.0),
    "sfx_ul_elf_1": ("Winged Chaser", None, 1.3, 1.0, "", 1.0),
    "sfx_ul_paladin_1": ("Whoosh Gong", None, 1.4, 0.9, "", 1.0),
    "sfx_ul_necromancer_1": ("Transition Braam Slow Dark", None, 1.8, 1.0, "", 1.0),
}


def main():
    dirs = [os.path.expanduser(a) for a in sys.argv[1:]]
    if not dirs:
        print(__doc__)
        sys.exit(1)
    cache, made, miss = {}, [], []
    for name, (src, seg, ln, pitch, mode, gain) in PICK.items():
        path = find(dirs, src)
        if path is None:
            miss.append("%s (%s)" % (name, src))
            continue
        if path not in cache:
            cache[path] = decode(path)
        try:
            y = make(cache[path], seg, ln, pitch, mode)
        except IndexError:
            y = make(cache[path], None, ln, pitch, mode)
        y = y * gain
        wavfile.write(os.path.join(OUT, name + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
        made.append("%s %.2fs <- %s" % (name, len(y) / R, os.path.basename(path)[:50]))
    print("\n".join(made))
    print("만듦 %d개, 없음 %d개" % (len(made), len(miss)))
    for m in miss:
        print("  없음:", m)


if __name__ == "__main__":
    main()
