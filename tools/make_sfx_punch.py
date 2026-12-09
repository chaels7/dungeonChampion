#!/usr/bin/env python3
"""강렬한 효과음: Sonniss 소리 여러 개를 겹치고(타격 + 으깨짐 + 저음) 포화시켜 크게 만든다.

사용: python3 tools/make_sfx_punch.py <묶음 폴더> [<묶음 폴더> ...]
  예: python3 tools/make_sfx_punch.py ~/IdeaProjects/Sonniss.com-GDC2026-GameAudioBundle1of5 \
        ~/IdeaProjects/Sonniss.com-GDC2026-GameAudioBundle2of5 ~/Downloads/Sonniss.com-GDC2026-GameAudioBundle1of5
- MIX: 겹쳐 만드는 소리(처치, 대량 처치, 기술 시전 타격, 궁극기, 약했던 기술 몇 개). 늘 다시 만든다.
- PUNCH: 이미 있는 기술 소리(sfx_sk_*)에 앞쪽 저음 쿵을 더하고 포화시켜 키운다. 원본은 art/sfx_punch_src/에 한 번만 보관하고(저장소에 들어간다)
  늘 그 보관본에서 다시 만든다(여러 번 돌려도 겹겹이 세지지 않는다).
- 자르기 규칙은 make_sfx_real.make와 같다. 결과: 모노 44.1kHz 16비트, 최대 -1dB.
"""
import glob, os, shutil, sys
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_sfx_real import find, decode, make, OUT, R, ROOT  # noqa: E402

BAK = os.path.join(ROOT, "art", "sfx_punch_src")

# 원본 이름 앞부분 (짧게 쓰려고)
BLOOD = "WOODImpt_Hit Blood Spill"
DEATH = "EXPLDsgn_Explosion Small Blast Enemy Death"
GORE = "GORESplt_Gore Designed Transient Heavy Impact"
PUNCH = "FGHTImpt_Combat Punch Impact"
PUNCH4 = "FGHTImpt_4 x Punch"
THUD = "SWSH_SWING IMPACTS"
BOOM1 = "EffectiveTrailer_Booms_Vol2_011"
BOOM2 = "EffectiveTrailer_Booms_Vol2_075"
BOOM3 = "EffectiveTrailer_Booms_Vol2_214"
DROP = "DSGNBass_Bass Drop & Downer Fast 16"
DROP2 = "DSGNBass_Bass Drop & Downer Fast 12"
DEBRIS = "Woosh Debris"
CUT = "Impact Cut Sweep"
THUNDER = "STORM_Texas Rain Thunder Initial Crash"
CHORD = "Impact Hit Rapid Chord Reverb"
BRAAM = "Transition Braam Slow Dark"
ORC = "CREAHmn_Designed Orc Male Attack Long Heavy Hit Charged Up"
JET = "AEROJet_Blast Off Clean"
STORMW = "WINDDsgn_EXT, Eye Of The Storm"
POWER = "DSGNStngr_Power Up Bright Positive"
MAGIC = "magic, energy flow, astonishment"
FIREG = "FIREWhsh_Whoosh Fire Deep Growl"
ICE = "ICEBrk_Skill Freeze Whoosh Break Impact"
SNAP = "Transition Frantic Shaker Snap"
WOODH = "WOODImpt_Wooden Hit, Dark, Heavy Hit"
ELEC = "ELECMisc_Impact Electric Tonal"

# 층: (원본, 조각 번호, 최대 길이 초, 높낮이 배율, 모드, 음량 dB, 시작 지연 초)
# 옵션: drive(포화 세기, 1이면 없음), sub(앞쪽 저음 쿵 Hz, 0이면 없음), sub_db, len(최대 길이)
MIX = {
    # 일반 처치: 피 튀김 + 적 죽음 폭발음(짧게) + 주먹 타격. 네 가지 변형을 무작위로 쓴다
    "sfx_kill_1": ([(BLOOD, None, 0.3, 1.0, "", 0, 0), (DEATH, None, 0.28, 1.25, "peak", -3, 0), (PUNCH, None, 0.2, 1.0, "peak", -6, 0)], {"drive": 2.4, "sub": 70, "sub_db": -4, "len": 0.34}),
    "sfx_kill_2": ([(BLOOD, None, 0.3, 0.85, "", 0, 0), (DEATH, None, 0.3, 1.1, "peak", -4, 0.005), (PUNCH4, 1, 0.2, 0.9, "peak", -5, 0)], {"drive": 2.4, "sub": 60, "sub_db": -4, "len": 0.36}),
    "sfx_kill_3": ([(GORE, None, 0.3, 1.35, "peak", 0, 0), (BLOOD, None, 0.25, 1.15, "", -3, 0.01)], {"drive": 2.2, "sub": 75, "sub_db": -5, "len": 0.33}),
    "sfx_kill_4": ([(DEATH, None, 0.3, 1.4, "peak", 0, 0), (PUNCH4, 2, 0.2, 1.0, "peak", -3, 0), (BLOOD, None, 0.25, 1.3, "", -6, 0.01)], {"drive": 2.4, "sub": 65, "sub_db": -4, "len": 0.32}),
    # 대량 처치 / 정예 처치: 고어 강타 + 폭발 + 트레일러 쿵
    "sfx_kill_big_1": ([(GORE, None, 0.7, 1.0, "peak", 0, 0), (DEATH, None, 0.6, 0.9, "peak", -3, 0.01), (BOOM2, None, 0.9, 1.0, "", -5, 0)], {"drive": 2.0, "sub": 50, "sub_db": -3, "len": 0.95}),
    "sfx_kill_big_2": ([(DEATH, None, 0.7, 0.8, "peak", 0, 0), (GORE, None, 0.6, 1.15, "peak", -2, 0), (BOOM3, None, 0.9, 1.1, "", -6, 0)], {"drive": 2.0, "sub": 45, "sub_db": -3, "len": 0.95}),
    # 기술 시전 타격(모든 직업 기술에 겹친다): 저음 쿵 + 파편 휙
    "sfx_cast_1": ([(BOOM2, None, 0.55, 1.1, "", 0, 0), (DEBRIS, None, 0.45, 1.1, "", -5, 0)], {"drive": 1.8, "sub": 55, "sub_db": -2, "len": 0.6}),
    "sfx_cast_2": ([(BOOM3, None, 0.55, 1.15, "", 0, 0), (CUT, None, 0.4, 1.1, "", -6, 0)], {"drive": 1.8, "sub": 50, "sub_db": -2, "len": 0.6}),
    "sfx_cast_3": ([(BOOM1, None, 0.55, 1.2, "", 0, 0), (THUD, 0, 0.3, 1.0, "peak", -4, 0)], {"drive": 1.8, "sub": 60, "sub_db": -2, "len": 0.6}),
    # 궁극기 공용 쿵(모든 궁극기 앞에 깔린다)
    "sfx_ult": ([(BOOM1, None, 1.8, 1.0, "", 0, 0), (DROP, None, 1.6, 1.0, "", -3, 0), (GORE, None, 0.8, 0.8, "peak", -4, 0)], {"drive": 2.6, "sub": 42, "sub_db": -1, "len": 2.0}),
    # 직업마다 궁극기
    "sfx_ult_quake": ([(GORE, None, 1.2, 0.75, "peak", 0, 0), (BOOM2, None, 1.6, 0.9, "", -2, 0), (DROP2, None, 1.4, 1.0, "", -5, 0.05)], {"drive": 1.9, "sub": 40, "sub_db": -2, "len": 1.8}),
    "sfx_ult_meteor": ([(JET, None, 1.8, 0.9, "", -2, 0), (DEATH, None, 0.9, 0.7, "peak", 0, 0.35), (BOOM3, None, 1.5, 1.0, "", -3, 0.35)], {"drive": 1.8, "sub": 45, "sub_db": -3, "len": 2.0}),
    "sfx_ult_storm": ([(THUNDER, None, 1.8, 1.0, "", 0, 0), (STORMW, None, 2.0, 1.0, "", -4, 0), (ELEC, None, 0.8, 1.0, "", -5, 0)], {"drive": 1.7, "sub": 50, "sub_db": -4, "len": 2.0}),
    "sfx_ult_divine": ([(CHORD, None, 1.6, 1.0, "", 0, 0), (MAGIC, None, 2.0, 1.0, "", -4, 0), (BOOM1, None, 1.6, 1.1, "", -4, 0)], {"drive": 1.6, "sub": 55, "sub_db": -4, "len": 2.0}),
    "sfx_ult_legion": ([(BRAAM, None, 2.0, 1.0, "", 0, 0), (ORC, None, 1.2, 0.85, "", -3, 0.1), (BOOM2, None, 1.6, 0.9, "", -4, 0)], {"drive": 1.8, "sub": 40, "sub_db": -3, "len": 2.0}),
    # 소리가 약했던 기술 다시 고르기 (종소리, 딸깍, 흔들이 → 타격이 있는 소리)
    "sfx_sk_nova": ([(CHORD, None, 1.0, 1.1, "", 0, 0), (POWER, None, 1.0, 1.0, "", -4, 0), (BOOM3, None, 0.8, 1.2, "", -5, 0)], {"drive": 1.8, "sub": 60, "sub_db": -3, "len": 1.1}),
    "sfx_sk_release": ([(POWER, None, 1.1, 0.9, "", 0, 0), (BOOM1, None, 0.9, 1.1, "", -3, 0)], {"drive": 1.8, "sub": 55, "sub_db": -3, "len": 1.1}),
    "sfx_sk_trap": ([(SNAP, None, 0.5, 1.0, "", 0, 0), (WOODH, None, 0.5, 1.1, "peak", -2, 0.02)], {"drive": 2.0, "sub": 70, "sub_db": -4, "len": 0.55}),
    "sfx_sk_vines": ([(DEBRIS, None, 0.8, 0.8, "", 0, 0), (WOODH, None, 0.6, 0.9, "peak", -2, 0.05)], {"drive": 1.9, "sub": 55, "sub_db": -4, "len": 0.85}),
    "sfx_sk_rain": ([(CUT, None, 0.8, 1.0, "", 0, 0), (DEBRIS, None, 0.6, 1.3, "", -5, 0.05)], {"drive": 1.8, "sub": 0, "sub_db": 0, "len": 0.85}),
    "sfx_sk_ball": ([("UIAlert_Collect Scifi Futuristic Electronic Bass", None, 1.0, 1.0, "", 0, 0), (FIREG, None, 0.8, 1.0, "", -4, 0)], {"drive": 1.8, "sub": 55, "sub_db": -4, "len": 1.0}),
    "sfx_sk_prison": ([(ICE, None, 0.9, 1.0, "", 0, 0), ("ice, block of ice crushed", None, 0.8, 1.0, "", -3, 0.05)], {"drive": 1.8, "sub": 60, "sub_db": -5, "len": 1.0}),
}

# 이미 있는 기술 소리(MIX에 없는 sfx_sk_*)를 세게: 앞쪽 저음 쿵 + 포화
PUNCH_GLOB = ["sfx_sk_*.wav", "sfx_hit_heavy.wav", "sfx_hit_knock.wav"]
PUNCH_OPT = {"drive": 1.8, "sub": 58, "sub_db": -5}


def _sub(n, hz, db):
    """앞쪽 저음 쿵: 주파수가 내려가는 사인파, 0.16초 감쇠"""
    t = np.arange(n) / R
    f = hz * (1.0 + 0.8 * np.exp(-t * 40))
    ph = 2 * np.pi * np.cumsum(f) / R
    return (np.sin(ph) * np.exp(-t / 0.07) * 10 ** (db / 20)).astype(np.float32)


def finish(y, opt):
    n = len(y)
    if opt.get("sub", 0) > 0:
        y = y + _sub(n, opt["sub"], opt.get("sub_db", -4))
    # 저역을 조금 올린다(150Hz 아래를 한 번 더 더함)
    lo = sosfilt(butter(2, 150, "low", fs=R, output="sos"), y).astype(np.float32)
    y = y + 0.5 * lo
    peak = np.abs(y).max()
    if peak > 0:
        y = y / peak
    d = opt.get("drive", 1.0)
    if d > 1.0:
        y = np.tanh(y * d) / np.tanh(d)
    fo = min(n, max(int(R * 0.02), int(n * 0.25)))
    y[-fo:] *= np.linspace(1, 0, fo) ** 2
    y -= np.mean(y)
    peak = np.abs(y).max()
    if peak > 0:
        y *= 10 ** (-1.0 / 20) / peak
    return y


def mix(layers, opt, dirs, cache):
    parts = []
    for src, seg, ml, pitch, mode, gain, delay in layers:
        path = find(dirs, src)
        if path is None:
            raise FileNotFoundError(src)
        if path not in cache:
            cache[path] = decode(path)
        try:
            y = make(cache[path], seg, ml, pitch, mode)
        except IndexError:
            y = make(cache[path], None, ml, pitch, mode)
        pad = np.zeros(int(delay * R), np.float32)
        parts.append(np.concatenate([pad, y * 10 ** (gain / 20)]))
    n = min(max(len(p) for p in parts), int(opt.get("len", 2.0) * R))
    out = np.zeros(n, np.float32)
    for p in parts:
        m = min(n, len(p))
        out[:m] += p[:m]
    return finish(out, opt)


def write(name, y):
    wavfile.write(os.path.join(OUT, name + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))


def backup(name):
    src = os.path.join(OUT, name + ".wav")
    dst = os.path.join(BAK, name + ".wav")
    if os.path.exists(src) and not os.path.exists(dst):
        shutil.copy2(src, dst)


def main():
    dirs = [os.path.expanduser(a) for a in sys.argv[1:]]
    if not dirs:
        print(__doc__)
        sys.exit(1)
    os.makedirs(BAK, exist_ok=True)
    cache, made, miss = {}, [], []
    for name, (layers, opt) in MIX.items():
        try:
            y = mix(layers, opt, dirs, cache)
        except FileNotFoundError as e:
            miss.append(f"{name} ({e})")
            continue
        backup(name)
        write(name, y)
        made.append(f"{name} {len(y) / R:.2f}s ({len(layers)}층)")
    for pat in PUNCH_GLOB:
        for f in sorted(glob.glob(os.path.join(OUT, pat))):
            name = os.path.basename(f)[:-4]
            if name in MIX:
                continue
            backup(name)
            _, x = wavfile.read(os.path.join(BAK, name + ".wav"))
            x = x.astype(np.float32) / 32768.0
            if x.ndim > 1:
                x = x.mean(axis=1)
            write(name, finish(x, PUNCH_OPT))
            made.append(f"{name} 세게")
    print("\n".join(made))
    print(f"만듦 {len(made)}개, 없음 {len(miss)}개")
    for m in miss:
        print("  없음:", m)


if __name__ == "__main__":
    main()
