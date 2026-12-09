#!/usr/bin/env python3
"""기술마다 다른 효과음을 Sonniss GDC 무료 묶음에서 잘라 godot/assets/audio/sfx_<키>.wav 로 만든다.

사용: python3 tools/make_sfx_skills.py <묶음 폴더> [<묶음 폴더> ...] [--all]
  예: python3 tools/make_sfx_skills.py ~/IdeaProjects/Sonniss.com-GDC2026-GameAudioBundle1of5 <2편 압축을 푼 폴더>
- 자르는 방법은 make_sfx_real.py와 같다(모노 44.1kHz, 앞 무음 제거, 끝 페이드, -1dB).
- 새 이름(sfx_sk_*, sfx_ult_*, sfx_wt_*, sfx_full_*)만 쓴다. 기존 공용 효과음은 건드리지 않는다.
- 게임에서는 sfx.gd의 skill(키, 대체 키)이 이 파일을 쓰고, 없으면 대체 키의 기존 소리를 쓴다.
"""
import os, sys
import numpy as np
from scipy.io import wavfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_sfx_real import find, decode, make, OUT, R  # noqa: E402

# 출력 이름: (원본 이름 앞부분, 조각 번호 또는 None, 최대 길이 초, 높낮이 배율, 모드)
PICK = {
    # 전사 기술 / 궁극기
    "sfx_sk_bash": ("WEAPArmr_Metal Shield Spin", None, 0.6, 1.0, "peak"),
    "sfx_sk_whirl": ("METLMisc_Metal, Slow Whoosh, Rattle", 0, 0.9, 1.1, ""),
    "sfx_sk_warcry": ("VOXMale_Male Adventurer, Active Yell", None, 1.2, 1.0, ""),
    "sfx_ult_quake": ("GORESplt_Gore Designed Transient Heavy Impact", None, 1.6, 0.8, ""),
    # 마법사
    "sfx_sk_blink": ("Vibrato Impact Snap Spin Transition", None, 0.7, 1.0, ""),
    "sfx_sk_ball": ("UIAlert_Collect Scifi Futuristic Electronic Bass", None, 1.0, 1.0, ""),
    "sfx_sk_prison": ("ice, block of ice crushed", None, 1.0, 1.0, ""),
    "sfx_ult_meteor": ("AEROJet_Blast Off Clean", None, 1.8, 0.9, ""),
    # 엘프
    "sfx_sk_vault": ("Woosh Debris", None, 0.6, 1.0, ""),
    "sfx_sk_snipe": ("Arrow Hit Rattle", None, 0.6, 1.0, ""),
    "sfx_sk_vines": ("WOODFric_Wood Shaker", None, 0.8, 1.0, ""),
    "sfx_ult_storm": ("WINDDsgn_EXT, Eye Of The Storm", None, 2.0, 1.0, ""),
    # 성전사
    "sfx_sk_nova": ("MAGMisc_Magic Christmas Bells", None, 1.2, 1.0, ""),
    "sfx_sk_taunt": ("VOXMale_Warrior Opponent Attack", None, 1.0, 0.9, ""),
    "sfx_sk_release": ("MAGShim_Shimmer Loop Small Bell", None, 1.2, 0.85, ""),
    "sfx_ult_divine": ("magic, energy flow, astonishment", None, 2.0, 1.0, ""),
    # 네크로맨서
    "sfx_sk_harvest": ("DSGNEthr_Jumpscare Vocal Aggressive Whisper", None, 1.0, 1.0, ""),
    "sfx_sk_plague": ("magic, action gesture, evil presence", None, 1.3, 1.0, ""),
    "sfx_sk_golem": ("WOODImpt_Wooden Hit, Dark, Heavy Hit", None, 1.0, 1.0, ""),
    "sfx_ult_legion": ("UIAlert_Alert Designed Transition Swell Creature", None, 2.0, 1.0, ""),
    # 무기 기술 (wtech.gd)
    "sfx_wt_sword": ("DSGNStngr_Action Deploy Units Sword Slice", None, 0.7, 1.0, ""),
    "sfx_wt_axe": ("METLImpt_METAL SWING HIT", None, 0.6, 1.0, ""),
    "sfx_wt_spear": ("WEAPBlnt_Spear And Stick", 0, 0.3, 1.1, ""),
    "sfx_wt_greatsword": ("WEAPSwrd_Sword Slide Cuts", 0, 0.6, 0.8, ""),
    "sfx_wt_staff": ("magic, energy flow, astral travel", None, 1.0, 1.0, ""),
    "sfx_wt_wand": ("Interface Sci-Fi Ping Down", None, 0.4, 1.0, ""),
    "sfx_wt_orb": ("magic, drone, tension, spellbound", None, 1.2, 1.0, ""),
    "sfx_wt_tome": ("ice, crack, ice block snapping", None, 0.6, 1.0, ""),
    "sfx_wt_shortbow": ("Cofetti Whoosh Pluck Spill", None, 0.6, 1.0, ""),
    "sfx_wt_longbow": ("Impact Cut Sweep", None, 0.6, 1.0, ""),
    "sfx_wt_crossbow": ("MECHLtch_Click Deep Mechanism Latch", None, 0.4, 1.0, ""),
    "sfx_wt_twinblade": ("OBJMisc_Hair Scissor, Snips", None, 0.4, 0.8, ""),
    "sfx_wt_mace": ("METLImpt_Metal Bangs, Metal Hits", 0, 0.5, 1.0, ""),
    "sfx_wt_hammer": ("STORM_Texas Rain Thunder Initial Crash", None, 1.5, 1.0, ""),
    "sfx_wt_lance": ("GLASMvmt_Whoosh Glass Crystal", None, 0.7, 1.0, ""),
    "sfx_wt_sceptre": ("UIMisc_Kalimba 3 Up", None, 1.0, 1.0, ""),
    "sfx_wt_dagger": ("METLImpt_Metal Old File Impact Tap", None, 0.4, 1.3, ""),
    "sfx_wt_scythe": ("WINDInt_Loop Weather Wind Whipping", None, 0.7, 1.2, ""),
    "sfx_wt_skullstaff": ("Cartoon Pops Random Sequence Reverb", None, 0.8, 0.7, ""),
    "sfx_wt_grimoire": ("HMNBrth_Respirator, Specimen Breathing", None, 1.0, 1.0, ""),
    # 자원이 가득 찼을 때 (직업마다)
    "sfx_full_fury": ("VOXFem_Anime, Adult Warrior Breaths", None, 0.8, 0.8, ""),
    "sfx_full_holy": ("DSGNStngr_Power Up Bright", None, 1.2, 0.8, ""),
    "sfx_full_mana": ("MAGAngl_Magic Light Spell", None, 1.2, 1.25, ""),
    "sfx_full_stamina": ("WINDDsgn_Wind, Rush, Whoosh", None, 0.8, 0.8, ""),
    "sfx_full_soul": ("AMBDsgn_Evil Spell Ambience", None, 1.2, 1.0, ""),
    # 직업 기술 개편 (docs/plans/2026-12-09-skill-fx-sound-plan.md): 상태 이상, 이동, 타격, 오라, 새 기술, 카드
    "sfx_st_stun": ("Cartoon Confused Dizzy", None, 0.8, 1.0, ""),
    "sfx_st_freeze": ("ICEBrk_Skill Freeze Whoosh Break Impact", None, 0.8, 1.0, ""),
    "sfx_st_shatter": ("ice, crack, ice block snapping", None, 0.6, 1.0, ""),
    "sfx_st_slow": ("ice, crack, ice block snapping", None, 0.3, 1.4, ""),
    "sfx_st_burn": ("FIREWhsh_Whoosh Fire Deep Growl", None, 0.7, 1.0, ""),
    "sfx_st_poison": ("Cartoon Bubbles Short", None, 0.6, 0.8, ""),
    "sfx_st_curse": ("magic, action gesture, evil presence", None, 0.9, 1.2, ""),
    "sfx_st_root": ("Woosh Debris", None, 0.5, 0.8, ""),
    "sfx_mv_blink": ("magic, energy flow, astral travel", None, 0.6, 1.2, ""),
    "sfx_mv_dash": ("WINDDsgn_Wind, Rush, Whoosh", None, 0.5, 1.1, ""),
    "sfx_mv_roll": ("Cartoon Pull Swoosh Readout", None, 0.5, 1.0, ""),
    "sfx_hit_pierce": ("GLASMvmt_Whoosh Glass Crystal Fragments", None, 0.5, 1.0, ""),
    "sfx_hit_knock": ("FGHTImpt_Combat Punch Impact", None, 0.4, 0.9, "peak"),
    "sfx_hit_heavy": ("EffectiveTrailer_Booms_Vol2_011", None, 1.0, 1.0, ""),
    "sfx_au_rage": ("CREAHmn_Designed Orc Male Attack Long Heavy Hit Charged Up", None, 1.0, 1.0, ""),
    "sfx_au_heal": ("MAGAngl_Magic Light Spell Enchantment Potion", None, 0.9, 1.0, ""),
    "sfx_au_power": ("DSGNStngr_Power Up Bright Positive", None, 1.0, 1.0, ""),
    "sfx_au_shield": ("WEAPArmr_Metal Shield Spin", None, 0.6, 1.25, "peak"),
    "sfx_sk_hook": ("WEAPWhip_WHIP Snap Crack", None, 0.6, 1.0, ""),
    "sfx_sk_combo": ("METLFric_SWING SCRAPE Swift Melee Weapon Swing", None, 0.4, 1.1, ""),
    "sfx_sk_execute": ("METLImpt_METAL SWING HIT", None, 0.8, 0.8, ""),
    "sfx_sk_chain": ("ELECMisc_Impact Electric Tonal", None, 0.8, 1.0, ""),
    "sfx_sk_firewall": ("FIREBurn_Loop Elements Fire Crackling", None, 0.9, 1.0, ""),
    "sfx_sk_blizzard": ("WINDDsgn_EXT, Eye Of The Storm", None, 1.4, 1.2, ""),
    "sfx_sk_gravity": ("magic, drone, tension, spellbound", None, 1.2, 0.8, ""),
    "sfx_sk_missile": ("GAMEMisc_Magic Creation", None, 0.8, 1.0, ""),
    "sfx_sk_rain": ("Cofetti Whoosh Pluck Spill", None, 0.8, 0.9, ""),
    "sfx_sk_trap": ("MECHLtch_Click Deep Mechanism Latch", None, 0.4, 0.9, ""),
    "sfx_sk_wolfking": ("CREABeast_Creature Werewolf Growl", None, 1.2, 1.0, ""),
    "sfx_sk_grove": ("WOODImpt_Hit Blood Spill Splat Wood Impact", None, 0.6, 0.7, ""),
    "sfx_sk_judgment": ("Impact Hit Rapid Chord Reverb", None, 1.0, 1.1, ""),
    "sfx_sk_hammer": ("METLImpt_METAL SWING HIT", None, 0.7, 1.0, ""),
    "sfx_sk_bonewall": ("WEAPBlnt_Spear And Stick", 1, 0.5, 0.8, ""),
    "sfx_sk_drain": ("magic, drone, tension, spellbound", None, 1.0, 1.25, ""),
    "sfx_sk_deadgate": ("DSGNEthr_Jumpscare Vocal Aggressive Whisper", None, 1.0, 0.8, ""),
    "sfx_sk_scythe": ("DSGNStngr_Action Deploy Units Sword Slice", None, 0.7, 0.85, ""),
    "sfx_sk_lich": ("Transition Braam Slow Dark Creepy", None, 1.6, 1.0, ""),
    "sfx_evo": ("Impact Hit Rapid Chord Reverb", None, 1.4, 1.0, ""),
    "sfx_card_open": ("GAMEMisc_Source Card Tarot Deck", None, 0.7, 1.0, ""),
    "sfx_card_pick": ("GAMEMisc_Source Card Tarot Deck", 1, 0.4, 1.15, "peak"),
}


def main():
    dirs = [os.path.expanduser(a) for a in sys.argv[1:]]
    if not dirs:
        print(__doc__)
        sys.exit(1)
    # 이미 있는 파일은 건드리지 않는다(다른 사람이 손본 소리일 수 있다). 모두 다시 만들려면 --all
    redo = "--all" in sys.argv
    dirs = [d for d in dirs if d != os.path.expanduser("--all")]
    cache, made, miss = {}, [], []
    for name, (src, seg, max_len, pitch, mode) in PICK.items():
        if not redo and os.path.exists(os.path.join(OUT, name + ".wav")):
            continue
        path = find(dirs, src)
        if path is None:
            miss.append(f"{name} ({src})")
            continue
        if path not in cache:
            cache[path] = decode(path)
        try:
            y = make(cache[path], seg, max_len, pitch, mode)
        except IndexError:
            y = make(cache[path], None, max_len, pitch, mode)
        wavfile.write(os.path.join(OUT, name + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
        made.append(f"{name} {len(y) / R:.2f}s <- {os.path.basename(path)[:60]}")
    print("\n".join(made))
    print(f"만듦 {len(made)}개, 없음 {len(miss)}개")
    for m in miss:
        print("  없음:", m)


if __name__ == "__main__":
    main()
