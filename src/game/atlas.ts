import { Rectangle, Texture } from 'pixi.js';

/**
 * 임시 도트 그래픽을 코드로 그려 한 장의 아틀라스로 만든다.
 * 정식 에셋이 오면 docs/ASSETS.md의 ID 규칙대로 같은 이름의 프레임으로 교체한다.
 * 모든 스프라이트가 한 텍스처 소스를 공유해야 ParticleContainer가 한 번에 그린다.
 */

const OUT = '#14101c';

class Pix {
  d: (string | null)[];
  constructor(public w: number, public h: number) {
    this.d = new Array<string | null>(w * h).fill(null);
  }
  p(x: number, y: number, c: string): this {
    if (x >= 0 && y >= 0 && x < this.w && y < this.h) this.d[y * this.w + x] = c;
    return this;
  }
  r(x: number, y: number, w: number, h: number, c: string): this {
    for (let j = y; j < y + h; j++) for (let i = x; i < x + w; i++) this.p(i, j, c);
    return this;
  }
  outline(): this {
    const src = this.d.slice();
    const at = (x: number, y: number) => (x < 0 || y < 0 || x >= this.w || y >= this.h ? null : src[y * this.w + x]);
    for (let y = 0; y < this.h; y++) {
      for (let x = 0; x < this.w; x++) {
        if (src[y * this.w + x]) continue;
        if (at(x - 1, y) || at(x + 1, y) || at(x, y - 1) || at(x, y + 1)) this.d[y * this.w + x] = OUT;
      }
    }
    return this;
  }
  white(): Pix {
    const o = new Pix(this.w, this.h);
    o.d = this.d.map((c) => (c ? '#ffffff' : null));
    return o;
  }
}

// ---------- 캐릭터 ----------
function hero(f: number): Pix {
  const p = new Pix(16, 16);
  const boot = '#4a3020', steel = '#c8d0d8', steelD = '#6a7280', cape = '#2a3a8a', armor = '#5a78c8', armorD = '#3a54a0';
  p.r(3, 6, 2, 6, cape);
  if (f === 0) p.r(5, 11, 2, 3, boot).r(8, 11, 2, 3, boot);
  else p.r(6, 11, 2, 3, boot).r(8, 11, 2, 2, boot);
  p.r(5, 6, 5, 5, armor).r(5, 9, 5, 1, armorD).r(5, 10, 5, 1, '#8a5a28');
  p.r(5, 2, 5, 4, steel).r(5, 5, 5, 1, steelD).r(8, 3, 2, 1, OUT).r(5, 1, 3, 1, '#c02828');
  p.r(10, 7, 1, 2, armor);
  p.r(11, 3, 1, 6, '#e8f0f8').r(10, 9, 3, 1, '#f8d040').r(11, 10, 1, 2, '#6a4018');
  return p.outline();
}

function skeleton(f: number): Pix {
  const p = new Pix(16, 16);
  const bone = '#e8e0c8', boneD = '#a89c80';
  p.r(5, 2, 5, 4, bone).r(5, 5, 5, 1, boneD).r(6, 3, 1, 2, OUT).r(8, 3, 1, 2, OUT).r(6, 6, 3, 1, boneD);
  p.r(5, 7, 5, 4, bone).r(6, 8, 3, 1, boneD).r(6, 10, 3, 1, boneD);
  if (f === 0) p.r(5, 11, 1, 3, bone).r(8, 11, 1, 3, bone);
  else p.r(6, 11, 1, 3, bone).r(8, 11, 1, 2, bone);
  p.r(10, 7, 3, 5, '#7a5028').r(11, 8, 1, 3, '#a87838');
  p.r(3, 8, 2, 1, bone).r(2, 4, 1, 6, '#a0a8a0').r(1, 10, 3, 1, '#6a4018');
  return p.outline();
}

function zombie(f: number): Pix {
  const p = new Pix(16, 16);
  const skin = '#6a8a3a', dark = '#3e5424', cloth = '#5a4a6a';
  p.r(5, 2, 5, 4, skin).r(5, 5, 5, 1, dark).r(6, 3, 1, 1, '#e03030').r(8, 3, 1, 1, '#e03030').r(7, 5, 2, 1, OUT);
  p.r(4, 6, 7, 5, cloth).r(4, 9, 7, 1, '#3a2e48');
  p.r(10, 7, 4, 2, skin).r(2, 7, 3, 2, skin);
  if (f === 0) p.r(5, 11, 2, 3, dark).r(8, 11, 2, 3, dark);
  else p.r(5, 11, 2, 2, dark).r(8, 11, 2, 3, dark);
  return p.outline();
}

function goblin(f: number): Pix {
  const p = new Pix(16, 16);
  const g = '#58a040', gd = '#3a7028';
  p.r(3, 5, 2, 2, g).r(11, 5, 2, 2, g).r(5, 3, 6, 5, g).r(5, 7, 6, 1, gd);
  p.r(6, 5, 1, 1, '#f8e030').r(9, 5, 1, 1, '#f8e030').r(7, 7, 2, 1, OUT);
  p.r(6, 8, 4, 3, '#7a5028');
  if (f === 0) p.r(6, 11, 1, 3, gd).r(9, 11, 1, 3, gd);
  else p.r(7, 11, 1, 3, gd).r(9, 11, 1, 2, gd);
  p.r(11, 8, 1, 3, '#c8d0d8');
  return p.outline();
}

function bat(f: number): Pix {
  const p = new Pix(16, 16);
  const body = '#6a3a9a', wing = '#8a52c0', wingD = '#5a2f88';
  p.r(7, 5, 3, 5, body).r(7, 9, 3, 1, '#4a2870').r(7, 4, 1, 1, body).r(9, 4, 1, 1, body);
  p.r(7, 6, 1, 1, '#ff4040').r(9, 6, 1, 1, '#ff4040');
  if (f === 0) p.r(1, 3, 6, 3, wing).r(10, 3, 5, 3, wing).r(1, 5, 2, 1, wingD).r(13, 5, 2, 1, wingD);
  else p.r(1, 7, 6, 3, wing).r(10, 7, 5, 3, wing).r(1, 9, 2, 1, wingD).r(13, 9, 2, 1, wingD);
  return p.outline();
}

function imp(f: number): Pix {
  const p = new Pix(16, 16);
  const red = '#c02828', redD = '#801818';
  p.r(5, 1, 1, 2, '#f8d040').r(9, 1, 1, 2, '#f8d040');
  p.r(5, 2, 5, 4, red).r(5, 5, 5, 1, redD).r(6, 3, 1, 1, '#f8e030').r(8, 3, 1, 1, '#f8e030');
  p.r(5, 6, 5, 5, red).r(5, 9, 5, 2, redD).r(10, 7, 2, 1, red);
  if (f === 0) p.r(5, 11, 2, 3, redD).r(8, 11, 2, 3, redD);
  else p.r(5, 11, 2, 2, redD).r(8, 11, 2, 3, redD);
  p.r(2, 10, 3, 1, red).r(1, 9, 1, 2, red);
  return p.outline();
}

// ---------- 소품과 이펙트 ----------
function gem(): Pix {
  const p = new Pix(8, 8);
  p.r(3, 1, 2, 1, '#ffffff').r(2, 2, 4, 1, '#ffffff').r(1, 3, 6, 2, '#e0e0e0').r(2, 5, 4, 1, '#b0b0b0').r(3, 6, 2, 1, '#909090');
  p.p(3, 2, '#ffffff');
  return p.outline();
}
function dot(): Pix { return new Pix(2, 2).r(0, 0, 2, 2, '#ffffff'); }
function puff(): Pix {
  const p = new Pix(8, 8);
  for (let y = 0; y < 8; y++) for (let x = 0; x < 8; x++) {
    const dx = x - 3.5, dy = y - 3.5;
    if (dx * dx + dy * dy <= 12.5) p.p(x, y, '#ffffff');
  }
  return p;
}
function spark(): Pix {
  return new Pix(7, 7).r(3, 0, 1, 7, '#ffffff').r(0, 3, 7, 1, '#ffffff').r(2, 2, 3, 3, '#ffffff');
}
function shadow(): Pix {
  const p = new Pix(16, 6);
  for (let y = 0; y < 6; y++) for (let x = 0; x < 16; x++) {
    const dx = (x - 7.5) / 8, dy = (y - 2.5) / 3;
    if (dx * dx + dy * dy <= 1) p.p(x, y, 'rgba(0,0,0,0.38)');
  }
  return p;
}
function arrow(): Pix {
  const p = new Pix(16, 7);
  p.r(2, 3, 10, 1, '#8a5a28').r(12, 2, 2, 3, '#c8d0d8').r(14, 3, 1, 1, '#e8f0f8').r(1, 2, 2, 3, '#e0e0e0');
  return p.outline();
}
function blade(): Pix {
  const p = new Pix(9, 17);
  p.r(4, 1, 1, 10, '#e8f0f8').r(3, 3, 1, 7, '#a8b8c8').r(5, 3, 1, 7, '#a8b8c8').r(2, 11, 5, 1, '#f8d040').r(4, 12, 1, 3, '#6a4018');
  return p.outline();
}
const DIGITS = [
  '111101101101111', '010110010010111', '111001111100111', '111001111001111', '101101111001001',
  '111100111001111', '111100111101111', '111001001001001', '111101111101111', '111101111001111',
];
function digit(n: number): Pix {
  const p = new Pix(5, 7);
  const s = DIGITS[n];
  for (let i = 0; i < 15; i++) if (s[i] === '1') p.p(1 + (i % 3), 1 + Math.floor(i / 3), '#ffffff');
  return p.outline();
}
/** 베기 궤적: 오른쪽을 향한 초승달 */
function slashArc(): Pix {
  const p = new Pix(32, 32);
  for (let y = 0; y < 32; y++) for (let x = 0; x < 32; x++) {
    const dx = x - 15.5, dy = y - 15.5;
    const r = Math.hypot(dx, dy);
    const a = Math.abs(Math.atan2(dy, dx));
    if (a > 1.0) continue;
    const inner = 9 + 6 * (a / 1.0) ** 2;
    if (r >= inner && r <= 15.5) p.p(x, y, r > 13.5 ? '#ffffff' : r > 11 ? '#b8e8ff' : '#6ab8f0');
  }
  return p;
}

// ---------- 장비 아이콘 (임시, 16x16으로 그려 2배 확대한 32x32) ----------
const MAT: [string, string][] = [
  ['#9a7248', '#5e4228'], // 1: 가죽/구리
  ['#b8c4d0', '#6a7280'], // 2: 강철/은
  ['#e0c048', '#9a7a20'], // 3: 금
  ['#f08a28', '#a04810'], // 4: 전설 주황
];
const GEM = ['#8a8298', '#40a0f0', '#e04040', '#40f0ff'];

function scale2(p: Pix): Pix {
  const o = new Pix(p.w * 2, p.h * 2);
  for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) {
    const c = p.d[y * p.w + x];
    if (c) o.r(x * 2, y * 2, 2, 2, c);
  }
  return o;
}

function item(kind: string, tier: number): Pix {
  const p = new Pix(16, 16);
  const [m, d] = MAT[tier - 1];
  const gem = GEM[tier - 1];
  if (kind === 'helm') {
    p.r(4, 4, 8, 5, m).r(3, 7, 10, 3, m).r(3, 9, 10, 1, d).r(5, 7, 6, 1, OUT);
    if (tier >= 3) p.r(2, 2, 2, 4, '#e8e0c8').r(12, 2, 2, 4, '#e8e0c8');
    if (tier === 4) p.r(4, 2, 1, 2, m).r(7, 1, 2, 3, m).r(11, 2, 1, 2, m).r(7, 5, 2, 2, gem);
  } else if (kind === 'armor') {
    p.r(4, 4, 8, 9, m).r(2, 3, 3, 4, m).r(11, 3, 3, 4, m).r(6, 3, 4, 2, d).r(4, 10, 8, 1, d).r(4, 12, 8, 1, d);
    if (tier >= 3) p.r(1, 1, 1, 3, '#e8e0c8').r(14, 1, 1, 3, '#e8e0c8');
    if (tier === 4) p.r(7, 6, 2, 3, gem);
  } else if (kind === 'gloves') {
    p.r(5, 6, 6, 5, m).r(5, 3, 1, 3, m).r(7, 2, 1, 4, m).r(9, 2, 1, 4, m).r(11, 3, 1, 3, m).r(3, 7, 2, 3, m).r(5, 11, 6, 3, d);
    if (tier >= 3) p.r(5, 1, 1, 2, '#e8e0c8').r(7, 0, 1, 2, '#e8e0c8').r(9, 0, 1, 2, '#e8e0c8').r(11, 1, 1, 2, '#e8e0c8');
    if (tier === 4) p.r(7, 8, 2, 2, gem);
  } else if (kind === 'boots') {
    p.r(5, 2, 5, 8, m).r(4, 9, 9, 4, m).r(4, 12, 9, 1, d).r(5, 2, 5, 1, d);
    if (tier >= 3) p.r(10, 8, 3, 1, '#e8e0c8');
    if (tier === 4) p.r(0, 4, 4, 2, '#fff0c0').r(1, 6, 3, 1, '#fff0c0').r(0, 3, 2, 1, '#fff0c0');
  } else {
    for (let y = 0; y < 16; y++) for (let x = 0; x < 16; x++) {
      const r = Math.hypot(x - 7.5, y - 9.5);
      if (r <= 5 && r >= 3) p.p(x, y, r > 4 ? d : m);
    }
    p.r(6, 2, 4, 4, gem).r(7, 3, 2, 2, '#ffffff');
    if (tier === 4) p.r(5, 1, 6, 1, gem);
  }
  return scale2(p.outline());
}

// ---------- 바닥 타일 ----------
function makeFloor(): HTMLCanvasElement {
  const c = document.createElement('canvas');
  c.width = c.height = 32;
  const g = c.getContext('2d')!;
  let s = 1337;
  const rnd = () => ((s = (s * 1664525 + 1013904223) >>> 0) / 4294967296);
  g.fillStyle = '#2a2630';
  g.fillRect(0, 0, 32, 32);
  for (let y = 0; y < 32; y += 2) for (let x = 0; x < 32; x += 2) {
    const v = rnd();
    if (v < 0.22) { g.fillStyle = '#322e3a'; g.fillRect(x, y, 2, 2); }
    else if (v < 0.3) { g.fillStyle = '#231f2a'; g.fillRect(x, y, 2, 2); }
  }
  g.fillStyle = '#1c1824';
  for (const l of [0, 16]) { g.fillRect(0, l, 32, 1); g.fillRect(l, 0, 1, 32); }
  g.fillStyle = '#3a3544';
  for (const l of [1, 17]) { g.fillRect(1, l, 15, 1); g.fillRect(l, 1, 1, 15); }
  return c;
}

export const MONSTER_IDS = ['mon_goblin', 'mon_skeleton', 'mon_bat', 'mon_zombie', 'mon_imp'] as const;

export interface Atlas {
  base: Texture;
  tex: Record<string, Texture>;
  floor: Texture;
}

export function buildAtlas(): Atlas {
  const defs: [string, Pix][] = [];
  const add = (name: string, p: Pix, withWhite: boolean) => {
    defs.push([name, p]);
    if (withWhite) defs.push([name + '#w', p.white()]);
  };
  for (let f = 0; f < 2; f++) {
    add(`hero_warrior_${f}`, hero(f), true);
    add(`mon_skeleton_${f}`, skeleton(f), true);
    add(`mon_zombie_${f}`, zombie(f), true);
    add(`mon_goblin_${f}`, goblin(f), true);
    add(`mon_bat_${f}`, bat(f), true);
    add(`mon_imp_${f}`, imp(f), true);
  }
  add('pick_xp', gem(), false);
  add('fx_dot', dot(), false);
  add('fx_puff', puff(), false);
  add('fx_spark', spark(), false);
  add('fx_shadow', shadow(), false);
  add('proj_arrow', arrow(), false);
  add('proj_orbit_blade', blade(), false);
  add('fx_slash_arc', slashArc(), false);
  for (let i = 0; i < 10; i++) add(`d${i}`, digit(i), false);
  for (const k of ['helm', 'armor', 'gloves', 'boots', 'ring']) for (let t = 1; t <= 4; t++) add(`item_${k}_${t}`, item(k, t), false);

  const CELL = 36, COLS = 14;
  const canvas = document.createElement('canvas');
  canvas.width = 512;
  canvas.height = 256;
  const g = canvas.getContext('2d')!;
  const rects: Record<string, Rectangle> = {};
  defs.forEach(([name, p], i) => {
    const ox = (i % COLS) * CELL + 2, oy = Math.floor(i / COLS) * CELL + 2;
    for (let y = 0; y < p.h; y++) for (let x = 0; x < p.w; x++) {
      const c = p.d[y * p.w + x];
      if (!c) continue;
      g.fillStyle = c;
      g.fillRect(ox + x, oy + y, 1, 1);
    }
    rects[name] = new Rectangle(ox, oy, p.w, p.h);
  });

  const base = Texture.from(canvas);
  base.source.scaleMode = 'nearest';
  const tex: Record<string, Texture> = {};
  for (const [name, r] of Object.entries(rects)) tex[name] = new Texture({ source: base.source, frame: r });

  const floor = Texture.from(makeFloor());
  floor.source.scaleMode = 'nearest';
  floor.source.addressMode = 'repeat';
  return { base, tex, floor };
}
