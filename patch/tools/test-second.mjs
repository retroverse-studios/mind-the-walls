// The second player. Run it on two builds, one with SECOND=no:
//   node test-second.mjs ROM ALONE-ROM [png folder]
import { load } from './sim.mjs';
let bad = 0; const must = (ok, what) => { console.log(ok ? 'ok   ' : 'WRONG', what); if (!ok) bad++; };
let seed = 11; const rnd = (n) => (seed = (seed * 1103515245 + 12345) & 0x7fffffff, (seed >> 12) % n);
const ANY = ['', 'L', 'R', 'U', 'D', 'RF', 'LF', 'UF', 'DF'], TIMER = 0xF6, X = 0xAE, BASE = 0xD1, Y = 0xD9, NONE = [1, 4, 7, 12];
async function begin(file, game) {
  const s = await load(file); s.run(70);
  for (let i = 1; i < game; i++) { s.select(true); s.run(4); s.select(false); s.run(12); }
  s.reset(true); s.run(5); s.reset(false); s.run(5); while (s.peek(0xE5) !== 0xFF) s.step();
  s.put = (a, v) => s.bus.write(a, v); s.counts = {}; return s;
}
const odd = (s) => Object.keys(s.counts).filter((k) => k !== '262').length;
// keep the walker out of it: in the middle of the left side, alive, with nothing shooting
const calm = (s) => { s.put(0x93, 12); s.put(0x8B, 70); if (s.peek(0x91) > 4) s.put(0x91, 0); s.put(0xDA, 2); for (let i = 0; i < 9; i++) s.put(0xB8 + i, 0x7F); };
const go = (s, n) => { for (let i = 0; i < n; i++) { calm(s); s.step(); } };
const [rom, alone, out] = process.argv.slice(2);

for (let game = 1; game <= 12; game++) {                                  // nobody there: the same game, picture for picture
  const a = await begin(rom, game), b = await begin(alone, game); let left = 0, diff = 0;
  for (let f = 0; f < 2400; f++) {
    if (left-- <= 0) { const k = ANY[rnd(9)]; a.stick(0, [...k]); b.stick(0, [...k]); left = 5 + rnd(40); }
    for (const s of [a, b]) { if (s.peek(0xDA) === 0) s.put(0xDA, 2); s.step(); }
    if (a.img.some((v, i) => v !== b.img[i])) diff++;
  }
  if (diff || odd(a)) must(false, `game ${game} with nobody on the second stick: ${diff} pictures differ, lines ${JSON.stringify(a.counts)}`);
}
must(!bad, 'with nobody on the second stick, all twelve games match the build without it, 40 seconds each');
{ const s = await begin(alone, 1); s.stick(1, ['R']); go(s, 1200); must(s.peek(TIMER) === 0, 'SECOND=no: the second stick does nothing'); }

const waits = [], moves = [], after = [];
for (let game = 1; game <= 12; game++) {
  const s = await begin(rom, game); let n = 0;
  s.stick(1, ['U']); go(s, 6); s.stick(1, []);                            // one touch is enough
  while (s.peek(TIMER) < 3 && n < 2000) { go(s, 1); n++; } waits.push(+(n / 60).toFixed(1));
  go(s, 4); const pl = [];
  for (const [k, a, want] of [['R', X, 145], ['L', X, 2], ['D', BASE, 151], ['U', BASE, 2]]) {
    s.stick(1, [k]); go(s, 60); const was = s.peek(a); go(s, 0); go(s, 340); pl.push(s.peek(a) === want || was === want);
    if (out && game === 3 && k === 'R') s.png(`${out}/second-right.png`);
  }
  moves.push(pl.every(Boolean));
  s.stick(1, ['R', 'D']); go(s, 40); s.stick(1, []); go(s, 2); const rest = s.peek(X); go(s, 240); const still = s.peek(X) === rest && s.peek(TIMER) > 3;
  go(s, 120); const t = s.peek(TIMER), gone = NONE.includes(game) ? t === 0 : t === 3;
  go(s, 400); after.push(still && gone && (NONE.includes(game) ? s.peek(TIMER) === 0 : s.peek(X) !== rest));
  if (odd(s)) must(false, `game ${game}: lines ${JSON.stringify(s.counts)}`);
}
must(waits.every((w) => w > 3 && w < 7), 'one touch brings it in every game, in seconds: ' + waits.join(' '));
must(moves.every(Boolean), 'it goes to all four edges and stops there, in every game');
must(after.every(Boolean), 'let go: it waits about five seconds, then the computer has it (or it goes, in the games with none) ' + after.map((v) => v ? 'y' : 'N').join(''));

// the walker stands in the way. Is he caught, and only if somebody is on the second stick?
async function stand(push) {
  const s = await begin(rom, 1); if (push) s.stick(1, ['R']); go(s, 500); const l = s.peek(0xDC); let n = 0; s.put(X, 100);
  while (s.peek(0xDC) === l && n++ < 900) {
    if (s.peek(0x91) < 5) { s.put(0x93, 60); s.put(0x8B, 70); } for (let i = 0; i < 9; i++) s.put(0xB8 + i, 0x7F);
    if (push) s.stick(1, s.peek(BASE) > 62 ? ['L', 'U'] : ['L', 'D']); s.step();
  }
  return [s, s.peek(0xDC) !== l && s.peek(0xDA) === 1];
}
must(!(await stand(false))[1], 'nobody on the second stick: the walker stands there unharmed');
{ const [s, caught] = await stand(true); let n = 0; must(caught, 'the second player catches him, and he loses a life');
  while (s.peek(0x81) === 0xFF) s.step(); while (s.peek(0xE5) !== 0xFF) s.step(); s.stick(1, []);
  while (s.peek(TIMER) < 3 && n < 2000) { go(s, 1); n++; } must(n > 180 && n < 420, `and is back in the next room ${(n / 60).toFixed(1)} s after everyone can move, with no new touch`); }

{ const s = await begin(rom, 2); s.stick(1, ['R']); go(s, 420); let t = 0, n = 0;  // a weak one can be shot, whoever has it
  s.stick(0, ['R']); go(s, 3); s.stick(0, []);
  while (s.peek(TIMER) > 3 && n++ < 600) { s.stick(1, s.peek(BASE) > 62 ? ['U'] : ['D']); s.stick(0, n % 20 < 4 ? ['F'] : []); go(s, 1); }
  const shot = s.peek(TIMER) < 3; go(s, 2); s.stick(0, []); while (s.peek(TIMER) < 3 && t++ < 900) go(s, 1);
  must(shot && t > 200 && t < 420 && s.peek(TIMER) > 3, `shot in a game with a weak chaser, the second player is back in ${(t / 60).toFixed(1)} s`); }

const lines = {}; let rooms = 0, held = 0;                                // both sticks at random, a minute and a half of each game
for (let game = 1; game <= 12; game++) {
  const s = await begin(rom, game); const left = [0, 0]; let level = s.peek(0xDC);
  for (let f = 0; f < 5400; f++) {
    for (const p of [0, 1]) if (left[p]-- <= 0) { s.stick(p, [...ANY[rnd(9)]]); left[p] = 5 + rnd(40); }
    if (s.peek(0xDA) === 0) s.put(0xDA, 2); s.step();
    if (s.peek(TIMER) > 3) { held++; if (s.peek(X) > 146 || s.peek(Y) > 154) { must(false, 'out of bounds'); break; } }
    if (s.peek(0xDC) !== level) { level = s.peek(0xDC); rooms++; }
  }
  for (const [k, v] of Object.entries(s.counts)) lines[k] = (lines[k] ?? 0) + v;
}
must(Object.keys(lines).join() === '262', `both sticks at random: ${rooms} rooms, second player on the chaser for ${Math.round(held / 60)} s, lines ${JSON.stringify(lines)}`);
process.exit(bad ? 1 : 0);
