"""Write the 256 shuffled numbers that turn a place on the map into a room.

  python3 mix.py BUILDING OUT.inc

The same building number always gives the same map. page/patcher.js does the
same sums, and tools/test-page.mjs checks that the two agree.
"""
import sys

def mix(building):
    n, x = list(range(256)), building & 0xFFFFFFFF
    for i in range(255, 0, -1):
        x = (x * 1664525 + 1013904223) & 0xFFFFFFFF
        j = (x >> 16) % (i + 1)
        n[i], n[j] = n[j], n[i]
    return n

def plan(m, across, down):                       # the sum in src/rooms.asm
    return (m[m[(m[across & 255] + down) & 255]] >> 3) & 3

if __name__ == '__main__':
    n = mix(int(sys.argv[1]))
    with open(sys.argv[2], 'w') as f:
        for i in range(0, 256, 16): f.write('    .byte ' + ','.join(f'${v:02x}' for v in n[i:i+16]) + '\n')
