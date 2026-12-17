// Plays the nine rooms with no window, and stops at the first thing wrong.
//   node tools/check.mjs [png folder]
import fs from 'node:fs';
import { load } from '../../patch/tools/sim.mjs';
const here = (f) => decodeURIComponent(new URL('../build/' + f, import.meta.url).pathname);
const sym = Object.fromEntries(fs.readFileSync(here('nine.sym'), 'utf8').split('\n').map((l) => l.match(/^(\S+)\s+([0-9a-f]{4})/)).filter(Boolean).map((m) => [m[1], parseInt(m[2], 16)]));
let bad = 0; const must = (ok, what) => { console.log(ok ? 'ok   ' : 'WRONG', what); if (!ok) bad++; };
const lines = {}, out = process.argv[2];
async function open() {
  const s = await load(here('nine-rooms.bin'));
  s.p = (n, i = 0) => s.peek(sym[n] + i); s.put = (n, v, i = 0) => s.bus.write(sym[n] + i, v);
  // the walls as the console has them, and where the guest can stand
  s.walls = () => { const g = []; for (let r = 0; r < 20; r++) { const b = [0, 1, 2, 3, 4, 5].map((c) => s.peek(0xF080 + c * 20 + 19 - r)), row = []; for (const h of [0, 3]) { for (let i = 4; i < 8; i++) row.push(b[h] >> i & 1); for (let i = 7; i >= 0; i--) row.push(b[h + 1] >> i & 1); for (let i = 0; i < 8; i++) row.push(b[h + 2] >> i & 1); } g.push(row); } return g; };
  s.fits = (g, x, t) => { for (const r of [t + 1, t + 5, t + 9]) for (const c of [x + 1, x + 5]) if (g[r >> 2]?.[c >> 2]) return false; return x >= 0 && x <= 152 && t >= 0 && t <= 70; };
  // the first step on a shortest way to somewhere that will do
  s.way = (will, avoid = () => false) => {
    const g = s.walls(), X = s.p('OX'), T = s.p('OT'), from = new Map([[X * 100 + T, null]]), todo = [[X, T]];
    for (let i = 0; i < todo.length; i++) { const [x, t] = todo[i]; if (will(x, t)) { let k = x * 100 + t, d = ''; while (from.get(k)) { d = from.get(k)[1]; k = from.get(k)[0]; } return d || '.'; }
      for (const [dx, dt, d] of [[0, -1, 'U'], [0, 1, 'D'], [-1, 0, 'L'], [1, 0, 'R']]) { const a = x + dx, b = t + dt, k = a * 100 + b; if (!from.has(k) && s.fits(g, a, b) && !avoid(a, b)) { from.set(k, [x * 100 + t, d]); todo.push([a, b]); } } }
    return null; };
  s.go = (d) => { s.stick(0, d && d !== '.' ? [d] : []); s.step(); };
  s.ready = () => { let n = 0; while ((s.p('BSTEP') !== 255 || s.p('DARK')) && n++ < 400) s.go(''); };
  s.leave = (d) => { const r = s.p('ROOM'), at = { U: (x, t) => t === 0, D: (x, t) => t === 70, L: (x) => x === 0, R: (x) => x === 152 }[d]; let n = 0; while (s.p('ROOM') === r && n++ < 1500) { const w = s.way(at); if (!w) return false; s.go(w === '.' ? d : w); } s.ready(); return s.p('ROOM') !== r; };
  s.shot = (n) => { if (out) s.png(`${out}/${n}.png`); };
  s.sum = () => { for (const [k, v] of Object.entries(s.counts)) lines[k] = (lines[k] ?? 0) + v; };
  s.run(20); s.ready(); return s;
}
const WAYS = ['RD', 'LD', 'D', 'URD', 'UDLR', 'ULD', 'UR', 'LUR', 'LU'], STEP = { U: -3, D: 3, L: -1, R: 1 }, BACK = { U: 'D', D: 'U', L: 'R', R: 'L' };

{ // every door, both ways, on foot
  const s = await open(); s.put('OPENED', 1); let n = 0, ok = 0, jumps = 0;
  const tour = 'RULLDDRRUDLLUR'; let at = 4;
  for (const d of 'UDDULRRL') { const want = at + STEP[d]; n++; if (s.leave(d) && s.p('ROOM') === want) ok++; at = want; }
  for (const d of 'ULRLDURLDDRRLRU' + 'UDL') { if (!WAYS[at].includes(d)) continue; n++; const want = at + STEP[d]; if (s.leave(d) && s.p('ROOM') === want) ok++; at = want; }
  must(ok === n, `${ok} of ${n} doors walked through, each to the right room`); s.sum();
}
{ // a room you leave is rebuilt, and one that holds still is not
  const s = await open(); const pic = () => JSON.stringify(s.walls()); s.leave('L'); const a = pic(); s.shot('changed-1'); s.leave('R'); s.leave('L'); const b = pic(); s.shot('changed-2'); must(a !== b, 'go back, and the walls have moved');
  let same = 0, run = 0, seen = new Set(); for (let i = 0; i < 40; i++) { const k = pic(); s.leave('R'); s.leave('L'); if (pic() === k) same++; seen.add(pic()); } must(!same, `and again, forty times: ${seen.size} different rooms`);
  s.put('HELD', 1, 3); const c = pic(); s.leave('R'); s.leave('L'); must(pic() === c, 'once it holds still, it does'); s.sum();
}
// stand where the robot will notice; move again if it has wandered off
function sit(s, limit = 3000) {
  const r = s.p('ROOM'); let n = 0;
  while (!s.p('HELD', r) && n++ < limit) {
    if (s.p('OUT') || s.p('DARK') || s.p('ROOM') !== r) return 0;
    const x = s.p('OX', 1), t = s.p('OT', 1), near = Math.abs(s.p('OX') - x) < 15 && Math.abs(s.p('OT') - t) < 11;
    s.go(near ? '' : s.way((a, b) => Math.abs(a - x) < 12 && Math.abs(b - t) < 8) ?? '');
  }
  return s.p('HELD', r) ? n : 0;
}
{ // sitting with a robot
  const s = await open(); s.leave('L'); const t = sit(s); must(t, `sat with a robot until it stopped: ${(t / 60).toFixed(1)} s from the door, walls at ${s.p('HEAT')}`); s.run(30); s.shot('thanks');
  s.run(1200); must(!s.p('OUT') && !s.p('HEAT'), 'and in that room you can stand for twenty seconds in peace'); s.shot('held'); s.sum();
}
{ // standing about
  const s = await open(); s.leave('L'); let n = 0; s.stick(0, []); const pics = { 60: 'warm-1', 300: 'warm-2', 460: 'warm-3' };
  while (!s.p('OUT') && n++ < 3000) { s.put('EAR', 0); s.step(); if (pics[n]) s.shot(pics[n]); } must(n < 900, `stand still and he comes, after ${(n / 60).toFixed(1)} s`); s.run(20); s.shot('watchman');
  let m = 0; while (!s.p('DARK') && m++ < 2000) s.step(); s.run(20); s.shot('led'); s.run(300); s.ready(); must(s.p('ROOM') === 4 && !s.p('OUT'), `he reaches you in ${(m / 60).toFixed(1)} s, and you are in the lobby`);
  s.sum();
}
// a route to a way out at the top, by way of any two places, that he would not catch you on
function dodge(s) {
  const g = s.walls(), ok = (x, t) => x > 5 && x < 147 && t < 63 && s.fits(g, x, t), D = [[0, -1, 'U'], [0, 1, 'D'], [-1, 0, 'L'], [1, 0, 'R']];
  const flood = (starts) => { const from = new Map(starts.map(([x, t]) => [x * 100 + t, null])), todo = [...starts]; for (let i = 0; i < todo.length; i++) { const [x, t] = todo[i]; for (const [dx, dt] of D) { const a = x + dx, b = t + dt, k = a * 100 + b; if (!from.has(k) && ok(a, b)) { from.set(k, x * 100 + t); todo.push([a, b]); } } } return from; };
  const tops = []; for (let x = 66; x < 90; x++) if (ok(x, 0)) tops.push([x, 0]);
  const home = flood(tops), pts = []; for (let x = 10; x < 146; x += 18) for (let t = 4; t < 62; t += 10) if (home.has(x * 100 + t)) pts.push([x, t]);
  const floods = pts.map((p) => flood([p])), me = s.p('OX') * 100 + s.p('OT'), leg = (from, k) => { const l = []; for (; k != null; k = from.get(k)) l.push(k); return l; }; let best = null;
  const tread = Number(process.env.TREAD ?? sym.TREAD) / sym.WALK;
  // walk a leg, with him after you. Null if he gets you
  const chase = (path, him) => { let [hx, ht, part] = him; for (const k of path) { const gx = k / 100 | 0, gt = k % 100; if ((part += tread) >= 1) { part--; hx += Math.sign(gx - hx); ht += Math.sign(gt - ht); } if (Math.abs(hx - gx) < 9 && Math.abs(ht - gt) < 11) return null; } return [hx, ht, part]; };
  pts.forEach((p, i) => { if (!floods[i].has(me)) return; const one = leg(floods[i], me), a = chase(one, [s.p('OX', 2), s.p('OT', 2), 0]); if (!a) return;
    pts.forEach((q, j) => { const two = leg(floods[j], p[0] * 100 + p[1]), b = chase(two, a); if (!b) return; const three = leg(home, q[0] * 100 + q[1]), n = one.length + two.length + three.length; if ((!best || n < best.length) && chase(three, b)) best = [...one, ...two, ...three]; }); });
  return best;
}
{ // the cupboard: warm the walls from the far side of it, let him come through, go round him and in
  let won = 0, caught = 0; const time = [];
  for (let k = 0; k < 8; k++) {
    const s = await open(); s.put('COUNT', k * 3, 5); s.leave('R'); const n0 = s.frame; let side = 108;
    while (s.frame - n0 < 60 * 120 && s.p('ROOM') !== 2) {
      if (s.p('DARK')) { caught++; s.run(150); s.ready(); s.leave('R'); side = side === 108 ? 76 : 108; continue; }
      if (s.p('OUT') !== 1) { s.go(s.way((x, t) => Math.abs(x - side) < 8 && (side === 76 ? t > 28 && t < 36 : t < 14)) ?? ''); continue; }
      const path = dodge(s); if (!path) { s.go(''); continue; }
      if (k === 0) s.shot('breaking');
      for (const to of path) { let w = 0; while (s.p('ROOM') === 5 && !s.p('DARK') && s.p('OX') * 100 + s.p('OT') !== to && w++ < 6) { const dx = (to / 100 | 0) - s.p('OX'), dt = to % 100 - s.p('OT'); s.go(dx > 0 ? 'R' : dx < 0 ? 'L' : dt > 0 ? 'D' : 'U'); } }
      for (let w = 0; w < 6 && s.p('ROOM') === 5 && s.p('OT') === 0; w++) s.go('U');
    }
    if (s.p('ROOM') === 2) { won++; time.push(Math.round((s.frame - n0) / 60)); if (k === 0) { s.ready(); s.run(30); s.shot('never-moved'); } } s.sum();
  }
  must(won === 8, `the cupboard opened and the room behind it reached, ${won} of 8, in seconds: ${time.join(' ')} (caught ${caught} times)`);
}
{ // the whole thing: all seven rooms made to hold still, and the one that never moved
  const s = await open(); let n0 = s.frame, caught = 0, tries = 0; const path = (a, b) => { const seen = { [a]: '' }, q = [a]; while (q.length) { const r = q.shift(); if (r === b) return seen[r]; for (const d of WAYS[r]) { const t = r + STEP[d]; if (t === 2 || seen[t] !== undefined) continue; seen[t] = seen[r] + d; q.push(t); } } };
  for (const r of [3, 0, 1, 6, 7, 8]) for (let k = 0; k < 12 && !s.p('HELD', r); k++) { tries++; let at = s.p('ROOM'); for (const d of path(at, r)) if (!s.leave(d)) break; if (s.p('ROOM') !== r) { s.ready(); continue; } if (!sit(s)) { if (s.p('OUT') && !s.p('DARK')) { const d = WAYS[r][0]; s.leave(d); } if (s.p('DARK')) caught++; s.run(200); s.ready(); } }
  const held = [0, 1, 3, 6, 7, 8].filter((r) => s.p('HELD', r)).length; must(held === 6, `${held} of the six open rooms held still, in ${tries} tries and ${Math.round((s.frame - n0) / 60)} s, caught ${caught} times`); s.shot('map'); s.sum();
}
{ // ten minutes of a guest who does anything at all
  const s = await open(); let seed = 5; const rnd = (n) => (seed = (seed * 1103515245 + 12345) & 0x7fffffff, (seed >> 12) % n); let left = 0, rooms = 0, led = 0, in_ = 4, was = 0, low = 255, stuck = 0;
  for (let i = 0; i < 48; i++) s.bus.write(0x100 + i, s.peek(0x100 + i));
  for (let f = 0; f < 36000; f++) { if (left-- <= 0) { s.stick(0, ['', '', 'L', 'R', 'U', 'D', 'LU', 'RD', 'LD', 'RU'][rnd(10)].split('')); left = 10 + rnd(90); } s.step();
    if (s.p('ROOM') !== in_) { rooms++; in_ = s.p('ROOM'); } if (s.p('DARK') && !was) led++; was = s.p('DARK'); if (s.p('BSTEP') === 255 && !s.fits(s.walls(), s.p('OX'), s.p('OT'))) stuck++; if (s.p('ROOM') > 8) { must(false, 'no such room'); break; } }
  must(!stuck, `ten minutes at random: ${rooms} rooms, walked out ${led} times, never inside a wall`); s.sum();
}
must(Object.keys(lines).join() === '262', `every frame 262 lines: ${JSON.stringify(lines)}`);
process.exit(bad ? 1 : 0);
