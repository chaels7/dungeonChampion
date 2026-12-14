#!/usr/bin/env python3
"""기술마다 실감나는 소리 층 (2026-12-14 "스킬마다의 소리도 더 골라서 실감나게").

기술 60개마다 그 기술이 하는 일에 맞는 녹음 두 개를 골라 섞어 sfx_skr_<기술>.wav 를 만든다.
예: 화염 장벽 = 불 휘몰아침 + 장작 타는 소리, 눈보라 = 우박 + 몰아치는 바람, 해골 골렘 = 거대 짐승 포효 + 쿵.
기존 기술 소리(sfx_sk_*, sfx_skx_*)는 건드리지 않고 그 위에 겹친다(actives.try_cast가 sfx.layer("skr_" + id)).
원본: Ovani Sound FX Starter Pack Vol.1, Sonniss GDC 2026 묶음 1·2 (로열티 프리, 상업 사용 가능).

사용: python3 tools/make_sfx_skr.py <원본 폴더> [<원본 폴더> ...]
  예: unzip ~/Downloads/Sound_FX_Starter_Pack_Vol._1.zip -d /tmp/ov
      unzip -j ~/Downloads/Sonniss.com-GDC2026-GameAudioBundle2of5.zip '*.wav' -d /tmp/s2
      python3 tools/make_sfx_skr.py /tmp/ov ~/Downloads/Sonniss.com-GDC2026-GameAudioBundle1of5 /tmp/s2
"""
import os, sys
import numpy as np
from scipy.io import wavfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_sfx_real import find, decode, make, R, OUT  # noqa: E402

# 기술: [(원본 이름 앞부분, 최대 길이 초, 높낮이, 모드, 크기, 늦게 시작 초), ...]
MIX = {
    # 전사
    "bash": [("WEAPArmr_Metal Shield Spin", 0.5, 1.0, "peak", 0.8, 0.0), ("Shield Block", 0.5, 0.9, "peak", 1.0, 0.08)],
    "hook": [("WEAPWhip_WHIP Snap Crack", 0.4, 0.9, "peak", 0.9, 0.0), ("EQUISprt_Climbing Gear, Flicking Carabiner", 0.5, 0.8, "", 0.8, 0.05)],
    "rift": [("Earth Attack", 0.9, 0.9, "", 1.0, 0.0), ("ice, surface cracking, fissure", 0.8, 0.6, "", 0.7, 0.05)],
    "parry": [("Parry", 0.5, 1.0, "peak", 1.0, 0.0), ("METLImpt_Metal Old File Impact", 0.4, 0.9, "peak", 0.6, 0.02)],
    "whirl": [("METLFric_SWING SCRAPE Swift Melee", 0.7, 1.0, "", 1.0, 0.0), ("WINDDsgn_Wind, Rush, Whoosh", 0.9, 1.2, "", 0.6, 0.0)],
    "slam": [("EffectiveTrailer_Booms_Vol2_011", 1.0, 1.0, "peak", 1.0, 0.0), ("Earth Attack", 0.8, 0.8, "", 0.7, 0.0)],
    "bloodlust": [("CREABeast_Creature Werewolf Growl", 0.9, 1.15, "", 0.9, 0.0), ("Force Armor", 0.7, 0.9, "", 0.6, 0.05)],
    "combo": [("FGHTImpt_4 x Punch, Body", 0.7, 1.0, "", 1.0, 0.0), ("WEAPSwrd_Sword Slide Cuts", 0.4, 1.1, "", 0.6, 0.05)],
    "warcry": [("VOXMale_Male Adventurer, Active Yell", 0.9, 0.9, "", 1.0, 0.0), ("Whoosh Gong", 1.0, 0.8, "", 0.5, 0.05)],
    "berserk": [("CREAHmn_Designed Orc Male Attack", 0.9, 1.0, "", 1.0, 0.0), ("Power Up", 0.8, 0.85, "", 0.5, 0.0)],
    "execute": [("SWSH_SWING IMPACTS Quick Heavy", 0.6, 0.9, "", 1.0, 0.0), ("GORESplt_Gore Designed Transient", 0.6, 0.9, "peak", 0.8, 0.12)],
    "banner": [("Whoosh Medieval", 0.6, 0.9, "", 0.8, 0.0), ("Impact Redwood", 0.6, 0.85, "peak", 1.0, 0.18)],
    # 마법사
    "blink": [("Phase Missile", 0.6, 1.2, "", 0.9, 0.0), ("Vibrato Impact Snap Spin Transition", 0.6, 1.1, "", 0.7, 0.0)],
    "firewall": [("FIREWhsh_Whoosh Fire Deep Growl", 1.0, 1.0, "", 1.0, 0.0), ("FIREBurn_Loop Elements Fire Crackling", 1.2, 1.0, "", 0.8, 0.1)],
    "manashield": [("Magic Seal", 0.8, 1.0, "", 1.0, 0.0), ("Analog Shield Gen Loop", 0.8, 1.1, "", 0.6, 0.05)],
    "iceslide": [("ICEBrk_Skill Freeze Whoosh Break", 0.8, 1.0, "", 1.0, 0.0), ("Slide", 0.6, 1.0, "", 0.6, 0.0)],
    "ball": [("Swoosh Thunder", 0.8, 1.0, "", 1.0, 0.0), ("ELECMisc_Impact Electric", 0.7, 1.0, "", 0.8, 0.1)],
    "chain": [("STORM_Texas Rain Thunder Initial Crash", 0.9, 1.15, "peak", 1.0, 0.0), ("Swoosh Thunder", 0.6, 1.2, "", 0.6, 0.0)],
    "pillar": [("Molotov", 0.8, 0.9, "", 1.0, 0.0), ("FIREWhsh_Whoosh Fire Deep Growl", 0.9, 1.1, "", 0.8, 0.05)],
    "missile": [("Phase Missile", 0.6, 1.0, "", 1.0, 0.0), ("magic, energy flow, astral travel", 0.7, 1.2, "", 0.6, 0.0)],
    "prison": [("ice, block of ice crushed", 0.8, 1.0, "", 1.0, 0.0), ("ICEBrk_Skill Freeze Whoosh Break", 0.7, 0.8, "", 0.7, 0.05)],
    "blizzard": [("Hail Storm Loop", 1.2, 1.0, "", 0.9, 0.0), ("WINDInt_Loop Weather Wind Whipping", 1.2, 1.0, "", 0.8, 0.0)],
    "overload": [("Channel Power Up Loop", 0.9, 1.0, "", 0.8, 0.0), ("ELECMisc_Impact Electric", 0.7, 0.9, "", 1.0, 0.3)],
    "gravity": [("Wormhole Drive", 1.1, 1.0, "", 1.0, 0.0), ("DSGNBass_Bass Drop & Downer Slow 07", 1.0, 1.0, "", 0.7, 0.0)],
    # 엘프
    "vault": [("Woosh Debris", 0.6, 1.1, "", 1.0, 0.0), ("Jump", 0.4, 1.0, "", 0.6, 0.0)],
    "windwalk": [("WINDDsgn_Wind, Rush, Whoosh", 0.9, 1.1, "", 1.0, 0.0), ("Air Attack", 0.6, 1.1, "", 0.7, 0.05)],
    "bombtrap": [("Mechanism Open Close", 0.5, 1.0, "", 0.9, 0.0), ("MECHLtch_Click Deep Mechanism", 0.4, 1.0, "peak", 0.8, 0.15)],
    "shadowroll": [("Woosh Sweep Slide", 0.6, 0.9, "", 1.0, 0.0), ("CLOTHFlp_Action Inventory Open Flip Cloth", 0.5, 1.0, "", 0.7, 0.0)],
    "snipe": [("Pulse Sniper", 0.8, 1.0, "peak", 1.0, 0.0), ("Bow Shoot", 0.5, 0.8, "", 0.7, 0.0)],
    "arrowrain": [("Bow Shoot", 0.5, 1.0, "", 0.9, 0.0), ("Hail Storm Loop", 1.0, 1.3, "", 0.7, 0.2)],
    "poisonarrow": [("Bow Shoot", 0.5, 1.05, "", 0.9, 0.0), ("Acid Attack", 0.8, 1.0, "", 0.9, 0.1)],
    "bigarrow": [("Bow Shoot", 0.6, 0.7, "", 1.0, 0.0), ("Mini Rocket Shot", 0.8, 0.9, "", 0.8, 0.03)],
    "vines": [("Earth Attack", 0.8, 1.25, "", 0.8, 0.0), ("WOODFric_Wood Shaker", 0.9, 0.9, "", 0.9, 0.05)],
    "wolfking": [("CREABeast_Creature Werewolf Growl", 1.0, 1.0, "", 1.0, 0.0), ("ANMLDog_Dog Barks, Multiple", 0.9, 0.9, "", 0.6, 0.2)],
    "hawkeye": [("Winged Chaser", 0.9, 1.0, "", 1.0, 0.0), ("TOONMisc_Bird Flutes", 0.8, 1.0, "", 0.5, 0.1)],
    "grove": [("MAGAngl_Magic Light Spell", 1.0, 0.9, "", 1.0, 0.0), ("Rain Forest Loop", 1.2, 1.0, "", 0.6, 0.0)],
    # 성전사
    "nova": [("Impact Hit Rapid Chord Reverb", 0.9, 1.0, "", 1.0, 0.0), ("Whoosh Gong", 1.0, 1.0, "", 0.7, 0.0)],
    "holydash": [("Whoosh Medieval", 0.6, 1.0, "", 1.0, 0.0), ("Holy Missile", 0.7, 1.0, "", 0.8, 0.05)],
    "lightchain": [("EQUISprt_Climbing Gear, Flicking Carabiner", 0.5, 1.0, "", 0.8, 0.0), ("MAGAngl_Magic Light Spell", 0.8, 1.1, "", 0.9, 0.05)],
    "hammerthrow": [("Weapon Whoosh", 0.5, 0.85, "", 0.9, 0.0), ("Hammer Fall", 0.6, 1.0, "peak", 1.0, 0.25)],
    "taunt": [("VOXMale_Warrior Opponent Attack", 0.6, 0.85, "", 1.0, 0.0), ("Shield Block", 0.5, 0.9, "peak", 0.8, 0.1)],
    "judgment": [("STORM_Texas Rain Thunder Initial Crash", 1.0, 0.95, "peak", 1.0, 0.0), ("Whoosh Gong", 1.0, 1.1, "", 0.7, 0.0)],
    "reflect": [("Force Armor", 0.7, 1.1, "", 1.0, 0.0), ("Interface Accept Glassy Snap", 0.4, 0.8, "", 0.6, 0.05)],
    "purge": [("Holy Healing", 0.9, 1.0, "", 1.0, 0.0), ("DSGNStngr_Power Up Bright Positive", 0.9, 1.0, "", 0.7, 0.0)],
    "release": [("Resurrection", 1.0, 1.1, "", 1.0, 0.0), ("Whoosh Gong", 1.0, 0.9, "", 0.8, 0.1)],
    "guardian": [("Force Armor", 0.8, 0.9, "", 1.0, 0.0), ("MAGMisc_Magic Christmas Bells", 0.9, 1.0, "", 0.5, 0.05)],
    "sanctum": [("Holy Healing", 1.0, 0.9, "", 1.0, 0.0), ("MAGShim_Shimmer Loop Small Bell", 1.0, 1.0, "", 0.6, 0.0)],
    "martyr": [("Whoosh Gong", 1.1, 0.8, "", 1.0, 0.0), ("Full Heal", 0.9, 0.9, "", 0.7, 0.1)],
    # 네크로맨서
    "harvest": [("Necromantic Healing", 0.9, 1.0, "", 1.0, 0.0), ("Wind Of Rotting", 0.9, 1.0, "", 0.7, 0.0)],
    "corpseboom": [("EXPLDsgn_Explosion Small Blast Enemy Death Crunchy", 0.8, 0.9, "peak", 1.0, 0.0), ("GORESplt_Gore Designed Transient", 0.6, 0.85, "peak", 0.8, 0.02)],
    "bonewall": [("WOODImpt_Wooden Hit, Dark, Heavy Hit", 0.7, 0.9, "peak", 1.0, 0.0), ("WEAPBlnt_Spear And Stick Impact", 0.5, 0.8, "", 0.7, 0.08)],
    "corpsestep": [("DSGNMisc_Misc Monster Tentacle", 0.7, 1.1, "", 1.0, 0.0), ("Woosh Debris", 0.5, 0.8, "", 0.6, 0.0)],
    "plague": [("Gore And Larvae Loop", 1.0, 1.0, "", 0.9, 0.0), ("Acid Attack", 0.8, 0.85, "", 0.9, 0.0)],
    "bonevolley": [("WEAPBlnt_Spear And Stick Impact", 0.5, 1.1, "", 1.0, 0.0), ("Knife Kills", 0.4, 1.2, "", 0.7, 0.06)],
    "drain": [("Necromantic Attack", 0.8, 0.95, "", 1.0, 0.0), ("magic, action gesture, evil presence", 0.9, 1.0, "", 0.7, 0.05)],
    "curse": [("DSGNEthr_Jumpscare Vocal Aggressive Whisper", 0.8, 1.0, "", 0.9, 0.0), ("It Laughs At You", 0.9, 0.9, "", 0.6, 0.1)],
    "golem": [("ANMLRept_Large Herbivore Roar", 1.2, 0.8, "", 1.0, 0.0), ("EffectiveTrailer_Booms_Vol2_075", 1.0, 0.9, "peak", 0.8, 0.0)],
    "scythe": [("METLFric_SWING SCRAPE Swift Melee", 0.6, 0.8, "", 1.0, 0.0), ("Wind Of Rotting", 0.8, 1.1, "", 0.6, 0.0)],
    "lich": [("Ghost Cantata", 1.2, 0.9, "", 0.9, 0.0), ("Transition Braam Slow Dark Creepy", 1.2, 1.0, "", 0.8, 0.0)],
    "deadgate": [("Reality Rift", 1.1, 0.9, "", 1.0, 0.0), ("Nightmare Loop", 1.2, 1.0, "", 0.6, 0.0)],
}


def main():
    dirs = [os.path.expanduser(a) for a in sys.argv[1:]]
    if not dirs:
        print(__doc__)
        sys.exit(1)
    cache, made, miss = {}, [], []
    for sid, parts in MIX.items():
        layers = []
        for src, ln, pitch, mode, gain, delay in parts:
            path = find(dirs, src)
            if path is None:
                miss.append("%s (%s)" % (sid, src))
                continue
            if path not in cache:
                cache[path] = decode(path)
            y = make(cache[path], None, ln, pitch, mode) * gain
            layers.append(np.concatenate([np.zeros(int(R * delay), np.float32), y.astype(np.float32)]))
        if not layers:
            continue
        n = max(len(y) for y in layers)
        out = np.zeros(n, np.float32)
        for y in layers:
            out[: len(y)] += y
        pk = float(np.max(np.abs(out))) or 1.0
        out = out / pk * 0.89  # 정점 -1 dB
        name = "sfx_skr_" + sid
        assert name.startswith("sfx_skr_")
        wavfile.write(os.path.join(OUT, name + ".wav"), R, (np.clip(out, -1, 1) * 32767).astype(np.int16))
        made.append("%s %.2fs (%d겹)" % (name, n / R, len(layers)))
    print("\n".join(made))
    print("만듦 %d개, 빠진 원본 %d개" % (len(made), len(miss)))
    for m in miss:
        print("  없음:", m)


if __name__ == "__main__":
    main()
