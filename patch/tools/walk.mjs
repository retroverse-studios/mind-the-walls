// Walk round the map and come back: is the room we left still there?
//   node walk.mjs ROM [png folder]
// The walker is moved to each way out by hand, so this tests the rooms and not the fighting.
import { load } from './sim.mjs';
const s = await load(process.argv[2]), put = (a, v) => s.bus.write(a, v);
s.run(70); s.reset(true); s.run(5); s.reset(false); s.run(70);
const WAY = { R: [145, 74], L: [1, 74], U: [73, 2], D: [73, 151] };       // where each way out is: across, down
// wall plan, and where each robot starts from side to side, read as soon as the room is up
const look = () => `${s.peek(0x82)}:${[0, 1, 2, 3, 4, 5].map((i) => s.peek(0xC1 + i)).join('.')}`;
function go(k) {
  while (s.peek(0xE5) !== 0xFF) s.step();                                 // the original waits a moment before it reads the stick
  const before = s.peek(0xDC); let n = 0;
  s.stick(0, [k]);
  while (s.peek(0xDC) === before) { put(0x93, WAY[k][0]); put(0x8B, WAY[k][1]); put(0x92, 0xFF); s.step(); if (++n > 30) throw new Error('did not leave by ' + k); }
  s.stick(0, []);
  while (s.peek(0x81) === 0xFF) s.step();
  return look();
}
let same = 0, all = 0, dead = 0;
const lap = (path) => { const a = look0; let b; for (const k of path) b = go(k); all++; if (a === b) same++; look0 = b; };
let look0 = go('R');
for (const p of ['LR', 'UD', 'DU', 'RL', 'RDLU', 'URDL', 'RRLL', 'DDUU', 'RRDDLLUU', 'LURD'] ) { put(0xDA, 2); lap([...p]); }
console.log(`Came back by another door or the same one ${all} times. Same walls and robots: ${same}.`);
// and how many of the four plans turn up over a long walk?
const plans = {}; for (let i = 0; i < 60; i++) { put(0xDA, 2); const r = go('RDRURDDL'[i % 8]); plans[r[0]] = (plans[r[0]] ?? 0) + 1; }
console.log('Wall plans over 60 rooms:', JSON.stringify(plans));
// lose a life: do we wake in the same room?
put(0xDA, 2); s.run(30); let b = look0 = go('R'); const g = s.peek(0xDC); s.run(120); put(0x8B, 0); put(0x91, 3);
let n = 0; while (s.peek(0xDC) === g && n++ < 600) s.step(); while (s.peek(0x81) === 0xFF) s.step();
console.log('After losing a life:', look() === b ? 'the same room' : 'another room', `(lives left ${s.peek(0xDA)})`);
console.log('Lines in each frame:', JSON.stringify(s.counts));
if (process.argv[3]) { s.run(60); s.png(process.argv[3]); }
