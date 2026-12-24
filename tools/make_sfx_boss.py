#!/usr/bin/env python3
"""보스 등장 소리를 만든다 (2026-12-25 "보스 등장을 더 인상 깊게, 효과음 더").

원본: Sonniss GDC 2026 묶음 1·2(로열티 프리, 상업 사용 가능) + Ovani 스타터 팩 Vol.1. 여러 녹음을 겹친다.
  sfx_boss_alarm    경고 사이렌 (등장 예고)
  sfx_boss_rise     낮게 차오르는 소리 (예고 동안)
  sfx_boss_land     착지 (폭발 + 돌 부스러기 + 묵직한 타격)
  sfx_boss_roar_N   보스마다 다른 포효 (0 해골왕, 1 도살자, 2 거미 여왕, 3 서리 리치, 4 화염 골렘, 5 마왕)
  sfx_boss_phase    단계 전환
  sfx_boss_down     보스 쓰러짐
  sfx_mid_warn      중간 보스 등장

사용: python3 tools/make_sfx_boss.py <원본 폴더> [<원본 폴더> ...]
  예: python3 tools/make_sfx_boss.py ~/Downloads/Sonniss.com-GDC2026-GameAudioBundle1of5 <묶음 2에서 푼 폴더> <Ovani 푼 폴더>
필요: ffmpeg, numpy, scipy (tools/make_sfx_real.py의 함수를 쓴다)
"""
import os, sys
import numpy as np
from scipy.io import wavfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_sfx_real import find, decode, make, R, OUT  # noqa: E402
from make_sfx_mdie import mix  # noqa: E402

SRC = {
    "alarm": "EffectiveTrailer_Alarms_Vol2_HalfNotes_003",
    "alarm_q": "EffectiveTrailer_Alarms_Vol2_QuarterNotes_013",
    "braam": "Transition Braam Slow Dark",
    "evil": "magic, action gesture, evil presence",
    "spell": "AMBDsgn_Evil Spell Ambience",
    "drop_slow": "DSGNBass_Bass Drop & Downer Slow 10",
    "drop_fast": "DSGNBass_Bass Drop & Downer Fast 16",
    "rattle_down": "DSGNBass_Rattling Downer 3",
    "boom_a": "EffectiveTrailer_Booms_Vol2_075",
    "boom_b": "EffectiveTrailer_Booms_Vol2_214",
    "boom_c": "EffectiveTrailer_Booms_Vol2_011",
    "debris": "Woosh Debris",
    "redwood": "Impact Redwood",
    "cut": "Impact Cut Sweep",
    "seabeast": "CREAMnstr_Designed Sea Beast",
    "wolf": "CREABeast_Creature Werewolf Growl",
    "orc": "CREAHmn_Designed Orc Male Attack",
    "tentacle": "DSGNMisc_Misc Monster Tentacle",
    "raptor": "ANMLRept_Raptor Flair",
    "trex": "ANMLRept_T Rex",
    "herb": "ANMLRept_Large Herbivore Roar",
    "firegrowl": "FIREWhsh_Whoosh Fire Deep Growl",
    "ice": "ice, surface cracking",
    "laugh": "It Laughs At You",
    "gong": "Whoosh Gong",
    "vox": "Impact Vox Hammer",
    "thunder": "Swoosh Thunder",
    "chord": "Impact Hit Rapid Chord Reverb",
}

# 이름: [(원본, 조각, 길이 초, 높낮이, 시작 모드, 섞는 크기, 늦게 시작 초)]
SOUNDS = {
    "sfx_boss_alarm": [("alarm", None, 2.3, 1.0, "", 1.0, 0.0), ("drop_slow", None, 2.2, 0.9, "", 0.45, 0.0)],
    "sfx_boss_rise": [("braam", None, 2.6, 0.9, "", 1.0, 0.0), ("evil", None, 2.2, 0.8, "", 0.5, 0.2), ("spell", None, 2.4, 1.0, "", 0.3, 0.0)],
    "sfx_boss_land": [("boom_a", None, 2.2, 0.9, "", 1.0, 0.0), ("redwood", None, 1.4, 0.8, "peak", 0.9, 0.0), ("debris", None, 1.8, 0.9, "", 0.6, 0.06),
                      ("thunder", None, 2.0, 0.8, "peak", 0.4, 0.02)],
    "sfx_boss_roar_0": [("seabeast", None, 2.4, 0.7, "", 1.0, 0.0), ("tentacle", None, 1.8, 0.8, "", 0.4, 0.1), ("gong", None, 2.4, 0.8, "peak", 0.35, 0.0)],
    "sfx_boss_roar_1": [("wolf", None, 2.6, 0.72, "", 1.0, 0.0), ("orc", None, 2.2, 0.7, "", 0.8, 0.15), ("boom_b", None, 1.6, 1.0, "", 0.35, 0.0)],
    "sfx_boss_roar_2": [("raptor", None, 2.0, 1.1, "", 1.0, 0.0), ("tentacle", None, 1.6, 1.35, "", 0.6, 0.05), ("seabeast", None, 1.6, 1.5, "", 0.4, 0.2)],
    "sfx_boss_roar_3": [("evil", None, 2.6, 1.0, "", 0.9, 0.0), ("ice", None, 1.8, 0.9, "", 0.7, 0.1), ("laugh", None, 2.4, 0.8, "", 0.6, 0.3)],
    "sfx_boss_roar_4": [("firegrowl", None, 2.4, 0.8, "", 1.0, 0.0), ("herb", None, 2.6, 0.7, "", 0.9, 0.1), ("boom_c", None, 1.8, 0.9, "", 0.4, 0.0)],
    "sfx_boss_roar_5": [("trex", None, 2.8, 0.68, "", 1.0, 0.0), ("laugh", None, 2.6, 0.62, "", 0.6, 0.5), ("evil", None, 2.4, 0.7, "", 0.4, 0.0),
                        ("gong", None, 2.4, 0.6, "peak", 0.3, 0.0)],
    "sfx_boss_phase": [("chord", None, 1.8, 0.75, "", 0.9, 0.0), ("drop_fast", None, 1.4, 1.0, "", 0.8, 0.0), ("vox", None, 1.6, 0.85, "peak", 0.7, 0.0)],
    "sfx_boss_down": [("rattle_down", None, 2.6, 1.0, "", 0.8, 0.1), ("boom_c", None, 2.4, 0.8, "", 1.0, 0.0), ("cut", None, 1.8, 0.8, "", 0.5, 0.0),
                      ("debris", None, 1.8, 0.75, "", 0.5, 0.3)],
    "sfx_mid_warn": [("alarm_q", None, 1.3, 1.1, "", 0.9, 0.0), ("wolf", None, 1.4, 1.0, "", 0.7, 0.1), ("vox", None, 1.2, 1.0, "peak", 0.5, 0.0)],
}


def main():
    dirs = [os.path.expanduser(a) for a in sys.argv[1:]]
    if not dirs:
        print(__doc__)
        sys.exit(1)
    cache, made, miss = {}, [], set()
    for name, layers in SOUNDS.items():
        parts = []
        for key, seg, ln, pitch, mode, gain, delay in layers:
            path = find(dirs, SRC[key])
            if path is None:
                miss.add(SRC[key])
                continue
            if path not in cache:
                cache[path] = decode(path)
            parts.append((make(cache[path], seg, ln, pitch, mode), delay, gain))
        if not parts:
            continue
        y = mix(parts)
        wavfile.write(os.path.join(OUT, name + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
        made.append("%s %.2fs (층 %d/%d)" % (name, len(y) / R, len(parts), len(layers)))
    print("\n".join(made))
    print("만듦 %d개" % len(made))
    for m in sorted(miss):
        print("  없음:", m)


if __name__ == "__main__":
    main()
