#!/usr/bin/env python3
"""몬스터 죽는 소리 묶음(sfx_mdie_<묶음>_1, _2)을 만든다 (2026-12-12 "몬스터마다 다르게").

원본: Sonniss GDC 2026 묶음 1·2(로열티 프리, 상업 사용 가능) + Ovani 스타터 팩 Vol.1.
목소리(비명·으르렁·끼익) + 몸(질척임·뼈·폭발)을 겹친다. 어느 몬스터가 어느 묶음을 쓰는지는 Data.MON_DIE.

사용: python3 tools/make_sfx_mdie.py <원본 폴더> [<원본 폴더> ...]
  예: python3 tools/make_sfx_mdie.py ~/Downloads/Sonniss.com-GDC2026-GameAudioBundle1of5 <묶음 2에서 푼 폴더> <Ovani 푼 폴더>
필요: ffmpeg, numpy, scipy (tools/make_sfx_real.py의 함수를 쓴다)
"""
import os, sys
import numpy as np
from scipy.io import wavfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_sfx_real import find, decode, make, R, OUT  # noqa: E402

# 원본 이름 앞부분
SRC = {
    "orc": "CREAHmn_Designed Orc Male Attack",
    "splat": "WOODImpt_Hit Blood Spill",
    "gore": "GORESplt_Gore Designed",
    "stick": "WEAPBlnt_Spear And Stick",
    "rattle": "METLMisc_Metal, Slow Whoosh, Rattle",
    "squeal": "HMNBrth_Construction Kit Male Screeching",
    "flutter": "VOXReac_Construction Kit Male Flutter Death",
    "wolf": "CREABeast_Creature Werewolf Growl",
    "frog": "ANMLAmph_Animal Frog",
    "female": "VOXReac_British Detective Pain Vocal Female",
    "tentacle": "DSGNMisc_Misc Monster Tentacle",
    "ghost": "Ghost Cantata",
    "seabeast": "CREAMnstr_Designed Sea Beast",
    "larvae": "Gore And Larvae Loop",
    "raptor": "ANMLRept_Raptor Flair",
    "punch": "Deathpunch",
    "boom": "EXPLDsgn_Explosion Small Blast Enemy Death",
}

# 묶음: 겹칠 층 [(원본, 조각, 길이 초, 높낮이, 시작 모드, 섞는 크기, 늦게 시작 초)]
# 변형 2는 높낮이를 조금 낮춰 같은 묶음 안에서도 매번 다르게 들리게 한다.
FAM = {
    "goblin": [("orc", None, 0.45, 1.45, "", 1.0, 0.0), ("splat", None, 0.25, 1.0, "", 0.7, 0.0)],
    "bone": [("stick", 3, 0.2, 1.15, "", 1.0, 0.0), ("stick", 4, 0.2, 1.3, "", 0.8, 0.05), ("stick", 6, 0.2, 1.0, "", 0.7, 0.11),
             ("rattle", None, 0.35, 1.4, "", 0.35, 0.02)],
    "bat": [("squeal", None, 0.35, 1.8, "", 1.0, 0.0), ("splat", None, 0.2, 1.4, "", 0.5, 0.0)],
    "zombie": [("flutter", None, 0.7, 0.88, "", 1.0, 0.0), ("gore", None, 0.35, 1.0, "peak", 0.7, 0.0)],
    "beast": [("wolf", None, 0.6, 1.2, "", 1.0, 0.0), ("splat", None, 0.25, 0.9, "", 0.6, 0.0)],
    "frog": [("frog", None, 0.4, 1.0, "", 1.0, 0.0), ("splat", None, 0.25, 0.85, "", 0.7, 0.0)],
    "female": [("female", None, 0.7, 1.0, "", 1.0, 0.0), ("splat", None, 0.2, 1.1, "", 0.4, 0.0)],
    "caster": [("flutter", None, 0.6, 1.2, "", 1.0, 0.0), ("tentacle", None, 0.5, 1.2, "", 0.5, 0.05)],
    "ghost": [("ghost", None, 0.8, 1.35, "", 1.0, 0.0), ("tentacle", None, 0.5, 1.5, "", 0.5, 0.0)],
    "bug": [("frog", None, 0.3, 1.6, "", 1.0, 0.0), ("splat", None, 0.2, 1.3, "", 0.8, 0.0), ("squeal", None, 0.2, 2.3, "", 0.35, 0.03)],
    "big": [("seabeast", None, 0.9, 1.0, "", 1.0, 0.0), ("gore", None, 0.4, 0.85, "peak", 0.8, 0.0)],
    "slime": [("tentacle", None, 0.5, 1.4, "", 0.9, 0.0), ("larvae", None, 0.5, 1.0, "", 0.6, 0.0), ("frog", None, 0.3, 0.7, "", 0.5, 0.02)],
    "lizard": [("raptor", None, 0.5, 1.3, "", 1.0, 0.0), ("splat", None, 0.25, 1.0, "", 0.6, 0.0)],
    "boss": [("seabeast", None, 1.4, 0.75, "", 1.0, 0.0), ("punch", None, 0.8, 1.0, "peak", 0.9, 0.0), ("boom", None, 0.9, 0.9, "", 0.7, 0.05)],
}
VARIANTS = [1.0, 0.9]


def mix(layers):
    n = max(int(R * d) + len(y) for y, d, _ in layers)
    out = np.zeros(n, np.float32)
    for y, d, g in layers:
        a = int(R * d)
        out[a:a + len(y)] += y * g
    out -= np.mean(out)
    peak = np.abs(out).max()
    if peak > 0:
        out *= 10 ** (-1.0 / 20) / peak
    return out


def main():
    dirs = [os.path.expanduser(a) for a in sys.argv[1:]]
    if not dirs:
        print(__doc__)
        sys.exit(1)
    cache, made, miss = {}, [], set()
    for fam, layers in FAM.items():
        for vi, vk in enumerate(VARIANTS):
            parts = []
            for key, seg, ln, pitch, mode, gain, delay in layers:
                path = find(dirs, SRC[key])
                if path is None:
                    miss.add(SRC[key])
                    continue
                if path not in cache:
                    cache[path] = decode(path)
                try:
                    y = make(cache[path], seg, ln, pitch * vk, mode)
                except IndexError:
                    y = make(cache[path], None, ln, pitch * vk, mode)
                parts.append((y, delay, gain))
            if not parts:
                continue
            y = mix(parts)
            name = "sfx_mdie_%s_%d" % (fam, vi + 1)
            wavfile.write(os.path.join(OUT, name + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
            made.append("%s %.2fs" % (name, len(y) / R))
    print("\n".join(made))
    print("만듦 %d개" % len(made))
    for m in sorted(miss):
        print("  없음:", m)


if __name__ == "__main__":
    main()
