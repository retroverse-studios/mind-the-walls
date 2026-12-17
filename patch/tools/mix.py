"""Write the 256 shuffled numbers that turn a place on the map into a room.

  python3 mix.py OUT.inc

The same seed always gives the same map. Change it for another building.
"""
import random, sys
SEED = 1980
n = list(range(256)); random.Random(SEED).shuffle(n)
with open(sys.argv[1], 'w') as f:
    for i in range(0, 256, 16): f.write('    .byte ' + ','.join(f'${v:02x}' for v in n[i:i+16]) + '\n')
