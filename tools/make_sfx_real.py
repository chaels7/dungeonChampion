#!/usr/bin/env python3
"""Sonniss GDC 무료 묶음(로열티 프리, 상업 사용 가능, 출처 표기 불필요)에서 효과음을 잘라 godot/assets/audio 에 넣는다.

사용: python3 tools/make_sfx_real.py <묶음 폴더> [<묶음 폴더> ...]
  예: python3 tools/make_sfx_real.py ~/IdeaProjects/Sonniss.com-GDC2026-GameAudioBundle1of5 /tmp/sonniss2
- 원본 파일은 이름 앞부분(PICK의 src)으로 찾는다. 원본이 없으면 그 소리는 건너뛴다.
- 결과: 모노 44.1kHz 16비트 wav, 앞 무음 잘라내기, 끝 페이드, 최대 -1dB로 맞춤.
- 같은 이름의 합성음(tools/make_sfx.py 결과)은 build/sfx_synth_bak/ 으로 옮긴다(겹치면 둘 다 변형으로 재생되므로).
필요: ffmpeg, numpy, scipy
"""
import os, sys, shutil, subprocess, tempfile
import numpy as np
from scipy.io import wavfile
from scipy.signal import resample_poly

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "godot", "assets", "audio")
BAK = os.path.join(ROOT, "build", "sfx_synth_bak")
R = 44100

# 출력 이름: (원본 이름 앞부분, 조각 번호 또는 None, 최대 길이 초, 높낮이 배율, 시작 오프셋 모드)
# 조각 번호: 한 파일에 여러 소리가 이어진 경우 무음으로 나눈 몇 번째 조각인지.
# 모드 "peak": 가장 센 지점 10ms 앞부터 자른다(휘두르기+타격 중 타격만).
PICK = {
    # 공용 타격
    "sfx_swing_1": ("METLFric_SWING SCRAPE", None, 0.45, 1.0, ""),
    "sfx_swing_2": ("METLFric_SWING SCRAPE", None, 0.42, 1.12, ""),
    "sfx_swing_3": ("WINDDsgn_Wind, Rush, Whoosh", None, 0.35, 1.3, ""),
    "sfx_hit_flesh_1": ("FGHTImpt_4 x Punch", 0, 0.2, 1.0, "peak"),
    "sfx_hit_flesh_2": ("FGHTImpt_4 x Punch", 1, 0.2, 1.0, "peak"),
    "sfx_hit_flesh_3": ("FGHTImpt_4 x Punch", 2, 0.2, 1.0, "peak"),
    "sfx_hit_flesh_4": ("FGHTImpt_4 x Punch", 3, 0.2, 1.0, "peak"),
    "sfx_hit_bone_1": ("WEAPBlnt_Spear And Stick", 3, 0.22, 1.0, ""),
    "sfx_hit_bone_2": ("WEAPBlnt_Spear And Stick", 4, 0.22, 1.0, ""),
    "sfx_hit_bone_3": ("WEAPBlnt_Spear And Stick", 6, 0.22, 1.0, ""),
    "sfx_hit_thump_1": ("SWSH_SWING IMPACTS", 0, 0.3, 1.0, "peak"),
    "sfx_hit_thump_2": ("SWSH_SWING IMPACTS", 1, 0.3, 1.0, "peak"),
    "sfx_hit_thump_3": ("SWSH_SWING IMPACTS", 2, 0.3, 1.0, "peak"),
    "sfx_hit_crit_1": ("WEAPSwrd_Sword Slide Cuts", 2, 0.5, 1.0, ""),
    "sfx_hit_crit_2": ("WEAPSwrd_Sword Slide Cuts", 5, 0.5, 1.0, ""),
    "sfx_kill_1": ("WOODImpt_Hit Blood Spill", None, 0.28, 1.0, ""),
    "sfx_kill_2": ("WOODImpt_Hit Blood Spill", None, 0.3, 0.85, ""),
    "sfx_arrow_1": ("Woosh Sweep Slide Infographics", None, 0.22, 1.3, ""),
    "sfx_arrow_2": ("WINDDsgn_Wind, Rush, Whoosh", None, 0.25, 1.7, ""),
    "sfx_lightning": ("ELECMisc_Impact Electric", None, 0.9, 1.0, ""),
    "sfx_player_hurt_1": ("FGHTImpt_Combat Punch Impact", None, 0.4, 0.9, ""),
    "sfx_player_hurt_2": ("FGHTImpt_4 x Punch", 1, 0.3, 0.75, "peak"),
    "sfx_gameover": ("DSGNBass_Tone Downer", None, 3.0, 1.0, ""),
    "sfx_levelup": ("DSGNStngr_Power Up Bright", None, 1.5, 1.0, ""),
    "sfx_evolve": ("MAGAngl_Magic Light Spell", None, 2.4, 1.0, ""),
    "sfx_chest": ("Game Entry Happy Short", None, 0.9, 1.0, ""),
    "sfx_boss": ("ANMLRept_T Rex", None, 2.8, 1.0, ""),
    # 직업 무기, 기술, 궁극기 (sfx.gd FALLBACK: 파일이 없으면 기존 소리를 쓴다)
    "sfx_heavy_1": ("SWSH_SWING IMPACTS", 3, 0.6, 1.0, ""),
    "sfx_heavy_2": ("SWSH_SWING IMPACTS", 4, 0.6, 1.0, ""),
    "sfx_heavy_3": ("SWSH_SWING IMPACTS", 5, 0.6, 1.0, ""),
    "sfx_slam_1": ("EffectiveTrailer_Booms_Vol2_075", None, 1.6, 1.0, ""),
    "sfx_boom_1": ("EffectiveTrailer_Booms_Vol2_011", None, 2.6, 1.0, ""),
    "sfx_boom_2": ("EffectiveTrailer_Booms_Vol2_214", None, 2.6, 1.0, ""),
    "sfx_explode_1": ("EXPLDsgn_Explosion Small Blast", None, 0.9, 1.0, ""),
    "sfx_explode_2": ("EXPLDsgn_Explosion Small Blast", None, 0.9, 0.85, ""),
    "sfx_fire_1": ("FIREWhsh_Whoosh Fire", None, 1.1, 1.0, ""),
    "sfx_fire_2": ("FIREWhsh_Whoosh Fire", None, 0.9, 1.2, ""),
    "sfx_ice": ("ICEBrk_Skill Freeze", None, 1.5, 1.0, ""),
    "sfx_magic_1": ("GAMEMisc_Magic Creation", None, 1.2, 1.0, ""),
    "sfx_magic_2": ("WATRMisc_Water, Liquid Impact", None, 0.9, 1.15, ""),
    "sfx_holy": ("Impact Hit Rapid Chord Reverb", None, 2.0, 1.0, ""),
    "sfx_dark_1": ("DSGNMisc_Misc Monster Tentacle", None, 1.5, 1.0, ""),
    "sfx_dark_2": ("Transition Braam Slow Dark", None, 2.2, 1.0, ""),
    "sfx_roar": ("CREAHmn_Designed Orc Male Attack", None, 2.5, 1.0, ""),
    "sfx_wind": ("WINDDsgn_Wind, Rush, Whoosh", None, 1.0, 1.0, ""),
    "sfx_snipe": ("WEAPWhip_WHIP Snap Crack", None, 0.4, 1.0, "peak"),
    "sfx_ult": ("DSGNBass_Bass Drop & Downer Fast 16", None, 1.9, 1.0, ""),
}


def find(dirs, prefix):
    for d in dirs:
        for root, _, files in os.walk(d):
            for f in sorted(files):
                if f.lower().endswith(".wav") and f.startswith(prefix):
                    return os.path.join(root, f)
    return None


def decode(path):
    with tempfile.TemporaryDirectory() as td:
        tmp = os.path.join(td, "a.wav")
        subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-y", "-i", path,
                        "-ac", "1", "-ar", str(R), "-c:a", "pcm_s16le", tmp], check=True)
        _, x = wavfile.read(tmp)
    return x.astype(np.float32) / 32768.0


def env_db(x, hop):
    n = max(1, len(x) // hop)
    e = np.sqrt(np.mean(x[: n * hop].reshape(n, hop) ** 2, axis=1) + 1e-12)
    return 20 * np.log10(e)


def segments(x, th=-40.0, gap=0.12, minlen=0.05):
    hop = int(R * 0.01)
    db = env_db(x, hop)
    on = db > db.max() + th
    out, i, n = [], 0, len(on)
    while i < n:
        if not on[i]:
            i += 1
            continue
        last, j, off = i, i, 0
        while j < n:
            if on[j]:
                last, off = j, 0
            else:
                off += 1
                if off * 0.01 > gap:
                    break
            j += 1
        if (last - i) * 0.01 >= minlen:
            out.append((i * hop, (last + 1) * hop))
        i = last + 1
    return out


def make(x, seg, max_len, pitch, mode):
    if seg is not None:
        s = segments(x)
        a, b = s[seg]
        x = x[a:b + int(R * 0.3)]
    hop = int(R * 0.005)
    db = env_db(x, hop)
    if mode == "peak":
        start = max(0, int(np.argmax(db)) * hop - int(R * 0.01))
    else:
        start = max(0, int(np.argmax(db > db.max() - 35.0)) * hop - int(R * 0.004))
    y = x[start:]
    if pitch != 1.0:
        # 재생 속도를 바꿔 높낮이를 올린다(짧아짐)
        up, down = int(round(1000 / pitch)), 1000
        y = resample_poly(y, up, down).astype(np.float32)
    n = min(len(y), int(max_len * R))
    y = y[:n].copy()
    # 끝이 이미 조용하면 그 지점에서 자른다
    d2 = env_db(y, hop)
    loud = np.where(d2 > d2.max() - 45.0)[0]
    if len(loud):
        y = y[: min(len(y), (loud[-1] + 1) * hop)]
    fi = min(len(y), int(R * 0.003))
    y[:fi] *= np.linspace(0, 1, fi)
    fo = min(len(y), max(int(R * 0.02), int(len(y) * 0.3)))
    y[-fo:] *= np.linspace(1, 0, fo) ** 2
    y -= np.mean(y)
    peak = np.abs(y).max()
    if peak > 0:
        y *= 10 ** (-1.0 / 20) / peak
    return y


def main():
    dirs = [os.path.expanduser(a) for a in sys.argv[1:]]
    if not dirs:
        print(__doc__)
        sys.exit(1)
    os.makedirs(BAK, exist_ok=True)
    cache, made, miss = {}, [], []
    for name, (src, seg, max_len, pitch, mode) in PICK.items():
        path = find(dirs, src)
        if path is None:
            miss.append(f"{name} ({src})")
            continue
        if path not in cache:
            cache[path] = decode(path)
        y = make(cache[path], seg, max_len, pitch, mode)
        # 같은 접두어의 옛 합성음(번호 없는 것, 번호 있는 것)을 백업으로 옮긴다
        base = name.rsplit("_", 1)[0] if name.rsplit("_", 1)[-1].isdigit() else name
        for f in os.listdir(OUT):
            stem = f.split(".")[0]
            is_var = stem == base or (stem.startswith(base + "_") and stem[len(base) + 1:].isdigit())
            if is_var and f.endswith(".wav") and stem not in PICK:
                shutil.move(os.path.join(OUT, f), os.path.join(BAK, f))
                imp = os.path.join(OUT, f + ".import")
                if os.path.exists(imp):
                    os.remove(imp)
        wavfile.write(os.path.join(OUT, name + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
        made.append(f"{name} {len(y) / R:.2f}s <- {os.path.basename(path)[:60]}")
    print("\n".join(made))
    print(f"만듦 {len(made)}개, 없음 {len(miss)}개")
    for m in miss:
        print("  없음:", m)


if __name__ == "__main__":
    main()
