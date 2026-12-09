export interface MonsterDef {
  id: string;
  speed: number;
  hp: number;
  dmg: number;
  /** 충돌 반지름(px) */
  r: number;
  xp: number;
  /** 이 시간(초) 이후부터 등장 */
  minT: number;
  weight: number;
  bone?: boolean;
}

export const MONSTERS: MonsterDef[] = [
  { id: 'mon_goblin', speed: 95, hp: 12, dmg: 5, r: 14, xp: 1, minT: 0, weight: 6 },
  { id: 'mon_skeleton', speed: 70, hp: 22, dmg: 7, r: 16, xp: 1, minT: 0, weight: 6, bone: true },
  { id: 'mon_bat', speed: 135, hp: 8, dmg: 4, r: 12, xp: 1, minT: 40, weight: 3 },
  { id: 'mon_zombie', speed: 48, hp: 60, dmg: 10, r: 18, xp: 2, minT: 90, weight: 3 },
  { id: 'mon_imp', speed: 112, hp: 30, dmg: 9, r: 15, xp: 2, minT: 150, weight: 3 },
];

export type WeaponId = 'slash' | 'orbit' | 'arrow' | 'lightning';

export interface WeaponDef {
  id: WeaponId;
  name: string;
  emoji: string;
  kind: '근접' | '원거리';
  desc: string;
  max: number;
  lv: (l: number) => string;
}

export const WEAPON_MAX = 8;

export const WEAPONS: Record<WeaponId, WeaponDef> = {
  slash: {
    id: 'slash', name: '광휘의 검격', emoji: '⚔️', kind: '근접', max: WEAPON_MAX,
    desc: '바라보는 방향으로 넓게 베어 적을 날려버린다.',
    lv: (l) => (l === 4 ? '양쪽으로 벤다' : '공격력과 범위 증가'),
  },
  orbit: {
    id: 'orbit', name: '회전 검', emoji: '🌀', kind: '근접', max: WEAPON_MAX,
    desc: '몸 주위를 도는 검이 닿는 적을 갈아버린다.',
    lv: (l) => (l % 2 === 0 ? '검 1개 추가' : '공격력과 회전속도 증가'),
  },
  arrow: {
    id: 'arrow', name: '관통 화살', emoji: '🏹', kind: '원거리',
    desc: '가까운 적에게 자동으로 쏘고 여러 적을 꿰뚫는다.', max: WEAPON_MAX,
    lv: (l) => (l % 2 === 0 ? '화살 1발 추가' : l % 3 === 0 ? '관통 +1' : '공격력 증가'),
  },
  lightning: {
    id: 'lightning', name: '연쇄 번개', emoji: '⚡', kind: '원거리',
    desc: '적 사이를 튀며 연쇄로 감전시킨다.', max: WEAPON_MAX,
    lv: () => '연쇄 +1, 공격력 증가',
  },
};

export type PassiveId = 'might' | 'haste' | 'vitality' | 'magnet' | 'swift' | 'area' | 'crit';

export interface PassiveDef {
  id: PassiveId;
  name: string;
  emoji: string;
  desc: string;
  max: number;
}

export const PASSIVES: Record<PassiveId, PassiveDef> = {
  might: { id: 'might', name: '전사의 힘', emoji: '💪', desc: '모든 공격력 +12%', max: 5 },
  haste: { id: 'haste', name: '신속의 장화', emoji: '👢', desc: '이동속도 +8%', max: 5 },
  vitality: { id: 'vitality', name: '생명의 심장', emoji: '❤️', desc: '최대 체력 +25, 체력 회복', max: 5 },
  magnet: { id: 'magnet', name: '자석 반지', emoji: '💍', desc: '경험치 획득 범위 +35%', max: 5 },
  swift: { id: 'swift', name: '질풍의 장갑', emoji: '🧤', desc: '무기 쿨다운 -8%', max: 5 },
  area: { id: 'area', name: '확장의 투구', emoji: '🪖', desc: '공격 범위 +10%', max: 5 },
  crit: { id: 'crit', name: '살육의 부적', emoji: '🔮', desc: '치명타 확률 +6%', max: 5 },
};

export function xpNeeded(level: number): number {
  return Math.floor(4 + level * 4 + level ** 1.5);
}
