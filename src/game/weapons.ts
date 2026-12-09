import { Graphics } from 'pixi.js';
import type { Atlas } from './atlas';
import { MAX_PROJECTILES, SPRITE_SCALE } from './config';
import { WEAPON_MAX, type WeaponId } from './data';
import type { Game } from './game';
import { PSet } from './pset';

interface Owned { id: WeaponId; lvl: number; cd: number }
interface Proj {
  on: boolean; x: number; y: number; vx: number; vy: number; life: number; dmg: number; pierce: number; hit: number[];
}
interface Arc { x: number; y: number; dir: number; t: number; s: number }
interface Bolt { pts: number[]; t: number }

const tmp = new Int32Array(768);

export class Weapons {
  owned: Owned[] = [];
  /** 투사체, 검, 베기 이펙트용 ParticleContainer */
  readonly set: PSet;
  readonly bolts = new Graphics();
  private projs: Proj[] = [];
  private arcs: Arc[] = [];
  private boltList: Bolt[] = [];
  private orbitAngle = 0;
  private bladeCount = 0;
  private pending: { t: number; dir: number; l: number }[] = [];
  private a: Atlas;

  constructor(private g: Game, a: Atlas) {
    this.a = a;
    this.set = new PSet(a.base);
    for (let i = 0; i < MAX_PROJECTILES; i++) this.projs.push({ on: false, x: 0, y: 0, vx: 0, vy: 0, life: 0, dmg: 0, pierce: 0, hit: [] });
  }

  reset(): void {
    this.owned = [];
    for (const p of this.projs) p.on = false;
    this.arcs.length = 0;
    this.boltList.length = 0;
    this.pending.length = 0;
    this.bladeCount = 0;
    this.bolts.clear();
  }

  level(id: WeaponId): number {
    return this.owned.find((w) => w.id === id)?.lvl ?? 0;
  }

  add(id: WeaponId): void {
    const w = this.owned.find((o) => o.id === id);
    if (w) w.lvl = Math.min(WEAPON_MAX, w.lvl + 1);
    else this.owned.push({ id, lvl: 1, cd: 0.2 });
  }

  update(dt: number): void {
    const st = this.g.stats;
    for (const w of this.owned) {
      if (w.id === 'orbit') continue;
      w.cd -= dt;
      if (w.cd > 0) continue;
      switch (w.id) {
        case 'slash': w.cd = 1.05 * st.cdr; this.fireSlash(w.lvl); break;
        case 'arrow': w.cd = 0.85 * st.cdr; this.fireArrows(w.lvl); break;
        case 'lightning': w.cd = 1.5 * st.cdr; this.fireLightning(w.lvl); break;
      }
    }
    for (let i = this.pending.length - 1; i >= 0; i--) {
      const q = this.pending[i];
      q.t -= dt;
      if (q.t <= 0) { this.pending.splice(i, 1); this.doSlash(q.dir, q.l); }
    }
    this.updateOrbit(dt);
    this.updateProjectiles(dt);
    this.render(dt);
  }

  // ---------- 검격 ----------
  private fireSlash(l: number): void {
    const p = this.g.player;
    const dir = p.face;
    this.doSlash(dir, l);
    // 레벨 4부터 반대쪽도 약간 늦게 한 번 더 벤다(시뮬레이션 시간 기준)
    if (l >= 4) this.pending.push({ t: 0.11, dir: -dir, l });
  }

  private doSlash(dir: number, l: number): void {
    const g = this.g, st = g.stats, p = g.player, m = g.monsters;
    const halfW = (78 + 9 * l) * st.area, halfH = (40 + 3 * l) * st.area;
    const cx = p.x + dir * halfW * 0.75, cy = p.y;
    const dmg = (16 + 6 * l) * st.might;
    g.sfx.swing();
    this.arcs.push({ x: p.x + dir * halfW * 0.3, y: p.y, dir, t: 0, s: halfW / 15 });
    const q = Math.max(halfW, halfH);
    const cnt = m.query(cx, cy, q, tmp);
    let hits = 0;
    for (let k = 0; k < cnt; k++) {
      const i = tmp[k];
      const ex = (m.x[i] - cx) / (halfW + m.rad[i] * 0.5), ey = (m.y[i] - cy) / (halfH + m.rad[i] * 0.5);
      if (ex * ex + ey * ey > 1) continue;
      g.hit(i, dmg, dir, (m.y[i] - p.y) * 0.004, 420);
      hits++;
    }
    if (hits > 0) {
      g.fx.addShake(Math.min(0.35, 0.1 + hits * 0.02));
      if (hits >= 3) g.fx.addHitstop(0.03);
    }
  }

  // ---------- 회전 검 ----------
  private updateOrbit(dt: number): void {
    const l = this.level('orbit');
    this.bladeCount = l === 0 ? 0 : 2 + Math.floor(l / 2);
    if (l === 0) return;
    const g = this.g, st = g.stats, p = g.player, m = g.monsters;
    this.orbitAngle += dt * (3.2 + 0.25 * l);
    const R = 82 * st.area;
    const dmg = (11 + 4 * l) * st.might;
    for (let b = 0; b < this.bladeCount; b++) {
      const a = this.orbitAngle + (b * Math.PI * 2) / this.bladeCount;
      const bx = p.x + Math.cos(a) * R, by = p.y + Math.sin(a) * R;
      const cnt = m.query(bx, by, 17 * st.area, tmp);
      for (let k = 0; k < cnt; k++) {
        const i = tmp[k];
        if (g.time - m.orbitHit[i] < 0.32) continue;
        m.orbitHit[i] = g.time;
        const dx = m.x[i] - p.x, dy = m.y[i] - p.y, d = Math.hypot(dx, dy) || 1;
        g.hit(i, dmg, dx / d, dy / d, 300);
      }
    }
  }

  // ---------- 화살 ----------
  private fireArrows(l: number): void {
    const g = this.g, st = g.stats, p = g.player, m = g.monsters;
    const count = 1 + Math.floor(l / 2);
    const pierce = 1 + Math.floor(l / 3);
    const dmg = (10 + 4 * l) * st.might;
    const first = m.nearest(p.x, p.y, 700);
    if (first < 0) return;
    g.sfx.arrow();
    const picked: number[] = [first];
    for (let k = 1; k < count; k++) {
      let best = -1, bd = 1e12;
      for (let i = 0; i < m.n; i++) {
        if (m.hp[i] <= 0 || picked.includes(i)) continue;
        const dx = m.x[i] - p.x, dy = m.y[i] - p.y, d = dx * dx + dy * dy;
        if (d < bd && d < 700 * 700) { bd = d; best = i; }
      }
      picked.push(best);
    }
    picked.forEach((idx, k) => {
      const t = idx >= 0 ? idx : first;
      let a = Math.atan2(m.y[t] - p.y, m.x[t] - p.x);
      if (idx < 0) a += (k % 2 ? 1 : -1) * 0.18 * Math.ceil(k / 2);
      const pr = this.projs.find((q) => !q.on);
      if (!pr) return;
      pr.on = true; pr.x = p.x; pr.y = p.y; pr.vx = Math.cos(a) * 640; pr.vy = Math.sin(a) * 640;
      pr.life = 1.1; pr.dmg = dmg; pr.pierce = pierce; pr.hit.length = 0;
    });
  }

  private updateProjectiles(dt: number): void {
    const g = this.g, m = g.monsters;
    for (const pr of this.projs) {
      if (!pr.on) continue;
      pr.x += pr.vx * dt; pr.y += pr.vy * dt;
      pr.life -= dt;
      if (pr.life <= 0) { pr.on = false; continue; }
      const cnt = m.query(pr.x, pr.y, 8, tmp);
      for (let k = 0; k < cnt && pr.on; k++) {
        const i = tmp[k];
        const u = m.uid[i];
        if (pr.hit.includes(u)) continue;
        pr.hit.push(u);
        const sp = Math.hypot(pr.vx, pr.vy);
        g.hit(i, pr.dmg, pr.vx / sp, pr.vy / sp, 260);
        if (--pr.pierce <= 0) pr.on = false;
      }
    }
  }

  // ---------- 번개 ----------
  private fireLightning(l: number): void {
    const g = this.g, st = g.stats, p = g.player, m = g.monsters;
    const chain = 2 + l;
    const dmg = (22 + 8 * l) * st.might;
    const range = 460 * st.area;
    // 첫 목표: 사거리 안에서 무작위(가까운 쪽 편향)
    const cands: number[] = [];
    for (let i = 0; i < m.n && cands.length < 40; i++) {
      if (m.hp[i] <= 0) continue;
      const dx = m.x[i] - p.x, dy = m.y[i] - p.y;
      if (dx * dx + dy * dy < range * range) cands.push(i);
    }
    if (cands.length === 0) return;
    let cur = cands[Math.floor(Math.random() * cands.length)];
    const hitSet: number[] = [];
    const pts: number[] = [p.x, p.y - 20];
    g.sfx.zap();
    for (let c = 0; c < chain && cur >= 0; c++) {
      hitSet.push(cur);
      const tx = m.x[cur], ty = m.y[cur];
      const px = pts[pts.length - 2], py = pts[pts.length - 1];
      const segs = 5;
      for (let s = 1; s <= segs; s++) {
        const f = s / segs;
        const nx = px + (tx - px) * f, ny = py + (ty - py) * f;
        const j = s === segs ? 0 : (Math.random() - 0.5) * 26;
        pts.push(nx + j, ny + j * 0.7);
      }
      const dx = tx - px, dy = ty - py, d = Math.hypot(dx, dy) || 1;
      g.hit(cur, dmg, dx / d, dy / d, 160);
      // 다음 목표: 현재 위치에서 가장 가까운, 아직 맞지 않은 적
      let best = -1, bd = 230 * 230;
      for (let i = 0; i < m.n; i++) {
        if (m.hp[i] <= 0 || hitSet.includes(i)) continue;
        const ex = m.x[i] - tx, ey = m.y[i] - ty, e = ex * ex + ey * ey;
        if (e < bd) { bd = e; best = i; }
      }
      cur = best;
    }
    this.boltList.push({ pts, t: 0 });
    g.fx.addShake(0.12);
  }

  // ---------- 렌더 ----------
  private render(dt: number): void {
    const tex = this.a.tex;
    const g = this.g;
    let n = 0;
    for (const pr of this.projs) if (pr.on) n++;
    const total = n + this.bladeCount + this.arcs.length;
    this.set.setCount(total);
    let pi = 0;

    // 검
    for (let b = 0; b < this.bladeCount; b++) {
      const a = this.orbitAngle + (b * Math.PI * 2) / this.bladeCount;
      const R = 82 * g.stats.area;
      const p = this.set.get(pi++);
      p.texture = tex['proj_orbit_blade'];
      p.x = g.player.x + Math.cos(a) * R; p.y = g.player.y + Math.sin(a) * R;
      p.rotation = a + Math.PI / 2;
      p.scaleX = p.scaleY = SPRITE_SCALE * 1.1;
      p.alpha = 1; p.tint = 0xffffff;
    }
    // 화살
    for (const pr of this.projs) {
      if (!pr.on) continue;
      const p = this.set.get(pi++);
      p.texture = tex['proj_arrow'];
      p.x = pr.x; p.y = pr.y; p.rotation = Math.atan2(pr.vy, pr.vx);
      p.scaleX = p.scaleY = SPRITE_SCALE; p.alpha = 1; p.tint = 0xffffff;
    }
    // 베기
    let w = 0;
    for (let i = 0; i < this.arcs.length; i++) {
      const ar = this.arcs[i];
      ar.t += dt;
      if (ar.t > 0.2) continue;
      this.arcs[w++] = ar;
    }
    this.arcs.length = w;
    for (const ar of this.arcs) {
      if (pi >= total) break;
      const f = ar.t / 0.2;
      const p = this.set.get(pi++);
      p.texture = tex['fx_slash_arc'];
      p.x = g.player.x + ar.dir * (ar.s * 15 * 0.3) + 0; p.y = g.player.y;
      p.rotation = 0;
      const s = ar.s * (0.85 + f * 0.3);
      p.scaleX = ar.dir * s; p.scaleY = s * 0.85;
      p.alpha = 1 - f * f; p.tint = 0xffffff;
    }
    // 위에서 아크가 줄어 total보다 적게 쓴 경우 남는 파티클 제거
    this.set.setCount(pi);
    this.set.commit();

    // 번개
    const gr = this.bolts;
    gr.clear();
    let wb = 0;
    for (let i = 0; i < this.boltList.length; i++) {
      const b = this.boltList[i];
      b.t += dt;
      if (b.t > 0.18) continue;
      this.boltList[wb++] = b;
    }
    this.boltList.length = wb;
    for (const b of this.boltList) {
      const a = 1 - b.t / 0.18;
      gr.moveTo(b.pts[0], b.pts[1]);
      for (let i = 2; i < b.pts.length; i += 2) gr.lineTo(b.pts[i], b.pts[i + 1]);
      gr.stroke({ width: 9, color: 0x40a0f0, alpha: a * 0.45 });
      gr.moveTo(b.pts[0], b.pts[1]);
      for (let i = 2; i < b.pts.length; i += 2) gr.lineTo(b.pts[i], b.pts[i + 1]);
      gr.stroke({ width: 3, color: 0xffffff, alpha: a });
    }
  }
}
