/** WebAudio 합성 효과음(임시). 정식 사운드는 docs/ASSETS.md 5장 참고. */
export class Sfx {
  private ctx: AudioContext | null = null;
  private master!: GainNode;
  private noiseBuf!: AudioBuffer;
  private last: Record<string, number> = {};
  muted = false;

  unlock(): void {
    if (!this.ctx) {
      const AC = window.AudioContext || (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext;
      if (!AC) return;
      this.ctx = new AC();
      this.master = this.ctx.createGain();
      this.master.gain.value = 0.35;
      const comp = this.ctx.createDynamicsCompressor();
      this.master.connect(comp).connect(this.ctx.destination);
      const len = this.ctx.sampleRate;
      this.noiseBuf = this.ctx.createBuffer(1, len, this.ctx.sampleRate);
      const d = this.noiseBuf.getChannelData(0);
      for (let i = 0; i < len; i++) d[i] = Math.random() * 2 - 1;
    }
    if (this.ctx.state === 'suspended') void this.ctx.resume();
  }

  /** key별 최소 간격(초). 몬스터가 많을 때 소리가 뭉개지는 것을 막는다. */
  private gate(key: string, gap: number): boolean {
    if (!this.ctx || this.muted) return false;
    const t = this.ctx.currentTime;
    if (t - (this.last[key] ?? -1) < gap) return false;
    this.last[key] = t;
    return true;
  }

  private tone(f0: number, f1: number, dur: number, type: OscillatorType, vol: number): void {
    const c = this.ctx!, t = c.currentTime;
    const o = c.createOscillator(), g = c.createGain();
    o.type = type;
    o.frequency.setValueAtTime(f0, t);
    o.frequency.exponentialRampToValueAtTime(Math.max(20, f1), t + dur);
    g.gain.setValueAtTime(vol, t);
    g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    o.connect(g).connect(this.master);
    o.start(t);
    o.stop(t + dur + 0.02);
  }

  private noise(dur: number, vol: number, hp: number): void {
    const c = this.ctx!, t = c.currentTime;
    const s = c.createBufferSource(), f = c.createBiquadFilter(), g = c.createGain();
    s.buffer = this.noiseBuf;
    f.type = 'highpass';
    f.frequency.value = hp;
    g.gain.setValueAtTime(vol, t);
    g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    s.connect(f).connect(g).connect(this.master);
    s.start(t, Math.random() * 0.8);
    s.stop(t + dur + 0.02);
  }

  hit(crit: boolean, bone: boolean): void {
    if (crit) {
      if (!this.gate('crit', 0.06)) return;
      this.tone(900, 300, 0.12, 'square', 0.18);
      this.tone(120, 50, 0.18, 'sine', 0.35);
      this.noise(0.1, 0.25, 1500);
      return;
    }
    if (!this.gate('hit', 0.035)) return;
    const p = 0.85 + Math.random() * 0.4;
    if (bone) { this.noise(0.06, 0.2, 2500); this.tone(500 * p, 200, 0.05, 'square', 0.08); }
    else { this.noise(0.07, 0.22, 900); this.tone(180 * p, 70, 0.07, 'triangle', 0.22); }
  }
  kill(): void {
    if (!this.gate('kill', 0.05)) return;
    this.tone(320 + Math.random() * 80, 90, 0.1, 'square', 0.1);
  }
  swing(): void {
    if (!this.gate('swing', 0.08)) return;
    this.noise(0.14, 0.2, 600);
  }
  arrow(): void {
    if (!this.gate('arrow', 0.05)) return;
    this.tone(700, 200, 0.07, 'sawtooth', 0.07);
  }
  zap(): void {
    if (!this.gate('zap', 0.1)) return;
    this.tone(1400, 120, 0.18, 'sawtooth', 0.14);
    this.noise(0.15, 0.2, 3000);
  }
  xp(step: number): void {
    if (!this.gate('xp', 0.04)) return;
    this.tone(600 + Math.min(step, 12) * 60, 900 + Math.min(step, 12) * 60, 0.06, 'sine', 0.1);
  }
  levelUp(): void {
    if (!this.ctx) return;
    [523, 659, 784, 1047].forEach((f, i) => setTimeout(() => this.tone(f, f, 0.18, 'square', 0.12), i * 80));
  }
  hurt(): void {
    if (!this.gate('hurt', 0.1)) return;
    this.tone(220, 60, 0.25, 'sawtooth', 0.3);
    this.noise(0.15, 0.25, 300);
  }
  dead(): void {
    if (!this.ctx) return;
    this.tone(300, 40, 0.8, 'sawtooth', 0.3);
  }
}
