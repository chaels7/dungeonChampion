import { WEAPONS, type WeaponId } from './data';

export interface Choice {
  kind: 'weapon' | 'passive' | 'heal';
  id: string;
  title: string;
  desc: string;
  emoji: string;
  tag: 'new' | 'up' | '';
}

const $ = <T extends HTMLElement>(id: string) => document.getElementById(id) as T;

export class Ui {
  private overlay = $('overlay');
  private hud = $('hud');
  private xpfill = $('xpfill');
  private hpfill = $('hpfill');
  private hptext = $('hptext');
  private lvl = $('lvl');
  private time = $('time');
  private kills = $('kills');
  private dbg = $('dbg');
  private keyHandler: ((e: KeyboardEvent) => void) | null = null;
  private cache: Record<string, string> = {};

  private setText(el: HTMLElement, key: string, v: string): void {
    if (this.cache[key] === v) return;
    this.cache[key] = v;
    el.textContent = v;
  }

  hud_(show: boolean): void { this.hud.classList.toggle('hidden', !show); }

  updateHud(s: { hp: number; maxHp: number; xp: number; need: number; level: number; time: number; kills: number }): void {
    this.hpfill.style.width = `${Math.max(0, (s.hp / s.maxHp) * 100)}%`;
    this.xpfill.style.width = `${Math.min(100, (s.xp / s.need) * 100)}%`;
    this.setText(this.hptext, 'hp', `${Math.ceil(s.hp)}/${s.maxHp}`);
    this.setText(this.lvl, 'lvl', `Lv ${s.level}`);
    const m = Math.floor(s.time / 60), sec = Math.floor(s.time % 60);
    this.setText(this.time, 'time', `${String(m).padStart(2, '0')}:${String(sec).padStart(2, '0')}`);
    this.setText(this.kills, 'kills', `☠ ${s.kills}`);
  }

  debug(text: string): void { this.setText(this.dbg, 'dbg', text); }

  private show(html: string): HTMLElement {
    this.overlay.innerHTML = html;
    this.overlay.classList.remove('hidden');
    return this.overlay;
  }

  hide(): void {
    this.overlay.classList.add('hidden');
    this.overlay.innerHTML = '';
    if (this.keyHandler) { window.removeEventListener('keydown', this.keyHandler); this.keyHandler = null; }
  }

  title(onStart: (w: WeaponId) => void): void {
    const ids: WeaponId[] = ['slash', 'orbit', 'arrow', 'lightning'];
    const cards = ids.map((id, i) => {
      const w = WEAPONS[id];
      return `<div class="card new" data-i="${i}"><div class="emoji">${w.emoji}</div><div class="name">${w.name}<br>(${w.kind})</div><div class="desc">${w.desc}</div><div class="key">[${i + 1}]</div></div>`;
    }).join('');
    const el = this.show(`<h1>MONSTER HUNTER</h1><p>이동: WASD / 방향키 / 화면 드래그<br>공격은 자동입니다. 시작 무기를 고르세요.</p><div class="cards">${cards}</div>`);
    this.bind(el, ids.length, (i) => onStart(ids[i]));
  }

  levelUp(choices: Choice[], onPick: (c: Choice) => void): void {
    const cards = choices.map((c, i) =>
      `<div class="card ${c.tag}" data-i="${i}"><div class="emoji">${c.emoji}</div><div class="name">${c.title}</div><div class="desc">${c.desc}</div><div class="key">[${i + 1}]</div></div>`).join('');
    const el = this.show(`<h2>레벨 업!</h2><div class="cards">${cards}</div>`);
    this.bind(el, choices.length, (i) => onPick(choices[i]));
  }

  gameOver(s: { time: number; kills: number; level: number }, onRestart: () => void): void {
    const m = Math.floor(s.time / 60), sec = Math.floor(s.time % 60);
    const el = this.show(`<h1>GAME OVER</h1><p>생존 ${m}분 ${sec}초<br>처치 ${s.kills}마리<br>레벨 ${s.level}</p><button class="big" id="again">다시 도전 [Enter]</button>`);
    const go = () => { this.hide(); onRestart(); };
    el.querySelector('#again')!.addEventListener('click', go);
    this.keyHandler = (e) => { if (e.code === 'Enter' || e.code === 'Space') go(); };
    window.addEventListener('keydown', this.keyHandler);
  }

  private bind(el: HTMLElement, n: number, pick: (i: number) => void): void {
    let done = false;
    const choose = (i: number) => { if (done) return; done = true; this.hide(); pick(i); };
    el.querySelectorAll<HTMLElement>('.card').forEach((c) => c.addEventListener('click', () => choose(Number(c.dataset.i))));
    this.keyHandler = (e) => {
      const i = Number(e.key) - 1;
      if (i >= 0 && i < n) choose(i);
    };
    window.addEventListener('keydown', this.keyHandler);
  }
}
