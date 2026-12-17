// Three pictures: a room, the next one, and back again.  node pictures.mjs ROM OUT-PREFIX [rooms to cross first]
import { load } from './sim.mjs';
const s = await load(process.argv[2]), out = process.argv[3], put = (a, v) => s.bus.write(a, v);
s.run(70); s.reset(true); s.run(5); s.reset(false); s.run(70);
const go = (k, x) => { while (s.peek(0xE5) !== 255) s.step(); const b = s.peek(0xDC); s.stick(0, [k]); while (s.peek(0xDC) === b) { put(0x93, x); put(0x8B, 74); put(0x92, 255); s.step(); } s.stick(0, []); while (s.peek(0x81) === 255) s.step(); s.run(14); };
for (let i = 0; i < +(process.argv[4] ?? 1); i++) go('R', 145);
go('R', 145); go('L', 1); s.png(out + '1.png'); go('R', 145); s.png(out + '2.png'); go('L', 1); s.png(out + '3.png');
