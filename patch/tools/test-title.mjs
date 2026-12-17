// The title screen: does it keep time, start the right game from any moment, and come back?
//   node test-title.mjs build/rooms-8k.bin ORIGINAL
import fs from 'node:fs';
import { load } from './sim.mjs';
const [, , ours, original] = process.argv, rom = fs.readFileSync(original); let bad = 0;
const must = (ok, what) => { console.log(ok ? 'ok   ' : 'WRONG', what); if (!ok) bad++; };
const tap = (s, k, n = 4) => { s.stick(0, k); s.run(n); s.stick(0, ''); s.run(4); };
const worst = (s) => Math.max(0, ...s.odd.map(([, n]) => Math.abs(n - 262)));
let s = await load(ours); s.run(3000); must(!s.odd.length, '3,000 frames of the title, all 262 lines');
let right = 0, off = 0, back = 0;
for (let g = 0; g < 12; g++) for (let k = 0; k < 10; k++) {
  s = await load(ours); s.run(20 + g * 53 + k * 37); s.odd = [];
  if (k % 2) for (let i = 0; i < g; i++) tap(s, 'R'); else for (let i = g; i < 12 && g; i++) tap(s, 'L');
  if (k % 3) tap(s, 'F'); else { s.reset(true); s.run(4); s.reset(false); }
  s.run(60);
  const n = g < 9 ? g + 1 : g + 7;                              // the original counts in tens and units
  if (s.peek(0x80) === n && s.peek(0x88) === rom[0xec4 + n] && s.peek(0xDA) === 2 && s.peek(0x81) === 2) right++;
  s.stick(0, 'URDL'[k % 4]); s.run(40); s.stick(0, '');
  while (s.peek(0x81) !== 2) s.step();
  s.select(true); s.run(5); s.select(false); s.run(200);
  if (s.peek(0x90) === g && s.peek(0x99) <= 3 && s.peek(0xC6) < 4) { tap(s, 'F'); s.run(60); if (s.peek(0x80) === n) back++; }
  off = Math.max(off, worst(s));
}
must(right === 120, `each of the twelve games started from ten different moments: right ${right} of 120`);
must(back === 120, `SELECT came back to the title at the same game, and it started again: ${back} of 120`);
must(off <= 2, `going in and out, the worst frame was ${off} lines out`);
process.exit(bad ? 1 : 0);
