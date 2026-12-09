import { Particle, ParticleContainer, type Texture } from 'pixi.js';

/**
 * ParticleContainer + Particle 풀 래퍼.
 * 활성 개수만큼만 particleChildren에 담아 한 번의 드로우콜로 그린다.
 */
export class PSet {
  readonly container: ParticleContainer;
  private pool: Particle[] = [];

  constructor(private base: Texture) {
    this.container = new ParticleContainer({
      texture: base,
      dynamicProperties: { position: true, vertex: true, rotation: true, uvs: true, color: true },
    });
  }

  /** 활성 파티클 수를 n으로 맞춘다. */
  setCount(n: number): void {
    const ch = this.container.particleChildren;
    while (ch.length < n) {
      let p = this.pool[ch.length];
      if (!p) {
        p = new Particle({ texture: this.base });
        this.pool[ch.length] = p;
      }
      ch.push(p);
    }
    if (ch.length > n) ch.length = n;
  }

  get(i: number): Particle {
    return this.container.particleChildren[i] as Particle;
  }

  /** 개수 변경 후 호출 */
  commit(): void {
    this.container.update();
  }
}
