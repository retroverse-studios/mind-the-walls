// The page must make the same cartridges as the Makefile, draw the map the cartridge
// plays, and hold none of the original.
import fs from 'node:fs';
import { execFileSync } from 'node:child_process';
import { load } from './sim.mjs';
import '../page/patcher.js';
const part = JSON.parse(fs.readFileSync('build/part.json', 'utf8')), file = new Uint8Array(fs.readFileSync('rom/berzerk.a26'));
const { rom, known } = Patcher.read(file, Patcher.crc32(file)); let bad = 0;
const must = (ok, what) => { console.log(ok ? 'ok   ' : 'WRONG', what); if (!ok) bad++; };
must(rom && known, 'knows the ROM');
must(Patcher.read(new Uint8Array([...file, ...file])).rom?.length === 4096, 'takes a doubled 8K file');
must([new Uint8Array(4096), new Uint8Array(2048), new Uint8Array(8192), new Uint8Array([0x50, 0x4b, 3, 4])].every((f) => Patcher.read(f).error), 'refuses other files');
const usual = fs.readFileSync('Makefile', 'utf8').match(/^BUILDING = (\d+)/m)[1];
for (const [b, doors, word, look, how, second] of [[usual, 'open', 'ROBOTS', 'Sunset', 'blend', 'yes'], [1, 'open', 'none', 'Sunset', 'blend', 'yes'], [1982, 'shut', 'MAZE', 'Blue', 'solid', 'no'], [9999, 'open', 'WALLS', 'Green', 'blend', 'no'], [7, 'shut', 'none', 'Sunset', 'blend', 'no']]) {
  execFileSync('make', ['-B', `BUILDING=${b}`, `DOORS=${doors}`, `WORD=${word}`, `LOOK=${look}`, `HOW=${how}`, `SECOND=${second}`, 'all'], { stdio: 'ignore' });
  const ramp = how === 'solid' ? Array(10).fill(part.looks[look].solid) : part.looks[look].blend;
  must(Buffer.compare(Buffer.from(Patcher.build(rom, { building: +b, open: doors === 'open', second: second === 'yes', title: word !== 'none', word, ramp }, part)), fs.readFileSync('build/rooms-8k.bin')) === 0, `building ${b}, doors ${doors}, title ${word} ${look} ${how}, second player ${second}: the same as make`);
}
execFileSync('make', ['-B', 'all'], { stdio: 'ignore' });
// walk about in the real thing and compare every room with the map the page draws
const s = await load('build/rooms-8k.bin'), m = Patcher.mix(+usual), put = (a, v) => s.bus.write(a, v);
s.run(70); s.reset(true); s.run(5); s.reset(false); s.run(70);
const WAY = { R: [145, 74, 1, 0], L: [1, 74, -1, 0], U: [73, 2, 0, -1], D: [73, 151, 0, 1] };
let x = 1, y = 0, right = s.peek(0x82) === Patcher.plan(m, 1, 0) ? 1 : 0, rooms = 1;
for (const k of 'RRDLLUURDDDLLLUUURRRRRDL') {
  put(0xDA, 2); while (s.peek(0xE5) !== 0xFF) s.step();
  const l = s.peek(0xDC); s.stick(0, [k]);
  while (s.peek(0xDC) === l) { put(0x93, WAY[k][0]); put(0x8B, WAY[k][1]); put(0x92, 0xFF); s.step(); }
  s.stick(0, []); while (s.peek(0x81) === 0xFF) s.step();
  x += WAY[k][2]; y += WAY[k][3]; rooms++; if (s.peek(0x82) === Patcher.plan(m, x, y)) right++;
}
must(right === rooms, `the map the page draws matches the cartridge in ${right} of ${rooms} rooms`);
const page = fs.readFileSync('../site/patcher.html', 'latin1'), ours = Buffer.from(part.code, 'base64'), found = [];
must(page.includes(part.code), 'the page holds the part tested here');
for (let i = 0; i + 8 <= 4096; i++) { const run = Buffer.from(file.subarray(i, i + 8)); if (new Set(run).size > 2 && ours.includes(run)) found.push((0xf000 + i).toString(16)); }
must(!found.length, 'no eight bytes in a row of the original in our part ' + found.join(' '));
must(['BERZERK', 'ROBOT5', ''].every((w) => !Patcher.blocks(w, part.font)) && Patcher.blocks('MUMMYS', part.font), 'words that will not fit are refused');
must(!page.includes(Buffer.from(file).toString('base64').slice(0, 40)), 'the original is not in the page');
process.exit(bad ? 1 : 0);
