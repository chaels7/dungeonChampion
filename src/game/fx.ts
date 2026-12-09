import type { Atlas } from './atlas';
import { MAX_DEBRIS, SPRITE_SCALE } from './config';
import { PSet } from './pset';

interface Num {
  x: number; y: number; vy: number; t: number; life: number; v: number; crit: boolean; s: number;
}

const KIND_DOT = 0, KIND_PUFF = 1, KIND_SPARK = 2;

/** 파편, 연기, 불꽃, 데미지 숫자, 화면 흔들림, 히트스톱 */
export class Fx {
  readonly debris: PSet;
  readonly digits: PSet;
  private a: Atlas;

  // 파편 SoA
  private n = 0;
  private x = new Float32Array(MAX_DEBRIS);
  private y = new Float32Array(MAX_DEBRIS);
  private vx = new Float32Array(MAX_DEBRIS);
  private vy = new Float32Array(MAX_DEBRIS);
  private life = new Float32Array(MAX_DEBRIS);
  private max = new Float32Array(MAX_DEBRIS);
  private size = new Float32Array(MAX_DEBRIS);
  private col = new Uint32Array(MAX_DEBRIS);
  private kind = new Uint8Array(MAX_DEBRIS);
  private grav = new Float32Array(MAX_DEBRIS);

  private nums: Num[] = [];

  trauma = 0;
  hitstop = 0;
  private hitstopCool = 0;

  constructor(a: Atlas) {
    this.a = a;
    this.debris = new PSet(a.base);
    this.digits = new PSet(a.base);
  }

  get debrisCount(): number { return this.n; }
  get numberCount(): number { return this.nums.length; }

  addShake(v: number): void { this.trauma = Math.min(1, this.trauma + v); }

  /** 짧게 시간을 멈춰 묵직한 타격감을 준다. 연속 발동은 막는다. */
  addHitstop(sec: number): void {
    if (this.hitstopCool > 0) return;
    this.hitstop = Math.max(this.hitstop, sec);
    this.hitstopCool = 0.22;
  }

  private emit(kind: number, x: number, y: number, vx: number, vy: number, life: number, size: number, col: number, grav: number): void {
    if (this.n >= MAX_DEBRIS) return;
    const i = this.n++;
    this.x[i] = x; this.y[i] = y; this.vx[i] = vx; this.vy[i] = vy;
    this.life[i] = life; this.max[i] = life; this.size[i] = size; this.col[i] = col;
    this.kind[i] = kind; this.grav[i] = grav;
  }

  /** 타격 불꽃과 피 */
  hitBurst(x: number, y: number, dx: number, dy: number, crit: boolean, blood: number): void {
    const cnt = crit ? 7 : 2;
    for (let k = 0; k < cnt; k++) {
      const a = Math.atan2(dy, dx) + (Math.random() - 0.5) * 1.6;
      const sp = 140 + Math.random() * 260;
      this.emit(KIND_DOT, x, y, Math.cos(a) * sp, Math.sin(a) * sp - 40, 0.35 + Math.random() * 0.25, 1.4 + Math.random() * 1.6, blood, 520);
    }
    this.emit(KIND_SPARK, x, y, 0, 0, crit ? 0.2 : 0.12, crit ? 3.2 : 1.7, crit ? 0xffd040 : 0xffffff, 0);
  }

  deathBurst(x: number, y: number, blood: number, big: boolean): void {
    const cnt = big ? 22 : 7;
    for (let k = 0; k < cnt; k++) {
      const a = Math.random() * Math.PI * 2;
      const sp = 80 + Math.random() * (big ? 420 : 260);
      this.emit(KIND_DOT, x, y, Math.cos(a) * sp, Math.sin(a) * sp - 60, 0.4 + Math.random() * 0.4, 1.6 + Math.random() * 2, k % 3 === 0 ? 0xe8e0c8 : blood, 560);
    }
    this.emit(KIND_PUFF, x, y, 0, 0, big ? 0.45 : 0.28, big ? 4.5 : 2.6, 0x8a8298, 0);
  }

  /** 피해량 숫자 (비트맵 폰트 파티클) */
  number(x: number, y: number, v: number, crit: boolean): void {
    if (this.nums.length >= 48) return;
    if (!crit && this.nums.length >= 24 && Math.random() < 0.6) return;
    this.nums.push({ x: x + (Math.random() - 0.5) * 18, y: y - 14, vy: crit ? -150 : -95, t: 0, life: crit ? 0.8 : 0.55, v: Math.max(1, Math.round(v)), crit, s: crit ? 5 : 3 });
  }

  update(dt: number, rawDt: number): void {
    if (this.hitstopCool > 0) this.hitstopCool -= rawDt;
    this.trauma = Math.max(0, this.trauma - rawDt * 1.8);

    const { tex } = this.a;
    // 파편
    let w = 0;
    for (let i = 0; i < this.n; i++) {
      this.life[i] -= dt;
      if (this.life[i] <= 0) continue;
      if (w !== i) {
        this.x[w] = this.x[i]; this.y[w] = this.y[i]; this.vx[w] = this.vx[i]; this.vy[w] = this.vy[i];
        this.life[w] = this.life[i]; this.max[w] = this.max[i]; this.size[w] = this.size[i];
        this.col[w] = this.col[i]; this.kind[w] = this.kind[i]; this.grav[w] = this.grav[i];
      }
      this.vy[w] += this.grav[w] * dt;
      const drag = this.kind[w] === KIND_PUFF ? 0 : Math.exp(-2.2 * dt);
      if (this.kind[w] !== KIND_PUFF) { this.vx[w] *= drag; }
      this.x[w] += this.vx[w] * dt;
      this.y[w] += this.vy[w] * dt;
      w++;
    }
    this.n = w;
    this.debris.setCount(w);
    for (let i = 0; i < w; i++) {
      const p = this.debris.get(i);
      const k = this.kind[i];
      const f = this.life[i] / this.max[i];
      p.texture = k === KIND_DOT ? tex['fx_dot'] : k === KIND_PUFF ? tex['fx_puff'] : tex['fx_spark'];
      p.x = this.x[i]; p.y = this.y[i];
      const s = k === KIND_PUFF ? this.size[i] * (1.6 - f * 0.6) : this.size[i] * (k === KIND_SPARK ? 0.6 + f * 0.6 : 1);
      p.scaleX = p.scaleY = s * (k === KIND_SPARK ? SPRITE_SCALE / 1.5 : 1);
      p.tint = this.col[i];
      p.alpha = k === KIND_PUFF ? f * 0.7 : Math.min(1, f * 2.2);
    }
    this.debris.commit();

    // 숫자
    let used = 0;
    let wn = 0;
    for (let i = 0; i < this.nums.length; i++) {
      const nm = this.nums[i];
      nm.t += dt;
      if (nm.t >= nm.life) continue;
      this.nums[wn++] = nm;
      nm.y += nm.vy * dt;
      nm.vy *= Math.exp(-3 * dt);
      used += String(nm.v).length;
    }
    this.nums.length = wn;
    this.digits.setCount(used);
    let pi = 0;
    for (const nm of this.nums) {
      const str = String(nm.v);
      const pop = nm.t < 0.1 ? 1.5 - nm.t * 5 : 1;
      const s = nm.s * pop;
      const adv = 4 * s;
      const x0 = nm.x - ((str.length - 1) * adv) / 2;
      const a = nm.t > nm.life - 0.2 ? (nm.life - nm.t) / 0.2 : 1;
      for (let c = 0; c < str.length; c++) {
        const p = this.digits.get(pi++);
        p.texture = tex['d' + str[c]];
        p.x = x0 + c * adv; p.y = nm.y;
        p.scaleX = p.scaleY = s;
        p.tint = nm.crit ? 0xffb020 : 0xffffff;
        p.alpha = a;
      }
    }
    this.digits.commit();
  }

  reset(): void {
    this.n = 0;
    this.nums.length = 0;
    this.trauma = 0;
    this.hitstop = 0;
  }
}
