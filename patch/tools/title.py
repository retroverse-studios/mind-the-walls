"""Make the pictures and words for the title screen.

  python3 title.py WORD LOOK blend|solid OUT.inc

The word is up to six letters, shown as big blocks. LOOK is a name from
looks.json. The small words are twelve letters wide at most.
"""
import json, os, sys

BIG = '''
.###. ####. .#### ####. ##### ##### .#### #...# ### ...## #...# #.... #...# #...# .###. ####. .###. ####. .#### ##### #...# #...# #...# #...# #...# #####
#...# #...# #.... #...# #.... #.... #.... #...# .#. ....# #..#. #.... ##.## ##..# #...# #...# #...# #...# #.... ..#.. #...# #...# #...# .#.#. .#.#. ...#.
##### ####. #.... #...# ####. ####. #..## ##### .#. ....# ###.. #.... #.#.# #.#.# #...# ####. #...# ####. .###. ..#.. #...# #...# #.#.# ..#.. ..#.. ..#..
#...# #...# #.... #...# #.... #.... #...# #...# .#. #...# #..#. #.... #...# #..## #...# #.... #..#. #..#. ....# ..#.. #...# .#.#. ##.## .#.#. ..#.. .#...
#...# ####. .#### ####. ##### #.... .###. #...# ### .###. #...# ##### #...# #...# .###. #.... .##.# #...# ####. ..#.. .###. ..#.. #...# #...# ..#.. #####
'''.strip().split('\n')
FONT = {chr(65+i): [row.split()[i] for row in BIG] for i in range(26)}

# Our own runner and robots, two TV lines to a row, facing right.
RUNNER = '''
...XX... ...XX... ...XX... ...XX...
...XXX.. ...XXX.. ...XXX.. ...XXX..
...XX... ...XX... ...XX... ...XX...
..XX.... ..XX.... ..XX.... ..XX....
.XXXX... .XXX.... .XXXX... .XXX....
X.XXXXXX .XXXXXXX X.XXXXXX .XXXXXXX
X.XX..X. X.XX..X. X.XX..X. .XXX..X.
..XX.... ..XX.... ..XX.... ..XX....
..XXX... ..XXX... ..XXX... ..XX....
.XX.XX.. ..X.XX.. .XX.XX.. ..XXX...
.X...XX. ..XX.X.. .X...XX. .XX.X...
XX....X. ...XX.X. XX....X. XX..X...
X.....XX ...X.... X.....XX ....XX..
'''
ROBOT = '''
...X.... ...X....
...X.... ...X....
.XXXXXX. .XXXXXX.
XXXX...X XXXX...X
XXXX...X XXXX...X
.XXXXXX. .XXXXXX.
...XX... ...XX...
.XXXXXX. .XXXXXX.
X.XXXX.X X.XXXX.X
X.XXXX.X XXXXXXXX
X.XXXX.X ..XXXX..
..X..X.. ..X..X..
..X..X.. .XX...X.
.XX.XX.. .....XX.
'''
def frames(art):
    rows = [r.split() for r in art.strip().split('\n')]
    return [[r[f] for r in rows] for f in range(len(rows[0]))]

# the runner's colours and a robot's, a row at a time from the top
SKIN, SHIRT, BELT, LEGS, BOOTS = 0x3C, 0xD8, 0x2A, 0x96, 0x0A
RUNNER_COLOURS = [0x24] + [SKIN]*3 + [SHIRT]*4 + [BELT] + [LEGS]*3 + [BOOTS]
ROBOT_COLOURS = [0x46, 0x0A, 0x1A, 0x1C, 0x1C, 0x18, 0x06, 0x1C, 0x1A, 0x1A, 0x18, 0x08, 0x08, 0x0A]
HIGH = 32                                       # TV lines in the corridor

SMALL = {c: g for c, g in zip('ABCDEFGHIJKLMNOPQRSTUVWXYZ', [
 '.#. #.# ### #.# #.#', '##. #.# ##. #.# ##.', '### #.. #.. #.. ###', '##. #.# #.# #.# ##.', '### #.. ##. #.. ###', '### #.. ##. #.. #..',
 '### #.. #.# #.# ###', '#.# #.# ### #.# #.#', '### .#. .#. .#. ###', '..# ..# ..# #.# ###', '#.# #.# ##. #.# #.#', '#.. #.. #.. #.. ###',
 '#.# ### ### #.# #.#', '##. #.# #.# #.# #.#', '### #.# #.# #.# ###', '### #.# ### #.. #..', '### #.# #.# ### ..#', '### #.# ##. #.# #.#',
 '### #.. ### ..# ###', '### .#. .#. .#. .#.', '#.# #.# #.# #.# ###', '#.# #.# #.# #.# .#.', '#.# #.# ### ### #.#', '#.# #.# .#. #.# #.#', '#.# #.# .#. .#. .#.', '### ..# .#. #.. ###'])}
SMALL |= {c: g for c, g in zip('0123456789 <>', ['### #.# #.# #.# ###', '.#. ##. .#. .#. ###', '### ..# ### #.. ###', '### ..# ### ..# ###', '#.# #.# ### ..# ..#',
 '### #.. ### ..# ###', '### #.. ### #.# ###', '### ..# ..# ..# ..#', '### #.# ### #.# ###', '### #.# ### ..# ###', '... ... ... ... ...', '..# .#. #.. .#. ..#', '#.. .#. ..# .#. #..'])}

# What each of the twelve games is: do robots shoot, the chaser, and when a life is earned.
SHOOT = ['ROBOTS SHOOT', 'NO SHOOTING']
CHASER = ['NO CHASER', 'WEAK CHASER', 'TOUGH CHASER']
LIFE = ['LIFE AT 1000', 'LIFE AT 2000', 'NO NEW LIVES']
GAMES = [(0, c, l) for l in range(3) for c in range(3)] + [(1, 2, 0), (1, 1, 0), (1, 0, 0)]

def blocks(word):
    rows = ['.'.join(FONT[c][r] for c in word) for r in range(5)]
    left = (40-len(rows[0]))//2
    if left < 0: sys.exit(f'{word} is {len(rows[0])} blocks wide and 40 fit.')
    return [('.'*left + r).ljust(40, '.') for r in rows]

def main(word, look, how, path):
    out = ['; Made by tools/title.py. Do not edit.']
    def table(label, values):
        out.append(label)
        for i in range(0, len(values), 16): out.append('    .byte ' + ','.join(f'${v:02X}' for v in values[i:i+16]))
    def page(n): out.append(f'    IF (* & $FF) + {n} > $100\n    align 256\n    ENDIF')   # keep n bytes in one page
    def lines(values): return [v for v in values[::-1] for _ in (0, 1)]                  # rows from the top, to lines from the bottom
    for half in (0, 20):
        for name in ('PF0', 'PF1', 'PF2'):
            v = []
            for r in blocks(word)[::-1]:
                h = r[half:half+20]
                if name == 'PF0': b = sum((h[i] == '#') << (4+i) for i in range(4))
                elif name == 'PF1': b = sum((h[4+i] == '#') << (7-i) for i in range(8))
                else: b = sum((h[12+i] == '#') << i for i in range(8))
                v += [b]*8                              # eight TV lines to a block
            page(40); table(f'{name}{"LR"[half//20]}', v)
    looks = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'looks.json')))[look]
    page(40); table('NameCol', [c for c in (looks['blend'] if how == 'blend' else [looks['solid']]*10) for _ in range(4)])
    # figures stand on the floor of the corridor, one line up
    def stand(v): return ([0] + v + [0]*HIGH)[:HIGH]
    for name, art in (('Run', RUNNER), ('Bot', ROBOT)):
        for f, rows in enumerate(frames(art)):
            page(HIGH); table(f'{name}{f}', stand(lines([int(r.replace('X', '1').replace('.', '0'), 2) for r in rows])))
    page(HIGH); table('Nothing', [0]*HIGH)
    page(HIGH); table('RunCol', stand(lines(RUNNER_COLOURS)))
    page(HIGH); table('BotCol', stand(lines(ROBOT_COLOURS)))
    page(HIGH); table('HitCol', [0x0E]*HIGH)
    page(HIGH); table('ShotRow', [2 if y in (15, 16) else 0 for y in range(HIGH)])
    words = [f'< GAME {n} >' for n in range(1, 13)] + SHOOT + CHASER + LIFE + ['FIRE STARTS']
    for label, n, names in (('ShootWord', 0, SHOOT), ('ChaserWord', 1, CHASER), ('LifeWord', 2, LIFE)):
        table(label, [words.index(names[g[n]]) for g in GAMES])
    out.append(f'HINT = {len(words)-1}')
    for half, sign in (('WordLo', '<'), ('WordHi', '>')):
        out.append(half)
        for i in range(0, len(words), 12): out.append('    .byte ' + ','.join(f'#{sign}W{j}' for j in range(i, min(i+12, len(words)))))
    for i, text in enumerate(words):
        assert len(text) <= 12, text
        pic = ['.'.join(SMALL[c].split()[r] for c in text) for r in range(5)]
        pic = [('.'*((48-len(pic[0]))//2) + p).ljust(48, '.') for p in pic][::-1]
        page(30); out.append(f'W{i}    ; {text}')
        for col in range(6): out.append('    .byte ' + ','.join(f'${int(p[col*8:col*8+8].replace("#", "1").replace(".", "0"), 2):02X}' for p in pic))
    open(path, 'w').write('\n'.join(out)+'\n')

if __name__ == '__main__': main(sys.argv[1].upper(), *sys.argv[2:])
