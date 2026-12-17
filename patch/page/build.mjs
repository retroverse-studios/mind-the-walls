// Builds ../../site/patcher.html: page.html with our part, the patcher and the player
// put inside. Run `make page`, which builds the part first.
import { build } from 'esbuild';
import fs from 'node:fs';
import { execFileSync } from 'node:child_process';
import { createRequire } from 'node:module';
import './patcher.js';
const out = '../build/';
const sym = Object.fromEntries(fs.readFileSync(out + 'rooms.sym', 'utf8').split('\n').map((l) => l.match(/^(Mix|PowerOn|Vectors|PF[012][LR]|NameCol|Run[0-3]|Bot[01]|RunCol|BotCol|HitCol|ShotRow|\w+Word|Word(?:Lo|Hi)|HINT)\s+([0-9a-f]{4})/)).filter(Boolean).map((m) => [m[1], parseInt(m[2], 16)]));
const part = { code: fs.readFileSync(out + 'rooms.bin').toString('base64'), sym,
  font: JSON.parse(execFileSync('python3', ['-B', '-c', 'import json,title; print(json.dumps(title.FONT))'], { cwd: '../tools' })), looks: JSON.parse(fs.readFileSync('../tools/looks.json', 'utf8')) };
const pal = [...createRequire(import.meta.url)('6502.ts/lib/machine/stella/tia/palette').NTSC].slice(0, 128).map((v) => [v & 255, v >> 8 & 255, v >> 16 & 255].map((b) => b.toString(16).padStart(2, '0')).join('')).join('');
const alias = { fs: './empty.js', path: './empty.js', crypto: './empty.js' };
const used = new Set();                                   // the packages that end up in the page
const bundle = async (f) => {
  const r = await build({ entryPoints: [f], bundle: true, minify: true, format: 'iife', write: false, metafile: true, alias, legalComments: 'inline' });
  for (const i of Object.keys(r.metafile.inputs)) { const m = i.match(/^.*node_modules\/((?:@[^/]+\/)?[^/]+)/); if (m) used.add(m[0]); }
  return r.outputFiles[0].text;
};
const notices = () => [...used].sort().map((d) => {
  const p = JSON.parse(fs.readFileSync(d + '/package.json', 'utf8')), f = fs.readdirSync(d).find((n) => /^(licen[cs]e|copying)/i.test(n));
  const readme = f ? '' : (fs.readFileSync(d + '/README.md', 'utf8').match(/\n[^\n]*licen[cs]e[^\n]*\n[\s\S]*Permission is hereby[\s\S]*/i)?.[0] ?? '').trim();   // some keep it there
  if (!f && !readme) throw new Error('No licence text for ' + p.name);
  return `${p.name} ${p.version} (${typeof p.license === 'string' ? p.license : p.license?.type})\n\n${f ? fs.readFileSync(d + '/' + f, 'utf8').trim() : readme}`;
}).join('\n\n----\n\n').replace(/&/g, '&amp;').replace(/</g, '&lt;');
const crc = Patcher.crc32(fs.readFileSync('../rom/berzerk.a26'));
const inside = { WORKER: await bundle('worker.js'), PLAYER: await bundle('player.js'), PATCHER: fs.readFileSync('patcher.js', 'utf8'), PART: JSON.stringify(part), PALETTE: pal, CRC: String(crc) };
inside.NOTICES = notices();
let page = fs.readFileSync('page.html', 'utf8');
for (const [k, v] of Object.entries(inside)) page = page.replace(new RegExp(`/\\*${k}\\*/(null|0)?`), () => k === 'CRC' || k === 'NOTICES' ? v : v.replace(/<\/(script)/gi, '<\\/$1').replace(/<!--/g, '<\\!--'));
fs.mkdirSync('../../site', { recursive: true });
fs.writeFileSync('../../site/patcher.html', page);
fs.writeFileSync(out + 'part.json', JSON.stringify(part));
console.log('Made site/patcher.html,', Math.round(page.length / 1024), 'KB');
