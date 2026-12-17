"""Make the rooms, figures and words for the nine-room test.

  python3 rooms.py OUT.inc

A room is 40 blocks by 20, with eight pillars. Each pillar has one wall, going
up, down, left or right, which is how the arcade game made its rooms. Sixty-four
arrangements are kept. Every one is checked: from any door, a guest can walk to
every part of it.
"""
import os, sys, random
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../patch/tools'))
from title import SMALL

W, H = 40, 20
PILLARS = [(c, r) for r in (6, 13) for c in (8, 16, 23, 31)]
STEP = [(0, -1), (0, 1), (-1, 0), (1, 0)]                  # up, down, left, right
LONG = [7, 7, 8, 8]
DOORS = {'U': [(c, 0) for c in range(17, 23)], 'D': [(c, 19) for c in range(17, 23)], 'L': [(0, r) for r in range(8, 12)], 'R': [(39, r) for r in range(8, 12)]}
# name, colour, ways out
ROOMS = [('PANTRY', 0xC0, 'RD'), ('LINEN ROOM', 0x60, 'LD'), ('NEVER MOVED', 0x20, 'D'),
         ('KITCHEN', 0xA0, 'URD'), ('THE LOBBY', 0x80, 'UDLR'), ('WORKSHOP', 0xE0, 'ULD'),
         ('BOILERS', 0x50, 'UR'), ('POST ROOM', 0x90, 'LUR'), ('STORES', 0xB0, 'LU')]
FIXED = [2, 4]                                             # pillars and no walls
EXTRA = {5: [(16, 1, 1, 6), (23, 1, 1, 6), (16, 6, 3, 8)], 2: [(17, 9, 3, 6)]}   # column, row, way, blocks: the cupboard round a door, and a table
SAID = ['THIS WAY OUT', 'THANK YOU', 'THE WATCHMAN', 'ALL STILL']

def border(): return {(c, r) for c in range(W) for r in range(H) if c in (0, W-1) or r in (0, H-1)}
def line(c, r, way, n): return {(c + STEP[way][0]*i, r + STEP[way][1]*i) for i in range(n)}
def room(code, extra=()):
    s = border()
    for d in DOORS.values(): s -= set(d)
    for i, (c, r) in enumerate(PILLARS):
        way = code >> (2*i) & 3; s |= line(c, r, way, LONG[way])
    for e in extra: s |= line(*e)
    return s
def fits(s, c, r): return all((c+i, r+j) not in s for i in range(2) for j in range(3))      # the guest, on the safe side
def reach(s, start):
    seen, todo = {start}, [start]
    while todo:
        c, r = todo.pop()
        for dc, dr in STEP:
            n = (c+dc, r+dr)
            if n not in seen and 0 <= n[0] < W-1 and 0 <= n[1] < H-2 and fits(s, *n): seen.add(n); todo.append(n)
    return seen
CELLS = [(c, r) for r in (2, 8, 15) for c in (3, 11, 19, 26, 34)]
def good(code):
    got = reach(room(code), (19, 8))
    if not all(c in got for c in CELLS): return False
    shut = reach(room(code, EXTRA[5]), (3, 8))             # the workshop: everywhere but the cupboard
    return all((c in shut) == (c != (19, 2)) for c in CELLS)
def layouts():
    rnd, out = random.Random(1982), []
    while len(out) < 64:
        code = rnd.randrange(65536)
        if good(code) and all(sum((code ^ o) >> (2*i) & 3 != 0 for i in range(8)) >= 4 for o in out): out.append(code)   # at least four walls differ
    return out

GUEST = '''
..XX.... ..XX.... ..XX....
..XX.... ..XX.... ..XX....
.XXXX... .XXXX... .XXXX...
X.XX.X.. .XXXX... X.XXX...
X.XX.X.. .XXXX... X.XXX...
..XX.... ..XX.... ..XX....
..XX.... ..XX.... ..XXX...
.X..X... ..XX.... .X..X...
.X..X... ..XX.... X....X..
.XX.XX.. ..XXX... X....XX.
'''
ROBOT = '''
..XXXX.. ..XXXX.. ..XXXX..
.X.XX.X. .XX.XX.X .X.XX.X.
.XXXXXX. .XXXXXX. .XXXXXX.
...XX... ...XX... ...XX...
.XX..XX. .XX..XX. .X.XX.X.
X.XXXX.X X.XXXXX. XXX..XXX
X.XXXX.X X.XXXX.. ..XXXX..
..XXXX.. ..XXXX.. ..XXXX..
..X..X.. ..X..XX. ..X..X..
.XX..XX. .XX..... .XX..XX.
'''
WATCHMAN = '''
..XXX... ..XXX...
.XXXXX.. .XXXXX..
..XXX... ..XXX...
.XXXXX.. .XXXXX..
XXXXXXXX XXXXXXX.
XXXXX..X XXXXX.X.
XXXXX.XX XXXXX.XX
.XXXX.XX .XXXX.XX
.XXXX... .XXXX...
.XX.XX.. ..XXX...
'''
def frames(art):
    rows = [r.split() for r in art.strip().split('\n')]; assert len(rows) == 10
    return [[int(r[f].replace('X', '1').replace('.', '0'), 2) for r in rows] for f in range(len(rows[0]))]

def where(c):                                              # a block's column: which of the six bytes, and its bit
    h, b = divmod(c, 20)
    return (h*3, 1 << (4+b)) if b < 4 else (h*3+1, 1 << (11-b)) if b < 12 else (h*3+2, 1 << (b-12))

def main(path):
    out = ['; Made by tools/rooms.py. Do not edit.']
    def table(label, values):
        out.append(label)
        for i in range(0, len(values), 16): out.append('    .byte ' + ','.join(f'${v & 255:02X}' for v in values[i:i+16]))
    def page(n): out.append(f'    IF (* & $FF) + {n} > $100\n    align 256\n    ENDIF')
    table('ColOfs', [where(c)[0]*20 for c in range(W)]); table('ColBit', [where(c)[1] for c in range(W)])
    codes = layouts(); table('LayLo', [c & 255 for c in codes]); table('LayHi', [c >> 8 for c in codes])
    table('PilC', [c for c, _ in PILLARS]); table('PilR', [r for _, r in PILLARS])
    table('Ways', [sum(1 << 'UDLR'.index(d) for d in ways) for _, _, ways in ROOMS])
    table('Hue', [h for _, h, _ in ROOMS])
    first, ex = [], []
    for n in range(9): first.append(len(ex)//4); ex += [v for e in EXTRA.get(n, []) for v in e]
    table('ExFrom', first + [len(ex)//4])
    for k, name in enumerate(('ExC', 'ExR', 'ExW', 'ExN')): table(name, ex[k::4])
    table('Blank', [0]*72)
    for name, art in (('Guest', GUEST), ('Robot', ROBOT), ('Lamp', WATCHMAN)):
        for f, rows in enumerate(frames(art)): table(f'{name}{f}', rows[::-1]); table(f'{name}{f}z', [0]*72)
    words = [n for n, _, _ in ROOMS] + SAID
    for half, sign in (('WordLo', '<'), ('WordHi', '>')): out.append(half); out.append('    .byte ' + ','.join(f'{sign}W{j}' for j in range(len(words))))
    for i, text in enumerate(words):
        assert len(text) <= 12, text
        pic = ['.'.join(SMALL[c].split()[r] for c in text) for r in range(5)]
        pic = [('.'*((48-len(pic[0]))//2) + p).ljust(48, '.') for p in pic][::-1]
        page(30); out.append(f'W{i}    ; {text}')
        for col in range(6): out.append('    .byte ' + ','.join(f'${int(p[col*8:col*8+8].replace("#", "1").replace(".", "0"), 2):02X}' for p in pic))
    open(path, 'w').write('\n'.join(out)+'\n')
    print('64 rooms, every one walkable from any door.')
if __name__ == '__main__': main(sys.argv[1])
