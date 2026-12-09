#!/usr/bin/env python3
"""버튼·융합·경험치 효과음을 godot/assets/audio/sfx_<키>.wav 로 만든다.

사용: python3 tools/make_sfx_ui.py [Sonniss 묶음 폴더 또는 zip ...]
  예: python3 tools/make_sfx_ui.py ~/IdeaProjects/Sonniss.com-GDC2026-GameAudioBundle1of5 ~/Downloads/Sonniss.com-GDC2026-GameAudioBundle2of5.zip
- 묶음을 주면 실제 녹음을 잘라 쓴다(REAL 표: 원본 파일 이름 앞부분, 시작, 길이, 섞는 크기). 원본을 못 찾은 소리는 합성음.
- 버튼: ui_click(누름), ui_back(뒤로), ui_tab(탭 바꾸기), ui_deny(못 함), ui_coin(사기·팔기), ui_equip(장착), ui_start(출정: 칼 뽑기 + 붐), ui_confirm(중요한 결정: 칼 부딪힘)
- 돈: coin_spend(골드를 쓸 때), coin_gain(골드를 벌 때), coin_pick(판 중 골드 줍기)
- 경험치 보석 xp(짧은 유리 소리, 게임이 줍는 횟수마다 음을 올린다)
- 버튼: ui_click(누름), ui_back(뒤로), ui_tab(탭 바꾸기), ui_deny(못 함)
- 융합: fuse_tick(재료가 빨려 들 때마다), fuse_charge(긴장감 있게 차오르는 소리), fuse_reveal_bad / _ok / _good / _great(결과)
- 묶음 폴더를 주면 fuse_reveal_great에 실제 녹음(마법 종소리)을 섞는다.
- 게임에서는 sfx.gd의 skill(키, 대체 키)이 이 파일을 쓰고, 없으면 대체 키의 기존 소리를 쓴다(sfx.gd는 고치지 않는다).
"""
import os
import sys
import subprocess
import zipfile
import numpy as np
from scipy.io import wavfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "godot", "assets", "audio")
R = 44100
rng = np.random.default_rng(7)


def t_(sec):
    return np.arange(int(R * sec)) / R


def env(n, a=0.002, d=0.1, curve=3.0):
    """짧은 어택 + 지수 감쇠"""
    t = np.arange(n) / R
    e = np.minimum(1.0, t / max(a, 1e-4))
    return e * np.exp(-t / max(d, 1e-4) * curve / 3.0)


def lp(x, k=0.2):
    """1차 저역 통과(간단한 부드럽게 하기)"""
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += k * (v - acc)
        y[i] = acc
    return y


def norm(y, db=-3.0):
    y = y - np.mean(y)
    p = np.abs(y).max()
    if p > 0:
        y = y * (10 ** (db / 20) / p)
    fo = min(len(y), int(R * 0.01))
    y[-fo:] *= np.linspace(1, 0, fo)
    return y.astype(np.float32)


def tone(f, sec, wave="sine", ph=0.0):
    t = t_(sec)
    if np.ndim(f):
        phase = 2 * np.pi * np.cumsum(f) / R + ph
    else:
        phase = 2 * np.pi * f * t + ph
    if wave == "tri":
        return 2 / np.pi * np.arcsin(np.sin(phase))
    if wave == "square":
        return np.sign(np.sin(phase)) * 0.6
    return np.sin(phase)


def bell(f, sec, d=0.4):
    """종소리: 비정수 배음 몇 개"""
    t = t_(sec)
    y = np.zeros_like(t)
    for m, a in [(1.0, 1.0), (2.76, 0.45), (5.4, 0.25), (8.93, 0.12)]:
        y += a * np.sin(2 * np.pi * f * m * t) * np.exp(-t / (d / m ** 0.5))
    return y


def ui_click():
    n = int(R * 0.06)
    click = rng.standard_normal(n) * env(n, 0.0005, 0.008)
    knock = tone(1850, 0.06) * env(n, 0.001, 0.03) * 0.8 + tone(920, 0.06) * env(n, 0.001, 0.045) * 0.5
    return norm(lp(click, 0.5) * 0.6 + knock, -6)


def ui_back():
    n = int(R * 0.07)
    click = rng.standard_normal(n) * env(n, 0.0005, 0.008)
    knock = tone(np.linspace(900, 620, n), 0.07) * env(n, 0.001, 0.05)
    return norm(lp(click, 0.4) * 0.5 + knock, -7)


def ui_tab():
    n = int(R * 0.09)
    a = tone(1320, 0.09, "tri") * env(n, 0.002, 0.04)
    b = np.concatenate([np.zeros(int(R * 0.03)), tone(1760, 0.06, "tri") * env(int(R * 0.06), 0.002, 0.035)])
    return norm(a * 0.7 + b * 0.6, -8)


def ui_deny():
    out = []
    for f in (220, 185):
        n = int(R * 0.09)
        out.append(tone(f, 0.09, "square") * env(n, 0.003, 0.08) * 0.8)
        out.append(np.zeros(int(R * 0.025)))
    return norm(lp(np.concatenate(out), 0.25), -7)


def fuse_tick():
    n = int(R * 0.14)
    return norm(bell(1400, 0.14, 0.12) * env(n, 0.001, 0.12) + rng.standard_normal(n) * env(n, 0.0005, 0.004) * 0.3, -8)


def fuse_charge(sec=2.4):
    """차오르는 소리: 위로 미끄러지는 음 + 빨라지는 떨림 + 점점 커지는 바람"""
    n = int(R * sec)
    t = np.arange(n) / R
    u = t / sec
    f = 140 * (1 + 5.5 * u ** 1.6)
    body = tone(f, sec, "tri") * 0.5 + tone(f * 1.5, sec) * 0.25 + tone(f * 2.01, sec) * 0.15
    trem_rate = 4 + 26 * u ** 2
    trem = 0.65 + 0.35 * np.sin(2 * np.pi * np.cumsum(trem_rate) / R)
    noise = lp(rng.standard_normal(n), 0.08 + 0.3 * float(u[-1])) * (u ** 2) * 0.6
    sparkle = np.zeros(n)
    for k in range(18):
        at = int(n * (0.25 + 0.75 * (k / 18) ** 0.7))
        m = min(n - at, int(R * 0.12))
        if m > 0:
            sparkle[at:at + m] += bell(1800 + 90 * k, m / R, 0.06)[:m] * 0.18
    y = (body * trem + noise + sparkle) * np.minimum(1, t / 0.15) * (0.35 + 0.65 * u)
    return norm(y, -4)


def fuse_reveal(kind, bells=None):
    if kind == "bad":
        # 김빠지는 하강음
        n = int(R * 0.7)
        f = np.linspace(440, 150, n)
        y = tone(f, 0.7, "square") * env(n, 0.005, 0.5) * 0.6
        return norm(lp(y, 0.18), -6)
    notes = {"ok": [523, 659], "good": [523, 659, 784, 1047], "great": [523, 659, 784, 1047, 1319, 1568]}[kind]
    gap = 0.07 if kind != "great" else 0.06
    sec = gap * len(notes) + (0.9 if kind != "great" else 1.8)
    n = int(R * sec)
    y = np.zeros(n)
    for i, f in enumerate(notes):
        at = int(R * gap * i)
        m = n - at
        y[at:] += bell(f, m / R, 0.5 if kind != "great" else 0.9)[:m] * 0.6
        y[at:] += tone(f / 2, m / R, "tri")[:m] * env(m, 0.005, 0.35) * 0.25
    if kind == "great":
        # 화려한 섬광: 위로 솟는 반짝임 + 낮은 쿵
        thump = tone(np.linspace(110, 45, int(R * 0.5)), 0.5) * env(int(R * 0.5), 0.002, 0.35)
        y[:len(thump)] += thump * 0.9
        sh = lp(rng.standard_normal(n), 0.5) * np.exp(-np.arange(n) / R / 0.8) * 0.15
        y += sh
        if bells is not None:
            m = min(n, len(bells))
            y[:m] += bells[:m] * 0.5
    return norm(y, -3)


# 실제 녹음 표: 키 → [(원본 이름 앞부분, 시작 초, 길이 초, 크기 배율), ...] 여러 개면 섞는다. "fade_in"이 있으면 서서히 커진다.
REAL = {
    "sfx_ui_click": [("MECHLtch_Click Deep Mechanism Latch", 0.0, 0.22, 1.0)],
    "sfx_ui_back": [("CLOTHFlp_Action Inventory Open Flip Cloth", 0.06, 0.42, 1.0)],
    "sfx_ui_tab": [("PAPRHndl_Game Play Cards Dry Show Flip", 0.0, 0.17, 1.0)],
    "sfx_ui_deny": [("Deny Muted", 0.0, 0.32, 0.6)],
    "sfx_ui_coin": [("Ting Coins", 0.04, 0.9, 1.0)],
    # 돈: 쓸 때(동전을 내려놓는 짤랑), 벌 때(밝은 짤랑 + 반짝임), 판 중 골드 줍기(짧은 짤랑)
    "sfx_coin_spend": [("Foley Coin Flip Single Fast", 0.0, 0.5, 1.0), ("Ting Coins", 0.04, 0.5, 0.45, 0.12)],
    "sfx_coin_gain": [("Ting Coins", 0.04, 0.9, 1.0), ("Button Arp Twinkle", 0.0, 0.8, 0.35, 0.05)],
    "sfx_coin_pick": [("Ting Coins", 0.06, 0.25, 1.0)],
    "sfx_ui_equip": [("WEAPSwrd_Sword Slide Cuts, Metallic", 0.1, 0.45, 1.0), ("MECHLtch_Click Deep Mechanism Latch", 0.0, 0.2, 0.4)],
    # 출정(게임 시작, 이 직업·스테이지로 출정): 칼을 뽑고 → 쇳소리 울림 + 영화 같은 붐
    "sfx_ui_start": [("WEAPSwrd_Sword Slide Cuts, Metallic", 0.1, 0.8, 0.8), ("METLImpt_METAL SWING HIT", 0.0, 1.8, 1.0, 0.25),
        ("EffectiveTrailer_Booms_Vol2_075", 0.2, 1.8, 0.9, 0.3)],
    # 결정(중요한 확인 버튼: 융합하기, 합성, 계약 등): 짧고 단단한 칼 부딪힘 + 낮은 붐
    "sfx_ui_confirm": [("METLImpt_METAL SWING HIT", 0.05, 0.9, 1.0), ("EffectiveTrailer_Booms_Vol2_075", 0.2, 0.9, 0.55, 0.05)],
    "sfx_xp": [("Interface Accept Glassy Snap", 0.0, 0.16, 1.0)],
    "sfx_fuse_tick": [("CLOCKTick_Crooked Antique Clock", 0.99, 0.13, 1.0)],
    "sfx_fuse_charge": [("magic, energy flow, astonishment", 0.3, 2.4, 1.0, "fade_in"), ("Transition Braam Slow Dark Creepy", 0.5, 2.4, 0.7, "fade_in")],
    "sfx_fuse_reveal_bad": [("Interface Deny Low Fat Dark", 0.08, 0.66, 0.8), ("EffectiveTrailer_Booms_Vol2_011", 0.22, 1.3, 1.0)],
    "sfx_fuse_reveal_ok": [("MAGAngl_Magic Light Spell Enchantment Potion", 0.95, 1.4, 1.0)],
    "sfx_fuse_reveal_good": [("DSGNStngr_Power Up Bright Positive Successful", 0.12, 1.4, 1.0)],
    "sfx_fuse_reveal_great": [("Impact Hit Rapid Chord Reverb", 0.72, 2.4, 1.0), ("GAMEMisc_Magic Creation 23", 0.45, 2.4, 0.7),
        ("MAGMisc_Magic Christmas Bells", 0.0, 2.0, 0.45)],
}


class Sources:
    """폴더와 zip에서 이름 앞부분으로 wav를 찾는다(처음 찾은 것)."""
    def __init__(self, paths):
        self.files = []   # (이름, 읽기 함수)
        for p in paths:
            if p.lower().endswith(".zip") and os.path.isfile(p):
                z = zipfile.ZipFile(p)
                for n in z.namelist():
                    if n.lower().endswith(".wav"):
                        self.files.append((os.path.basename(n), (lambda z=z, n=n: z.read(n))))
            elif os.path.isdir(p):
                for root, _, fs in os.walk(p):
                    for f in fs:
                        if f.lower().endswith(".wav"):
                            fp = os.path.join(root, f)
                            self.files.append((f, (lambda fp=fp: open(fp, "rb").read())))
        self.cache = {}

    def get(self, prefix):
        if prefix in self.cache:
            return self.cache[prefix]
        x = None
        for name, rd in self.files:
            if name.startswith(prefix):
                out = subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-i", "pipe:0", "-ac", "1", "-ar", str(R),
                    "-f", "f32le", "pipe:1"], input=rd(), capture_output=True).stdout
                x = np.frombuffer(out, np.float32).copy()
                break
        self.cache[prefix] = x
        return x


def real_mix(src, parts):
    """parts: (이름 앞부분, 시작 초, 길이 초, 크기, [선택: "fade_in" 또는 시작을 늦출 초])"""
    def off(p):
        return int(R * p[4]) if len(p) > 4 and isinstance(p[4], (int, float)) else 0
    total = max(off(p) + int(R * p[2]) for p in parts)
    y = np.zeros(total, np.float32)
    for p in parts:
        x = src.get(p[0])
        if x is None:
            return None
        seg = x[int(R * p[1]): int(R * p[1]) + int(R * p[2])].copy()
        seg /= max(1e-6, np.abs(seg).max())
        fi = min(len(seg), int(R * 0.004))
        seg[:fi] *= np.linspace(0, 1, fi)
        if len(p) > 4 and p[4] == "fade_in":
            seg *= np.linspace(0.15, 1.0, len(seg)) ** 1.6
        fo = min(len(seg), int(R * 0.08))
        seg[-fo:] *= np.linspace(1, 0, fo)
        o = off(p)
        y[o: o + len(seg)] += seg * p[3]
    return norm(y, -3)


def real_bells(dirs):
    for d in dirs:
        for root, _, files in os.walk(d):
            for f in files:
                if f.startswith("MAGMisc_Magic Christmas Bells") and f.lower().endswith(".wav"):
                    sr, x = wavfile.read(os.path.join(root, f))
                    x = x.astype(np.float32)
                    if x.ndim > 1:
                        x = x.mean(axis=1)
                    x /= max(1.0, np.abs(x).max())
                    if sr != R:
                        idx = np.arange(0, len(x), sr / R)
                        x = np.interp(idx, np.arange(len(x)), x)
                    return x[: int(R * 2.0)]
    return None


def main():
    dirs = [os.path.expanduser(a) for a in sys.argv[1:]]
    bells = real_bells([d for d in dirs if os.path.isdir(d)]) if dirs else None
    made = {
        "sfx_ui_click": ui_click(), "sfx_ui_back": ui_back(), "sfx_ui_tab": ui_tab(), "sfx_ui_deny": ui_deny(),
        "sfx_ui_coin": ui_click(), "sfx_ui_equip": ui_click(), "sfx_ui_start": ui_click(), "sfx_ui_confirm": ui_click(),
        "sfx_coin_spend": ui_click(), "sfx_coin_gain": ui_click(), "sfx_coin_pick": ui_click(),
        "sfx_fuse_tick": fuse_tick(), "sfx_fuse_charge": fuse_charge(),
        "sfx_fuse_reveal_bad": fuse_reveal("bad"), "sfx_fuse_reveal_ok": fuse_reveal("ok"),
        "sfx_fuse_reveal_good": fuse_reveal("good"), "sfx_fuse_reveal_great": fuse_reveal("great", bells),
    }
    src = Sources(dirs) if dirs else None
    real = []
    for name in list(made):
        if src is not None and name in REAL:
            y = real_mix(src, REAL[name])
            if y is not None:
                made[name] = y
                real.append(name)
    if src is not None and "sfx_xp" in REAL:
        y = real_mix(src, REAL["sfx_xp"])
        if y is not None:
            made["sfx_xp"] = norm(y, -4)
            real.append("sfx_xp")
    print("실제 녹음:", ", ".join(real) if real else "없음")
    for name, y in made.items():
        wavfile.write(os.path.join(OUT, name + ".wav"), R, (np.clip(y, -1, 1) * 32767).astype(np.int16))
        print(f"{name} {len(y) / R:.2f}s")
    print("종소리 녹음:", "사용" if bells is not None else "없음(합성만)")


if __name__ == "__main__":
    main()
