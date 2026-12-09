import './style.css';
import { Game } from './game/game';

const game = new Game();
(window as unknown as { __game: Game }).__game = game;
void game.init(document.getElementById('app')!);
