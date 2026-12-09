import { Application, Container, Sprite, Texture, TilingSprite } from 'pixi.js';
import { buildAtlas, type Atlas } from './atlas';
import { Sfx } from './audio';
import {
  MAX_GEMS, MAX_MONSTERS, PLAYER_BASE_SPEED, PLAYER_MAX_HP, PLAYER_RADIUS, SPRITE_SCALE,
} from './config';
import { MONSTERS, PASSIVES, WEAPONS, WEAPON_MAX, xpNeeded, type PassiveId, type WeaponId } from './data';
import { Fx } from './fx';
import { Input } from './input';
import { Monsters } from './monsters';
import { PSet } from './pset';
import { Ui, type Choice } from './ui';
import { Weapons } from './weapons';

export type State = 'title' | 'playing' | 'levelup' | 'dead';

export interface Stats {
  might: number; haste: number; cdr: number; area: number; magnet: number; crit: number; maxHp: number;
}

const BLOOD = 0xb02020;
const hitBuf = new Int32Array(64);

export class Game {
  state: State = 'title';
  time = 0;
  kills = 0;
  stats!: Stats;
  passives: Partial<Record<PassiveId, number>> = {};

  readonly sfx = new Sfx();
  app!: Application;
  atlas!: Atlas;
  monsters!: Monsters;
  weapons!: Weapons;
  fx!: Fx;
  ui = new Ui();
  input!: Input;

  player = { x: 0, y: 0, hp: PLAYER_MAX_HP, face: 1, iframes: 0, level: 1, xp: 0, anim: 0, flash: 0, moving: false };

  private world = new Container();
  private floor!: TilingSprite;
  private pSprite!: Sprite;
  private shadow!: Sprite;
  private hpBg!: Sprite;
  private hpBar!: Sprite;
  private gems!: PSet;
  private gn = 0;
  private gx = new Float32Array(MAX_GEMS);
  private gy = new Float32Array(MAX_GEMS);
  private gv = new Float32Array(MAX_GEMS);
  private gp = new Uint8Array(MAX_GEMS);
  private gs = new Float32Array(MAX_GEMS);

  private camX = 0;
  private camY = 0;
  private zoom = 1;
  private waveTimer = 30;
  private eliteTimer = 60;
  private xpStep = 0;
  private xpStepT = 0;
  private fps = 60;
  private pendingLevels = 0;
  /** ?stress=N 디버그: 몬스터를 N마리로 유지 */
  stress = 0;

  async init(host: HTMLElement): Promise<void> {
    const app = new Application();
    await app.init({
      background: '#14101c', resizeTo: window, antialias: false,
      resolution: Math.min(window.devicePixelRatio || 1, 2), autoDensity: true, powerPreference: 'high-performance',
    });
    host.appendChild(app.canvas);
    this.app = app;
    this.atlas = buildAtlas();
    const a = this.atlas;

    this.floor = new TilingSprite({ texture: a.floor, width: app.screen.width, height: app.screen.height });
    this.monsters = new Monsters(a);
    this.fx = new Fx(a);
    this.weapons = new Weapons(this, a);
    this.gems = new PSet(a.base);

    this.shadow = new Sprite(a.tex['fx_shadow']);
    this.shadow.anchor.set(0.5, 0.5);
    this.shadow.scale.set(SPRITE_SCALE);
    this.pSprite = new Sprite(a.tex['hero_warrior_0']);
    this.pSprite.anchor.set(0.5, 0.75);
    this.hpBg = new Sprite(Texture.WHITE);
    this.hpBg.tint = 0x14101c;
    this.hpBg.width = 44; this.hpBg.height = 7;
    this.hpBar = new Sprite(Texture.WHITE);
    this.hpBar.tint = 0xc02828;
    this.hpBar.height = 3;

    this.world.addChild(
      this.gems.container, this.shadow, this.monsters.set.container, this.pSprite,
      this.weapons.set.container, this.weapons.bolts, this.fx.debris.container, this.fx.digits.container,
      this.hpBg, this.hpBar,
    );
    app.stage.addChild(this.floor, this.world);

    this.input = new Input(app.canvas, document.getElementById('joybase')!, document.getElementById('joyknob')!);
    window.addEventListener('pointerdown', () => this.sfx.unlock(), { once: false });
    window.addEventListener('keydown', () => this.sfx.unlock());
    window.addEventListener('resize', () => this.layout());
    this.layout();

    app.ticker.add((t) => this.frame(Math.min(t.deltaMS / 1000, 1 / 20), t.deltaMS / 1000));

    const q = new URLSearchParams(location.search);
    this.stress = Number(q.get('stress') || 0);
    if (q.has('auto') || this.stress > 0) this.start((q.get('weapon') as WeaponId) || 'slash');
    else this.ui.title((w) => this.start(w));
  }

  private layout(): void {
    const w = this.app.screen.width, h = this.app.screen.height;
    this.zoom = Math.min(1.4, Math.max(0.6, Math.min(w, h) / 760));
    this.floor.width = w; this.floor.height = h;
  }

  // ---------- 시작/종료 ----------
  start(weapon: WeaponId): void {
    this.time = 0; this.kills = 0;
    this.passives = {};
    this.stats = { might: 1, haste: 1, cdr: 1, area: 1, magnet: 90, crit: 0.08, maxHp: PLAYER_MAX_HP };
    Object.assign(this.player, { x: 0, y: 0, hp: PLAYER_MAX_HP, face: 1, iframes: 0, level: 1, xp: 0, anim: 0, flash: 0 });
    this.monsters.clear();
    this.weapons.reset();
    this.fx.reset();
    this.gn = 0;
    this.waveTimer = 30; this.eliteTimer = 60;
    this.pendingLevels = 0;
    this.camX = 0; this.camY = 0;
    this.weapons.add(weapon);
    if (this.stress > 0) {
      (['slash', 'orbit', 'arrow', 'lightning'] as WeaponId[]).forEach((w) => { for (let i = 0; i < 5; i++) this.weapons.add(w); });
      this.time = 600;
    }
    this.state = 'playing';
    this.ui.hud_(true);
    this.ui.hide();
  }

  private die(): void {
    this.state = 'dead';
    this.sfx.dead();
    this.fx.addShake(1);
    this.ui.gameOver({ time: this.time, kills: this.kills, level: this.player.level }, () => {
      this.ui.title((w) => this.start(w));
    });
  }

  // ---------- 전투 ----------
  /** 몬스터 i에게 피해. 치명타, 넉백, 파편, 숫자, 소리를 한 곳에서 처리한다. */
  hit(i: number, dmg: number, dx: number, dy: number, kb: number): void {
    const m = this.monsters;
    if (m.hp[i] <= 0) return;
    const crit = Math.random() < this.stats.crit;
    if (crit) dmg *= 2;
    m.hp[i] -= dmg;
    m.flash[i] = 0.09;
    const heavy = m.elite[i] ? 0.25 : 1;
    m.kx[i] += dx * kb * heavy;
    m.ky[i] += dy * kb * heavy;
    const bone = MONSTERS[m.type[i]].bone === true;
    this.fx.hitBurst(m.x[i], m.y[i], dx, dy, crit, bone ? 0xe8e0c8 : BLOOD);
    this.fx.number(m.x[i], m.y[i], dmg, crit);
    this.sfx.hit(crit, bone);
    if (crit) {
      this.fx.addShake(0.18);
      this.fx.addHitstop(0.04);
    }
  }

  private contact(dt: number): void {
    const p = this.player;
    if (p.iframes > 0) { p.iframes -= dt; return; }
    const cnt = this.monsters.query(p.x, p.y, PLAYER_RADIUS, hitBuf);
    if (cnt === 0) return;
    let dmg = 0;
    for (let k = 0; k < cnt; k++) dmg = Math.max(dmg, MONSTERS[this.monsters.type[hitBuf[k]]].dmg);
    dmg += Math.min(cnt - 1, 6) * 1.5;
    p.hp -= dmg;
    p.iframes = 0.55;
    p.flash = 0.15;
    this.sfx.hurt();
    this.fx.addShake(0.55);
    this.fx.number(p.x, p.y - 20, dmg, false);
    if (p.hp <= 0) this.die();
  }

  private onDeath = (i: number): void => {
    const m = this.monsters;
    this.kills++;
    const t = m.type[i];
    const el = m.elite[i] === 1;
    this.fx.deathBurst(m.x[i], m.y[i], MONSTERS[t].bone ? 0xe8e0c8 : BLOOD, el);
    this.dropGem(m.x[i], m.y[i], el ? 30 : MONSTERS[t].xp);
    this.sfx.kill();
    if (el) { this.fx.addHitstop(0.08); this.fx.addShake(0.6); }
    else this.fx.addShake(0.02);
  };

  // ---------- 경험치 보석 ----------
  private dropGem(x: number, y: number, v: number): void {
    if (this.gn >= MAX_GEMS) { this.gv[Math.floor(Math.random() * MAX_GEMS)] += v; return; }
    const i = this.gn++;
    this.gx[i] = x + (Math.random() - 0.5) * 10; this.gy[i] = y + (Math.random() - 0.5) * 10;
    this.gv[i] = v; this.gp[i] = 0; this.gs[i] = 0;
  }

  private updateGems(dt: number): void {
    const p = this.player, mr = this.stats.magnet, mr2 = mr * mr;
    for (let i = 0; i < this.gn; i++) {
      const dx = p.x - this.gx[i], dy = p.y - this.gy[i];
      const d2 = dx * dx + dy * dy;
      if (!this.gp[i] && d2 < mr2) this.gp[i] = 1;
      if (this.gp[i]) {
        this.gs[i] = Math.min(900, this.gs[i] + 2200 * dt);
        const d = Math.sqrt(d2) || 1;
        this.gx[i] += (dx / d) * this.gs[i] * dt;
        this.gy[i] += (dy / d) * this.gs[i] * dt;
      }
      if (d2 < 22 * 22) {
        p.xp += this.gv[i];
        this.xpStep++; this.xpStepT = 0.25;
        this.sfx.xp(this.xpStep);
        const l = --this.gn;
        this.gx[i] = this.gx[l]; this.gy[i] = this.gy[l]; this.gv[i] = this.gv[l]; this.gp[i] = this.gp[l]; this.gs[i] = this.gs[l];
        i--;
      }
    }
    if (this.xpStepT > 0) { this.xpStepT -= dt; if (this.xpStepT <= 0) this.xpStep = 0; }
    while (p.xp >= xpNeeded(p.level)) {
      p.xp -= xpNeeded(p.level);
      p.level++;
      this.pendingLevels++;
    }
  }

  private renderGems(): void {
    const tex = this.atlas.tex['pick_xp'];
    this.gems.setCount(this.gn);
    for (let i = 0; i < this.gn; i++) {
      const p = this.gems.get(i);
      const v = this.gv[i];
      p.texture = tex;
      p.x = this.gx[i]; p.y = this.gy[i];
      p.scaleX = p.scaleY = v >= 20 ? 3.4 : v >= 5 ? 2.8 : 2.2;
      p.tint = v >= 20 ? 0xff5050 : v >= 5 ? 0x60e070 : 0x50b0ff;
    }
    this.gems.commit();
  }

  // ---------- 레벨업 ----------
  private buildChoices(): Choice[] {
    const pool: Choice[] = [];
    const ownedW = this.weapons.owned;
    for (const id of Object.keys(WEAPONS) as WeaponId[]) {
      const lv = this.weapons.level(id);
      const d = WEAPONS[id];
      if (lv >= WEAPON_MAX) continue;
      if (lv === 0 && ownedW.length >= 6) continue;
      pool.push({
        kind: 'weapon', id, emoji: d.emoji, tag: lv === 0 ? 'new' : 'up',
        title: lv === 0 ? `${d.name} (신규)` : `${d.name} Lv${lv} → Lv${lv + 1}`,
        desc: lv === 0 ? d.desc : d.lv(lv + 1),
      });
    }
    for (const id of Object.keys(PASSIVES) as PassiveId[]) {
      const d = PASSIVES[id], lv = this.passives[id] ?? 0;
      if (lv >= d.max) continue;
      pool.push({ kind: 'passive', id, emoji: d.emoji, tag: lv === 0 ? 'new' : 'up', title: `${d.name}${lv ? ` Lv${lv + 1}` : ''}`, desc: d.desc });
    }
    for (let i = pool.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [pool[i], pool[j]] = [pool[j], pool[i]];
    }
    const out = pool.slice(0, 3);
    if (out.length === 0) out.push({ kind: 'heal', id: 'heal', emoji: '🍖', tag: '', title: '회복', desc: '체력을 30 회복한다' });
    return out;
  }

  private applyChoice(c: Choice): void {
    const s = this.stats;
    if (c.kind === 'weapon') this.weapons.add(c.id as WeaponId);
    else if (c.kind === 'heal') this.player.hp = Math.min(s.maxHp, this.player.hp + 30);
    else {
      const id = c.id as PassiveId;
      this.passives[id] = (this.passives[id] ?? 0) + 1;
      if (id === 'might') s.might += 0.12;
      if (id === 'haste') s.haste += 0.08;
      if (id === 'vitality') { s.maxHp += 25; this.player.hp = Math.min(s.maxHp, this.player.hp + 40); }
      if (id === 'magnet') s.magnet *= 1.35;
      if (id === 'swift') s.cdr *= 0.92;
      if (id === 'area') s.area += 0.1;
      if (id === 'crit') s.crit += 0.06;
    }
  }

  private openLevelUp(): void {
    this.pendingLevels--;
    this.state = 'levelup';
    this.sfx.levelUp();
    this.ui.levelUp(this.buildChoices(), (c) => {
      this.applyChoice(c);
      this.state = 'playing';
      this.player.iframes = Math.max(this.player.iframes, 0.8);
    });
  }

  // ---------- 스폰 ----------
  private spawnRing(count: number, ring: boolean): void {
    const p = this.player;
    const R = Math.hypot(this.app.screen.width, this.app.screen.height) / 2 / this.zoom + 50;
    const t = this.time;
    const hpMult = 1 + t / 140;
    const eligible = MONSTERS.map((d, i) => ({ d, i })).filter((e) => e.d.minT <= t);
    const total = eligible.reduce((s, e) => s + e.d.weight, 0);
    const pick = () => {
      let r = Math.random() * total;
      for (const e of eligible) { r -= e.d.weight; if (r <= 0) return e.i; }
      return eligible[0].i;
    };
    for (let k = 0; k < count; k++) {
      const a = ring ? (k / count) * Math.PI * 2 : Math.random() * Math.PI * 2;
      const r = R + (ring ? 0 : Math.random() * 120);
      this.monsters.spawn(pick(), p.x + Math.cos(a) * r, p.y + Math.sin(a) * r, hpMult, false);
    }
  }

  private director(dt: number): void {
    const t = this.time;
    const target = this.stress > 0 ? this.stress : Math.min(MAX_MONSTERS - 60, Math.floor(14 + 0.0035 * t * t));
    const need = target - this.monsters.n;
    if (need > 0) this.spawnRing(Math.min(need, this.stress > 0 ? 80 : 14), false);
    this.waveTimer -= dt;
    if (this.waveTimer <= 0) { this.waveTimer = 40; this.spawnRing(Math.min(220, 50 + Math.floor(t / 6)), true); }
    this.eliteTimer -= dt;
    if (this.eliteTimer <= 0) {
      this.eliteTimer = 75;
      const p = this.player;
      const a = Math.random() * Math.PI * 2;
      const R = Math.hypot(this.app.screen.width, this.app.screen.height) / 2 / this.zoom + 60;
      const eligible = MONSTERS.map((d, i) => ({ d, i })).filter((e) => e.d.minT <= t);
      const e = eligible[Math.floor(Math.random() * eligible.length)];
      this.monsters.spawn(e.i, p.x + Math.cos(a) * R, p.y + Math.sin(a) * R, 1 + t / 140, true);
    }
  }

  // ---------- 메인 루프 ----------
  private frame(dtClamped: number, rawDt: number): void {
    this.fps += (1 / Math.max(rawDt, 0.001) - this.fps) * 0.05;
    const p = this.player;

    if (this.state === 'playing') {
      let dt = dtClamped;
      if (this.fx.hitstop > 0) { this.fx.hitstop -= rawDt; dt = 0; }
      if (dt > 0) this.simulate(dt);
      this.fx.update(dt, rawDt);
      if (this.pendingLevels > 0 && this.state === 'playing') this.openLevelUp();
    } else if (this.state === 'dead') {
      this.fx.update(dtClamped * 0.3, rawDt);
    }

    this.render(rawDt);
    this.ui.updateHud({ hp: p.hp, maxHp: this.stats?.maxHp ?? PLAYER_MAX_HP, xp: p.xp, need: xpNeeded(p.level), level: p.level, time: this.time, kills: this.kills });
    this.ui.debug(`${Math.round(this.fps)} fps | monsters ${this.monsters.n} | fx ${this.fx.debrisCount}`);
  }

  private simulate(dt: number): void {
    const p = this.player, st = this.stats;
    this.time += dt;
    this.input.update();
    const ix = this.input.dx, iy = this.input.dy;
    p.moving = ix !== 0 || iy !== 0;
    if (p.moving) {
      p.x += ix * PLAYER_BASE_SPEED * st.haste * dt;
      p.y += iy * PLAYER_BASE_SPEED * st.haste * dt;
      if (Math.abs(ix) > 0.1) p.face = ix > 0 ? 1 : -1;
      p.anim += dt * 9;
    }
    if (p.flash > 0) p.flash -= dt;

    const R = Math.hypot(this.app.screen.width, this.app.screen.height) / 2 / this.zoom + 50;
    this.monsters.move(dt, p.x, p.y, R);
    this.weapons.update(dt);
    this.contact(dt);
    this.updateGems(dt);
    this.monsters.compact(this.onDeath);
    this.director(dt);
    this.monsters.rebuildGrid();
  }

  private render(rawDt: number): void {
    const p = this.player;
    const w = this.app.screen.width, h = this.app.screen.height;
    // 카메라(약간의 지연 추적) + 흔들림
    const k = 1 - Math.exp(-14 * rawDt);
    this.camX += (p.x - this.camX) * k;
    this.camY += (p.y - this.camY) * k;
    const sh = this.fx.trauma * this.fx.trauma * 16;
    const ox = (Math.random() - 0.5) * 2 * sh, oy = (Math.random() - 0.5) * 2 * sh;
    this.world.scale.set(this.zoom);
    this.world.position.set(w / 2 - this.camX * this.zoom + ox, h / 2 - this.camY * this.zoom + oy);
    const ts = this.zoom * SPRITE_SCALE / 1.5;
    this.floor.tileScale.set(ts);
    this.floor.tilePosition.set(this.world.x, this.world.y);

    // 플레이어
    const frame = Math.floor(p.anim) & 1;
    this.pSprite.texture = this.atlas.tex[`hero_warrior_${p.moving ? frame : 0}${p.flash > 0 ? '#w' : ''}`];
    this.pSprite.scale.set(SPRITE_SCALE * p.face, SPRITE_SCALE);
    this.pSprite.position.set(p.x, p.y - (p.moving && frame ? 2 : 0));
    this.pSprite.alpha = p.iframes > 0 && Math.floor(p.iframes * 24) % 2 === 0 ? 0.55 : 1;
    this.shadow.position.set(p.x, p.y + 10);
    const maxHp = this.stats?.maxHp ?? PLAYER_MAX_HP;
    this.hpBg.position.set(p.x - 22, p.y + 26);
    this.hpBar.position.set(p.x - 20, p.y + 28);
    this.hpBar.width = Math.max(0, (p.hp / maxHp) * 40);

    this.monsters.render(p.x);
    this.renderGems();
  }
}
