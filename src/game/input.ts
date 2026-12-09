/** 키보드(WASD/방향키)와 터치/마우스 가상 조이스틱 입력 */
export class Input {
  dx = 0;
  dy = 0;
  private keys = new Set<string>();
  private joyId = -1;
  private bx = 0;
  private by = 0;
  private jx = 0;
  private jy = 0;
  private static readonly RANGE = 55;

  constructor(target: HTMLElement, private base: HTMLElement, knob: HTMLElement) {
    window.addEventListener('keydown', (e) => {
      this.keys.add(e.code);
      if (e.code.startsWith('Arrow') || e.code === 'Space') e.preventDefault();
    });
    window.addEventListener('keyup', (e) => this.keys.delete(e.code));
    window.addEventListener('blur', () => { this.keys.clear(); this.release(); });

    target.addEventListener('pointerdown', (e) => {
      if (this.joyId !== -1) return;
      this.joyId = e.pointerId;
      this.bx = e.clientX;
      this.by = e.clientY;
      this.jx = this.jy = 0;
      base.style.left = `${this.bx}px`;
      base.style.top = `${this.by}px`;
      knob.style.transform = 'translate(0,0)';
      base.classList.remove('hidden');
    });
    window.addEventListener('pointermove', (e) => {
      if (e.pointerId !== this.joyId) return;
      let x = e.clientX - this.bx, y = e.clientY - this.by;
      const d = Math.hypot(x, y);
      if (d > Input.RANGE) { x = (x / d) * Input.RANGE; y = (y / d) * Input.RANGE; }
      this.jx = x / Input.RANGE;
      this.jy = y / Input.RANGE;
      knob.style.transform = `translate(${x}px,${y}px)`;
    });
    const up = (e: PointerEvent) => { if (e.pointerId === this.joyId) this.release(); };
    window.addEventListener('pointerup', up);
    window.addEventListener('pointercancel', up);
  }

  private release(): void {
    this.joyId = -1;
    this.jx = this.jy = 0;
    this.base.classList.add('hidden');
  }

  update(): void {
    const k = this.keys;
    let x = (k.has('KeyD') || k.has('ArrowRight') ? 1 : 0) - (k.has('KeyA') || k.has('ArrowLeft') ? 1 : 0);
    let y = (k.has('KeyS') || k.has('ArrowDown') ? 1 : 0) - (k.has('KeyW') || k.has('ArrowUp') ? 1 : 0);
    if (x !== 0 || y !== 0) {
      const d = Math.hypot(x, y);
      x /= d; y /= d;
    } else {
      x = this.jx; y = this.jy;
    }
    this.dx = x;
    this.dy = y;
  }
}
