import type { Atlas } from './atlas';
import { GRID_CELL, GRID_DIM, MAX_MONSTERS, SPRITE_SCALE } from './config';
import { MONSTERS } from './data';
import { PSet } from './pset';

const CELLS = GRID_DIM * GRID_DIM;
const ELITE_SCALE = 1.9;

/**
 * 몬스터 수천 마리를 위한 데이터 지향 구조.
 * - 필드를 TypedArray로 분리(SoA)해 객체 할당과 GC를 없앤다.
 * - 공간 해시(토러스)로 근처 몬스터만 조회한다.
 * - 죽은 몬스터는 프레임 끝에서 한 번에 압축 제거한다. (프레임 도중 인덱스가 바뀌지 않는다)
 */
export class Monsters {
  n = 0;
  uidNext = 1;
  readonly x = new Float32Array(MAX_MONSTERS);
  readonly y = new Float32Array(MAX_MONSTERS);
  readonly hp = new Float32Array(MAX_MONSTERS);
  readonly kx = new Float32Array(MAX_MONSTERS);
  readonly ky = new Float32Array(MAX_MONSTERS);
  readonly flash = new Float32Array(MAX_MONSTERS);
  readonly anim = new Float32Array(MAX_MONSTERS);
  readonly spd = new Float32Array(MAX_MONSTERS);
  readonly rad = new Float32Array(MAX_MONSTERS);
  /** 회전 검이 이 몬스터를 마지막으로 때린 시각 */
  readonly orbitHit = new Float32Array(MAX_MONSTERS);
  readonly type = new Uint8Array(MAX_MONSTERS);
  readonly elite = new Uint8Array(MAX_MONSTERS);
  readonly uid = new Uint32Array(MAX_MONSTERS);

  private head = new Int32Array(CELLS).fill(-1);
  private next = new Int32Array(MAX_MONSTERS);
  private frame = 0;

  readonly set: PSet;
  private frames: [import('pixi.js').Texture, import('pixi.js').Texture][] = [];
  private white: [import('pixi.js').Texture, import('pixi.js').Texture][] = [];

  constructor(a: Atlas) {
    this.set = new PSet(a.base);
    for (const m of MONSTERS) {
      this.frames.push([a.tex[`${m.id}_0`], a.tex[`${m.id}_1`]]);
      this.white.push([a.tex[`${m.id}_0#w`], a.tex[`${m.id}_1#w`]]);
    }
  }

  private cell(x: number, y: number): number {
    return (Math.floor(x / GRID_CELL) & (GRID_DIM - 1)) + (Math.floor(y / GRID_CELL) & (GRID_DIM - 1)) * GRID_DIM;
  }

  spawn(type: number, x: number, y: number, hpMult: number, elite: boolean): void {
    if (this.n >= MAX_MONSTERS) return;
    const i = this.n++;
    const d = MONSTERS[type];
    this.x[i] = x; this.y[i] = y;
    this.hp[i] = d.hp * hpMult * (elite ? 12 : 1);
    this.kx[i] = this.ky[i] = 0;
    this.flash[i] = 0;
    this.anim[i] = Math.random();
    this.spd[i] = (0.85 + Math.random() * 0.3) * (elite ? 0.8 : 1);
    this.rad[i] = d.r * (elite ? ELITE_SCALE : 1);
    this.orbitHit[i] = -9;
    this.type[i] = type;
    this.elite[i] = elite ? 1 : 0;
    this.uid[i] = this.uidNext++;
  }

  private copy(from: number, to: number): void {
    this.x[to] = this.x[from]; this.y[to] = this.y[from]; this.hp[to] = this.hp[from];
    this.kx[to] = this.kx[from]; this.ky[to] = this.ky[from]; this.flash[to] = this.flash[from];
    this.anim[to] = this.anim[from]; this.spd[to] = this.spd[from]; this.rad[to] = this.rad[from];
    this.orbitHit[to] = this.orbitHit[from]; this.type[to] = this.type[from];
    this.elite[to] = this.elite[from]; this.uid[to] = this.uid[from];
  }

  /** 죽은 몬스터(hp<=0)를 콜백으로 알린 뒤 배열에서 제거한다. */
  compact(onDeath: (i: number) => void): void {
    let w = 0;
    for (let i = 0; i < this.n; i++) {
      if (this.hp[i] <= 0) { onDeath(i); continue; }
      if (w !== i) this.copy(i, w);
      w++;
    }
    this.n = w;
  }

  rebuildGrid(): void {
    this.head.fill(-1);
    for (let i = 0; i < this.n; i++) {
      const c = this.cell(this.x[i], this.y[i]);
      this.next[i] = this.head[c];
      this.head[c] = i;
    }
  }

  /** 추격, 넉백, 분리(겹침 해소). 모든 몬스터 이동. */
  move(dt: number, px: number, py: number, respawnR: number): void {
    this.frame++;
    const par = this.frame & 1;
    const { x, y, kx, ky, spd, flash, anim, rad, type } = this;
    const kd = Math.exp(-7 * dt);
    for (let i = 0; i < this.n; i++) {
      let dx = px - x[i], dy = py - y[i];
      const d2 = dx * dx + dy * dy;
      const d = Math.sqrt(d2) || 1;
      if (d > respawnR + 450) {
        // 너무 멀어진 몬스터는 플레이어 반대쪽 화면 밖으로 재배치해 밀도를 유지한다
        const a = Math.random() * Math.PI * 2;
        x[i] = px + Math.cos(a) * respawnR; y[i] = py + Math.sin(a) * respawnR;
        continue;
      }
      dx /= d; dy /= d;
      const s = MONSTERS[type[i]].speed * spd[i];
      x[i] += (dx * s + kx[i]) * dt;
      y[i] += (dy * s + ky[i]) * dt;
      kx[i] *= kd; ky[i] *= kd;
      if (flash[i] > 0) flash[i] -= dt;
      anim[i] += dt * 1.6;

      // 절반씩 번갈아 분리 계산(비용 절감)
      if ((i & 1) === par) {
        const cx = Math.floor(x[i] / GRID_CELL), cy = Math.floor(y[i] / GRID_CELL);
        let checks = 0;
        for (let oy = -1; oy <= 1 && checks < 7; oy++) {
          for (let ox = -1; ox <= 1 && checks < 7; ox++) {
            let j = this.head[((cx + ox) & (GRID_DIM - 1)) + ((cy + oy) & (GRID_DIM - 1)) * GRID_DIM];
            while (j !== -1 && checks < 7) {
              if (j !== i && j < this.n) {
                checks++;
                const ex = x[i] - x[j], ey = y[i] - y[j];
                const min = (rad[i] + rad[j]) * 0.7;
                const e2 = ex * ex + ey * ey;
                if (e2 < min * min) {
                  const e = Math.sqrt(e2) || 0.01;
                  const push = ((min - e) / min) * 90 * 2 * dt;
                  const nx = e2 < 0.0001 ? Math.random() - 0.5 : ex / e;
                  const ny = e2 < 0.0001 ? Math.random() - 0.5 : ey / e;
                  x[i] += nx * push; y[i] += ny * push;
                }
              }
              j = this.next[j];
            }
          }
        }
      }
    }
  }

  /** (x,y) 반경 r 안의 살아있는 몬스터 인덱스를 out에 담고 개수를 돌려준다. */
  query(x: number, y: number, r: number, out: Int32Array): number {
    const m = 36;
    const x0 = Math.floor((x - r - m) / GRID_CELL), x1 = Math.floor((x + r + m) / GRID_CELL);
    const y0 = Math.floor((y - r - m) / GRID_CELL), y1 = Math.floor((y + r + m) / GRID_CELL);
    let cnt = 0;
    const cap = out.length;
    for (let cy = y0; cy <= y1; cy++) {
      for (let cx = x0; cx <= x1; cx++) {
        let j = this.head[(cx & (GRID_DIM - 1)) + (cy & (GRID_DIM - 1)) * GRID_DIM];
        while (j !== -1) {
          if (j < this.n && this.hp[j] > 0) {
            const dx = this.x[j] - x, dy = this.y[j] - y;
            const rr = r + this.rad[j];
            if (dx * dx + dy * dy <= rr * rr && cnt < cap) out[cnt++] = j;
          }
          j = this.next[j];
        }
      }
    }
    return cnt;
  }

  /** 반경 안에서 가장 가까운 살아있는 몬스터 (선형 탐색, 무기 쿨다운마다만 호출) */
  nearest(x: number, y: number, maxR: number, exclude: number = -1): number {
    let best = -1, bd = maxR * maxR;
    for (let i = 0; i < this.n; i++) {
      if (this.hp[i] <= 0 || i === exclude) continue;
      const dx = this.x[i] - x, dy = this.y[i] - y;
      const d = dx * dx + dy * dy;
      if (d < bd) { bd = d; best = i; }
    }
    return best;
  }

  /** 렌더링용 파티클 갱신 */
  render(px: number): void {
    const n = this.n;
    this.set.setCount(n);
    for (let i = 0; i < n; i++) {
      const p = this.set.get(i);
      const t = this.type[i];
      const f = Math.floor(this.anim[i] * 2) & 1;
      p.texture = this.flash[i] > 0 ? this.white[t][f] : this.frames[t][f];
      const s = SPRITE_SCALE * (this.elite[i] ? 1.9 : 1);
      p.scaleX = this.x[i] < px ? s : -s;
      p.scaleY = s;
      p.x = this.x[i];
      p.y = this.y[i] - (f ? 0 : 2);
      p.tint = this.elite[i] && this.flash[i] <= 0 ? 0xffd870 : 0xffffff;
    }
    this.set.commit();
  }

  clear(): void {
    this.n = 0;
    this.uidNext = 1;
  }
}
