// Joins a person's own 4K ROM to our part, as tools/patch.py does, and sets the
// choices. Runs in the page, and in Node for the tests. No part of the original
// program is in here: only where it is changed, and to what.
(function (root) {
  'use strict';
  const bytes = (b64) => Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
  const crc32 = (a) => { let c = ~0; for (const v of a) { c ^= v; for (let k = 0; k < 8; k++) c = c & 1 ? (c >>> 1) ^ 0xedb88320 : c >>> 1; } return ~c >>> 0; };

  // the places changed: where, what must be there, what goes in, and which choice it belongs to
  const OURS = [0x8d, 0xf8, 0xff];
  const CHANGES = [
    [0xf8ef, [0xa5, 0xe4, 0x29, 0x03], OURS],
    [0xf2d5, [0xc6, 0xda, 0x4c], OURS],
    [0xf8d4, [0x20, 0x86], [0x00], 'open'],
    [0xf837, [0xff, 0x85], [0x07], 'open'],
    [0xf135, [0xff, 0x85], [0x07], 'open'],
    [0xf44f, [0xa5, 0x88, 0x29, 0x30, 0xf0], OURS, 'second'],
    [0xf000, [0x4c, 0xac, 0xf9], OURS, 'title'],
    [0xf209, [0x85, 0x19, 0x85], OURS, 'title'],
  ];

  // what a file is: { rom, known } or { error }
  function read(file, knownCrc) {
    let rom = file;
    if (rom[0] === 0x50 && rom[1] === 0x4b) return { error: 'That is a zip file. Unzip it and choose the file inside.' };
    if (rom.length === 8192 && rom.subarray(0, 4096).every((v, i) => v === rom[4096 + i])) rom = rom.subarray(0, 4096);
    if (rom.length !== 4096) return { error: `That file is ${file.length.toLocaleString()} bytes. The original cartridge is 4,096.` };
    if (!CHANGES.every(([at, old]) => old.every((v, i) => rom[at - 0xf000 + i] === v))) return { error: 'That file is the right size, but it is not the Berzerk this page knows. It knows the 1982 American one.' };
    return { rom: rom.slice(), known: crc32(rom) === knownCrc };
  }

  // the 256 shuffled numbers behind a building: the same sums as tools/mix.py
  function mix(building) {
    const n = Array.from({ length: 256 }, (_, i) => i); let x = building >>> 0;
    for (let i = 255; i > 0; i--) { x = (Math.imul(x, 1664525) + 1013904223) >>> 0; const j = (x >>> 16) % (i + 1); [n[i], n[j]] = [n[j], n[i]]; }
    return n;
  }
  const plan = (m, across, down) => m[m[(m[across & 255] + down) & 255]] >> 3 & 3;

  // the four wall plans, read from the visitor's own file: 42 rows of 40 blocks each, true where there is wall
  function plans(rom) {
    return [0, 1, 2, 3].map((p) => Array.from({ length: 42 }, (_, r) => {
      const at = p * 42 + r, a = rom[0xb00 + at], b = rom[0xd00 + at], c = rom[0xe00 + at], half = [];
      for (let i = 4; i < 8; i++) half.push(a >> i & 1); for (let i = 7; i >= 0; i--) half.push(b >> i & 1); for (let i = 0; i < 8; i++) half.push(c >> i & 1);
      return [...half, ...half.slice().reverse()].map(Boolean);
    }));
  }

  // the word as blocks: five rows, forty wide. Null if it does not fit
  function blocks(word, font) {
    const w = word.toUpperCase().split('');
    if (!w.length || w.length > 6 || !w.every((c) => font[c])) return null;
    const rows = [0, 1, 2, 3, 4].map((r) => w.map((c) => font[c][r]).join('.'));
    if (rows[0].length > 40) return null;
    const left = Math.floor((40 - rows[0].length) / 2);
    return rows.map((r) => ('.'.repeat(left) + r).padEnd(40, '.'));
  }
  // and as the console's six columns, bottom row first
  function columns(rows) {
    const up = [...rows].reverse(), out = [];
    for (const half of [0, 20]) {
      const pack = (from, n, bit) => up.map((r) => Array.from({ length: n }, (_, i) => (r[half + from + i] === '#') << bit(i)).reduce((a, b) => a | b, 0));
      out.push(pack(0, 4, (i) => 4 + i), pack(4, 8, (i) => 7 - i), pack(12, 8, (i) => i));
    }
    return out;
  }

  // want: { building, open, second, title, word, ramp }. The ramp is ten colours, from the bottom of the word up
  function build(rom, want, part) {
    const ours = bytes(part.code), theirs = rom.slice();
    ours.set(mix(want.building), part.sym.Mix - 0xf000);
    for (const [at, , now, choice] of CHANGES) if (!choice || want[choice]) theirs.set(now, at - 0xf000);
    if (want.title) {
      const pic = blocks(want.word, part.font); if (!pic) throw new Error('That word does not fit the title.');
      columns(pic).forEach((col, i) => ours.set(col.flatMap((v) => Array(8).fill(v)), part.sym[['PF0L', 'PF1L', 'PF2L', 'PF0R', 'PF1R', 'PF2R'][i]] - 0xf000));
      ours.set(want.ramp.flatMap((v) => Array(4).fill(v)), part.sym.NameCol - 0xf000);
    } else for (const v of [0, 2]) ours.set([part.sym.PowerOn & 255, part.sym.PowerOn >> 8], part.sym.Vectors - 0xf000 + v);
    const out = new Uint8Array(8192); out.set(ours); out.set(theirs, 4096);
    return out;
  }

  root.Patcher = { read, build, blocks, mix, plan, plans, bytes, crc32 };
})(typeof window === 'undefined' ? globalThis : window);
