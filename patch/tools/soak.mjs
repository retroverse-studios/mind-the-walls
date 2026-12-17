// Two minutes of each of the twelve games with the stick pushed about at random.
//   node soak.mjs ROM
// Checks that the place on the map changes only when the room does, and counts the lines of every frame.
import { load } from './sim.mjs';
let seed = 7; const rnd = (n) => (seed = (seed * 1103515245 + 12345) & 0x7fffffff, (seed >> 12) % n);
let bad = 0;
for (let game = 1; game <= 12; game++) {
  const s = await load(process.argv[2]); s.run(70);
  for (let i = 1; i < game; i++) { s.select(true); s.run(4); s.select(false); s.run(12); }
  s.reset(true); s.run(5); s.reset(false); s.run(60);
  const chosen = s.peek(0x80); s.counts = {}; s.odd = [];
  let at = s.peek(0xFA) + ',' + s.peek(0xFB), level = s.peek(0xDC), was = s.peek(0x81), rooms = 0, stray = 0, otto = 0, left = 0;
  for (let f = 0; f < 7200; f++) {
    if (left-- <= 0) { s.stick(0, ['', 'L', 'R', 'U', 'D', 'RF', 'LF', 'UF', 'DF'][rnd(9)]); left = 5 + rnd(40); }
    if (s.peek(0xDA) === 0) s.bus.write(0xDA, 2);                          // never run out of lives
    s.step();
    if (s.peek(0xF6) >= 3) otto++;
    const n = s.peek(0xFA) + ',' + s.peek(0xFB), l = s.peek(0xDC), now = s.peek(0x81);
    // the place may change when a room is left (a life lost) and when the next one is set up, and at no other time
    const leaving = l !== level, arriving = was === 0xFF && now !== 0xFF;
    if (leaving) { level = l; rooms++; }
    if (n !== at && !leaving && !arriving) stray++;
    at = n; was = now;
  }
  const odd = Object.keys(s.counts).filter((k) => k !== '262');
  if (stray || odd.length) bad++;
  console.log(`game ${game} (${chosen.toString(16)}): ${rooms} rooms, chaser out for ${Math.round(otto / 60)} s, stray changes ${stray}, lines ${JSON.stringify(s.counts)}`);
}
console.log(bad ? `${bad} games need a look` : 'All twelve kept time and kept their place.');
