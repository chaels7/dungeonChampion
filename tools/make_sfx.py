#!/usr/bin/env python3
"""효과음 생성기. 소리를 여러 겹(클릭 + 몸통 + 저음 + 공명 + 잔향)으로 쌓아 godot/assets/audio/ 에 WAV로 쓴다.

사용: python3 tools/make_sfx.py [출력폴더]
의존: numpy, scipy. 시드가 고정되어 있어 같은 파일이 나온다.
정식 녹음/라이브러리 소리로 교체할 때는 같은 이름의 파일을 덮어쓰면 된다.
"""
import sys
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 44100
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "godot" / "assets" / "audio"


# ---------- 기본 도구 ----------
def tt(d):
    return np.arange(int(d * SR)) / SR


def noise(d, rng):
    return rng.uniform(-1.0, 1.0, int(d * SR))


def _sos(kind, f, order=2):
    return signal.butter(order, f, kind, fs=SR, output="sos")


def bp(x, lo, hi):
    return signal.sosfilt(_sos("bandpass", [lo, min(hi, SR * 0.45)]), x)


def lp(x, f):
    return signal.sosfilt(_sos("lowpass", f), x)


def hp(x, f):
    return signal.sosfilt(_sos("highpass", f), x)


def decay(n, tau):
    return np.exp(-(np.arange(n) / SR) / tau)


def sweep(f0, f1, d, power=1.0):
    """f0에서 f1으로 지수적으로 변하는 사인."""
    t = tt(d)
    x = t / d
    f = f0 * (f1 / f0) ** (x ** power)
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def saw(f, n):
    """f: 스칼라 또는 길이 n 배열(Hz)."""
    f = np.broadcast_to(f, (n,))
    ph = np.cumsum(f) / SR
    return 2.0 * (ph % 1.0) - 1.0


def attack(x, ms):
    n = min(len(x), max(1, int(ms / 1000 * SR)))
    x = x.copy()
    x[:n] *= np.linspace(0, 1, n)
    return x


def sat(x, drive):
    return np.tanh(x * drive) / np.tanh(drive)


def mix(*parts):
    """(배열, 시작 초) 쌍을 더한다. 배열만 줘도 된다."""
    items = [(p, 0.0) if not isinstance(p, tuple) else p for p in parts]
    n = max(int(o * SR) + len(a) for a, o in items)
    out = np.zeros(n)
    for a, o in items:
        i = int(o * SR)
        out[i:i + len(a)] += a
    return out


def reverb(x, rt, wet, rng, tail=None):
    """짧은 잔향. 감쇠하는 노이즈를 임펄스 응답으로 쓴다."""
    ir = noise(rt, rng) * decay(int(rt * SR), rt / 6.9)
    ir = lp(ir, 5500)
    ir[0] = 1.0
    tail = rt * 0.6 if tail is None else tail
    xp = np.concatenate([x, np.zeros(int(tail * SR))])
    wet_sig = signal.fftconvolve(xp, ir * 0.18)[: len(xp)]
    return xp * (1.0 - wet * 0.5) + wet_sig * wet


def finish(x, peak, name):
    x = x - np.mean(x)
    x = x / (np.max(np.abs(x)) + 1e-9) * peak
    loud = np.nonzero(np.abs(x) > peak * 0.004)[0]  # 끝의 -48dB 이하 무음은 자른다
    x = x[: loud[-1] + int(0.02 * SR)] if len(loud) else x
    fade = int(0.004 * SR)
    x[-fade:] *= np.linspace(1, 0, fade)
    x[:8] *= np.linspace(0, 1, 8)
    OUT.mkdir(parents=True, exist_ok=True)
    wavfile.write(OUT / f"{name}.wav", SR, (np.clip(x, -1, 1) * 32767).astype(np.int16))
    print(f"{name}.wav  {len(x) / SR:.2f}s")


def bell(freqs, amps, taus, d):
    t = tt(d)
    out = np.zeros(len(t))
    for f, a, tau in zip(freqs, amps, taus):
        out += a * np.sin(2 * np.pi * f * t) * np.exp(-t / tau)
    return attack(out, 1.0)


# ---------- 소리 ----------
def hit_flesh(rng):
    d = 0.22
    n = int(d * SR)
    click = hp(noise(0.004, rng), 2500) * 0.9
    slap = bp(noise(d, rng), rng.uniform(450, 800), rng.uniform(2200, 3400)) * decay(n, rng.uniform(0.028, 0.04))
    rasp = hp(noise(d, rng), 3500) * decay(n, 0.018) * 0.35
    thud = sweep(rng.uniform(150, 195), 55, d) * decay(n, rng.uniform(0.06, 0.085)) * 0.95
    return sat(mix(slap, rasp, thud, click), 1.6)


def hit_thump(rng):
    d = 0.3
    n = int(d * SR)
    low = sweep(rng.uniform(115, 140), 40, d, 0.6) * decay(n, rng.uniform(0.09, 0.13))
    low = attack(low, 2)
    second = sweep(rng.uniform(230, 280), 80, d, 0.6) * decay(n, 0.05) * 0.35
    click = lp(noise(0.006, rng), 3000) * 0.5
    return sat(mix(low, second, click)[:n], 2.6)


def hit_bone(rng):
    d = 0.22
    n = int(d * SR)
    cracks = np.zeros(n)
    for _ in range(rng.integers(6, 11)):
        pos = int(rng.uniform(0, 0.03) * SR)
        c = hp(noise(0.0025, rng), 2000) * rng.uniform(0.3, 1.0)
        cracks[pos:pos + len(c)] += c[: n - pos]
    ring = np.zeros(n)
    t = tt(d)
    for f in rng.uniform(1400, 3600, 3):
        ring += np.sin(2 * np.pi * f * t) * np.exp(-t / rng.uniform(0.02, 0.04)) * 0.3
    knock = sweep(rng.uniform(280, 360), 110, d) * decay(n, 0.03) * 0.7
    grit = bp(noise(d, rng), 1200, 6500) * decay(n, 0.022) * 0.7
    return sat(mix(cracks, ring, knock, grit), 1.5)


def hit_crit(rng):
    d = 0.7
    n = int(d * SR)
    t = tt(d)
    base = 1250.0
    ring = np.zeros(n)
    for ratio, a, tau in [(1.0, 0.5, 0.2), (2.76, 0.35, 0.13), (5.4, 0.25, 0.08), (8.93, 0.15, 0.05)]:
        ring += a * np.sin(2 * np.pi * base * ratio * t) * np.exp(-t / tau)
    slap = bp(noise(d, rng), 600, 3500) * decay(n, 0.04)
    snap = hp(noise(0.006, rng), 2000)
    boom = sweep(105, 32, d, 0.55) * decay(n, 0.22) * 1.2
    body = sweep(210, 70, d) * decay(n, 0.07) * 0.8
    out = mix(attack(ring, 1) * 0.55, slap, snap, boom, body)
    out = sat(out, 1.5)
    return reverb(out, 0.5, 0.22, rng)


def swing(rng):
    d = 0.3
    n = int(d * SR)
    x = tt(d) / d
    g = lambda c, w: np.exp(-(((x - c) / w) ** 2))
    base = noise(d, rng)
    s = rng.uniform(-0.04, 0.04)
    out = (
        bp(base, 3000, 7000) * g(0.32 + s, 0.16)
        + bp(base, 1000, 2800) * g(0.46 + s, 0.2) * 0.9
        + bp(base, 300, 1000) * g(0.62 + s, 0.24) * 0.7
    )
    return attack(out, 6)[:n]


def arrow(rng):
    d = 0.32
    n = int(d * SR)
    t = tt(d)
    x = t / d
    twang = (sweep(230, 150, d) + 0.5 * sweep(460, 300, d)) * decay(n, 0.07)
    snap = hp(noise(0.006, rng), 2500) * 0.8
    whistle = np.sin(2 * np.pi * np.cumsum(3400 - 1300 * x) / SR) * np.sin(np.pi * x) ** 2 * 0.2
    air = bp(noise(d, rng), 2500, 6500) * np.sin(np.pi * x) ** 2 * 0.25
    return sat(mix(twang * 0.8, snap, whistle, air), 1.3)


def lightning(rng):
    d = 0.55
    n = int(d * SR)
    t = tt(d)
    crack = hp(noise(d, rng), 1500) * decay(n, 0.045)
    imp = np.zeros(n)
    count = int(d * 700)
    pos = (rng.exponential(0.12, count) * SR).astype(int)
    for p in pos[pos < n - 1]:
        imp[p] = rng.uniform(-1, 1)
    crackle = hp(imp, 2500) * 6.0 * decay(n, 0.2)
    zap = sweep(5200, 160, d, 0.35) * decay(n, 0.09) * 0.55
    buzz = lp(saw(58, n), 900) * decay(n, 0.17) * 0.6
    out = sat(mix(crack, crackle, zap, buzz), 1.8)
    return reverb(out, 0.3, 0.14, rng)


def kill(rng):
    d = 0.2
    n = int(d * SR)
    pop = sweep(rng.uniform(220, 270), 65, d) * decay(n, 0.055)
    crunch = lp(noise(d, rng), 1400) * decay(n, 0.04) * 0.7
    click = lp(noise(0.004, rng), 4000) * 0.5
    return sat(mix(pop, crunch, click)[:n], 1.5)


def player_hurt(rng):
    d = 0.42
    n = int(d * SR)
    x = tt(d) / d
    f0 = rng.uniform(112, 132) * (1.0 - 0.3 * x)
    src = saw(f0, n)
    voice = 1.0 * bp(src, 520, 780) + 0.65 * bp(src, 950, 1300) + 0.25 * bp(src, 2300, 2900)
    env = attack(np.ones(n), 25) * decay(n, 0.17)
    breath = bp(noise(d, rng), 900, 4200) * env * 0.18
    impact = sweep(130, 48, d) * decay(n, 0.055) * 1.1
    thud = lp(noise(0.02, rng), 1500) * 0.6
    voice = np.concatenate([np.zeros(int(0.012 * SR)), voice * env])[:n]
    return sat(mix(voice * 0.9, breath, impact, thud), 1.6)


def gameover(rng):
    d = 1.9
    n = int(d * SR)
    x = tt(d) / d
    f = 200.0 * np.exp(-1.15 * x)
    tone = lp(saw(f, n) + saw(f * 1.006, n), 1300) * attack(decay(n, 0.9), 15) * 0.5
    sub = sweep(75, 32, d, 0.8) * decay(n, 0.9)
    rumble = lp(noise(d, rng), 140) * decay(n, 0.8) * 1.2
    hit = sweep(110, 40, 0.4) * decay(int(0.4 * SR), 0.15)
    out = sat(mix(tone, sub, rumble, hit), 1.5)
    return reverb(out, 1.1, 0.3, rng)


def xp(rng):
    return bell([1568.0, 2352.0, 3136.0], [1.0, 0.4, 0.2], [0.1, 0.065, 0.04], 0.28)


def brass(f, d, rng):
    n = int(d * SR)
    s = saw(f, n) + saw(f * 1.004, n) + saw(f * 0.996, n)
    s = lp(s, 2600)
    env = attack(decay(n, d * 0.55), 18)
    return s * env


def levelup(rng):
    d = 1.5
    notes = [(523.25, 0.0), (659.25, 0.09), (783.99, 0.18), (1046.5, 0.27)]
    parts = []
    for f, o in notes:
        parts.append((brass(f, 1.1 - o * 0.5, rng) * 0.5, o))
        parts.append((bell([f * 2, f * 3], [0.3, 0.12], [0.3, 0.16], 0.7), o))
    chord = mix(*[(brass(f, 1.1, rng) * 0.35, 0.3) for f in (523.25, 659.25, 783.99, 1046.5)])
    out = mix(*parts, (chord, 0.0))
    return reverb(sat(out, 1.2), 0.9, 0.28, rng)


def evolve(rng):
    rise = 1.25
    n = int(rise * SR)
    x = tt(rise) / rise
    f = 170.0 * (8.0 ** x)
    ph = 2 * np.pi * np.cumsum(f) / SR
    tone = (np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.3 * np.sin(3 * ph)) * (x ** 2.2)
    shim = bp(noise(rise, rng), 3000, 9000) * (x ** 3) * (0.6 + 0.4 * np.sin(2 * np.pi * 14 * tt(rise))) * 0.5
    swell = lp(saw(f * 0.5, n), 1800) * (x ** 2) * 0.4
    rise_sig = mix(tone * 0.6, shim, swell)
    d2 = 1.0
    n2 = int(d2 * SR)
    boom = sweep(95, 30, d2, 0.6) * decay(n2, 0.35) * 1.3
    burst = lp(noise(d2, rng), 500) * decay(n2, 0.18)
    chime = bell([523.25, 783.99, 1046.5, 1568.0], [0.5, 0.4, 0.4, 0.25], [0.6, 0.5, 0.45, 0.3], d2)
    snap = hp(noise(0.01, rng), 2000) * 0.6
    out = mix(rise_sig, (sat(mix(boom, burst * 0.8, snap), 1.5), rise), (chime * 0.7, rise))
    return reverb(out, 1.3, 0.3, rng)


def chest(rng):
    d = 1.0
    n = int(d * SR)
    cd = 0.38
    cn = int(cd * SR)
    t = tt(cd)
    wob = 0.5 * np.cumsum(rng.normal(0, 1, cn)) / SR * 40
    f = 150 + 45 * np.sin(2 * np.pi * 6.5 * t) + 30 * np.sin(2 * np.pi * 2.1 * t) + wob * 60
    pulse = (0.5 + 0.5 * np.sin(2 * np.pi * 24 * t + 1.0)) ** 2
    win = np.sin(np.pi * t / cd) ** 0.7
    creak = (bp(saw(f, cn), 500, 1600) * 1.2 + lp(saw(f, cn), 700) * 0.4) * pulse * win * 0.6
    thunk = sweep(170, 70, 0.15) * decay(int(0.15 * SR), 0.04)
    thunk = mix(thunk, lp(noise(0.02, rng), 1200) * 0.5)
    chime = bell([1318.5, 1760.0, 2637.0, 3520.0], [0.5, 0.35, 0.3, 0.15], [0.35, 0.28, 0.2, 0.12], 0.6)
    out = mix(creak, (thunk, cd), (chime, cd + 0.02))
    return reverb(sat(out, 1.2), 0.45, 0.2, rng)


def boss(rng):
    d = 2.1
    n = int(d * SR)
    x = tt(d) / d
    f = (72 - 24 * x) * (1 + 0.02 * np.sin(2 * np.pi * 5.5 * tt(d)))
    src = saw(f, n) + 0.6 * saw(f * 2.01, n)
    g = lambda c, w: np.exp(-(((x - c) / w) ** 2))
    voice = bp(src, 200, 450) * g(0.12, 0.25) + bp(src, 450, 1000) * g(0.4, 0.25) * 1.3 + bp(src, 280, 600) * g(0.75, 0.3)
    grow = (0.6 + 0.4 * np.sin(2 * np.pi * 31 * tt(d))) * lp(noise(d, rng), 900) * 0.5
    env = attack(np.where(x < 0.5, 1.0, np.exp(-(x - 0.5) * 3.2)), 70)
    roar = sat((voice + grow) * env, 3.0)
    hit = sweep(85, 28, 0.6, 0.6) * decay(int(0.6 * SR), 0.28) * 1.6
    drone = lp(noise(d, rng), 160) * env * 0.6
    out = mix(roar * 0.9, hit, drone)
    return reverb(out, 1.4, 0.32, rng)


# (함수, 파일 접두어, 변형 수, 최대 진폭)
SOUNDS = [
    (hit_flesh, "sfx_hit_flesh", 4, 0.92),
    (hit_thump, "sfx_hit_thump", 3, 0.95),
    (hit_bone, "sfx_hit_bone", 3, 0.9),
    (hit_crit, "sfx_hit_crit", 1, 0.95),
    (swing, "sfx_swing", 3, 0.8),
    (arrow, "sfx_arrow", 1, 0.8),
    (lightning, "sfx_lightning", 1, 0.9),
    (kill, "sfx_kill", 2, 0.85),
    (player_hurt, "sfx_player_hurt", 2, 0.92),
    (gameover, "sfx_gameover", 1, 0.9),
    (xp, "sfx_xp", 1, 0.75),
    (levelup, "sfx_levelup", 1, 0.85),
    (evolve, "sfx_evolve", 1, 0.9),
    (chest, "sfx_chest", 1, 0.85),
    (boss, "sfx_boss", 1, 0.95),
]


def main():
    for i, (fn, prefix, count, peak) in enumerate(SOUNDS):
        for v in range(count):
            rng = np.random.default_rng(1000 * (i + 1) + v)
            name = prefix if count == 1 else f"{prefix}_{v + 1}"
            finish(fn(rng), peak, name)


if __name__ == "__main__":
    main()
