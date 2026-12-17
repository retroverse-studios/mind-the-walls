// Records the moving picture on the landing page. Run by tools/record.py.
// The title first, and then a made-up player, on the joystick alone, walks from the first room to the next and back.
// It tries many times and keeps the go that loses no life and shoots the most robots in the least time.
import fs from 'node:fs';
import { load } from './sim.mjs';
const [, , out, way = 'U', tries = '60'] = process.argv;
const rnd = (n) => () => ((n = (n * 1103515245 + 12345) & 0x7fffffff) / 0x7fffffff);
async function play(seed, save) {
  const s = await load('build/rooms-8k.bin'), r = rnd(seed), fr = []; const P = (a) => s.peek(a);
  const step = (k) => { s.stick(0, k); s.step(); if (save && s.frame % 4 === 0) fr.push(Buffer.from(s.img.buffer.slice(0))); };
  s.run(10); for (let i = 0; i < 410; i++) step('');                                    // the title, with the chase there and back
  const title = fr.length; s.reset(true); s.run(5); s.reset(false); s.run(50);
  const lives = P(0xDA), back = way === 'U' ? 'D' : 'U', visits = [[P(0x82), P(0xDC)]]; let shots = 0, wait = 0, aim = '';
  const score = () => [0xDD, 0xDE, 0xDF].reduce((v, a) => v * 100 + (P(a) >> 4) * 10 + (P(a) & 15), 0);
  let leg = 0, level = P(0xDC), linger = 0;
  for (let f = 0; f < 1500; f++) {
    if (P(0xDA) !== lives || P(0x91) >= 3) { far[leg] = (far[leg] ?? 0) + 1; return null; }
    if (P(0xDC) !== level) { level = P(0xDC); leg++; linger = 0; aim = ''; while (P(0x81) === 0xFF) step(''); visits.push([P(0x82), level]); }
    const x = P(0x93), y = P(0x8B); let k = '';
    if (leg === 0) k = x < 72 ? 'R' : way;                                              // to the middle, then out
    else if (leg === 1) k = linger++ < 60 ? (linger < 30 ? way : '') : back;            // a look round the next room, then back
    else { k = linger++ < 60 ? back : ''; if (linger > 100) break; }
    if (wait > 0) wait--; else aim = '';
    if (!aim) {                                                                          // a robot close and in line: stand and shoot
      let near = 999;
      for (let i = 0; i < 8; i++) {
        const ry = P(0xB8 + i) * 2, rx = P(0xC1 + i); if (P(0xB8 + i) === 0x7F || P(0xD2 + i) >= 23) continue;
        const dx = rx - x, dy = ry - y, reach = 46 + r() * 60;
        if (Math.abs(dy) < 12 && Math.abs(dx) < Math.min(near, reach)) { near = Math.abs(dx); aim = dx < 0 ? 'LF' : 'RF'; }
        else if (Math.abs(dx) < 8 && Math.abs(dy) < Math.min(near, reach)) { near = Math.abs(dy); aim = dy < 0 ? 'UF' : 'DF'; }
      }
      if (aim) wait = 6 + (r() * 14 | 0);
    }
    step(aim || k);
  }
  return leg >= 2 && visits[0][0] === visits[2][0] ? { score: score(), visits, frames: s.frame, fr, title, W: s.W, H: s.H } : null;
}
const far = {}; let best = null, ok = 0;
for (let i = 1; i <= +tries; i++) { const g = await play(i * 7919, false); if (g) { ok++; if (!best || g.score - g.frames / 2 > best.score - best.frames / 2) best = { ...g, i }; } }
console.log(`${ok} of ${tries} came back`, JSON.stringify({ i: best?.i, score: best?.score, visits: best?.visits, frames: best?.frames }), 'lost a life on leg', JSON.stringify(far));
if (!best) process.exit(1);
const g = await play(best.i * 7919, true);
fs.writeFileSync(out + '/raw.bin', Buffer.concat(g.fr)); fs.writeFileSync(out + '/raw.json', JSON.stringify({ W: g.W, H: g.H, n: g.fr.length, title: g.title }));
