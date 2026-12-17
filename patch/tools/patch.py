"""Join the player's own 4K ROM and our 4K into an 8K (F8) cartridge.

  python3 patch.py THEIR.a26 rooms.bin OUT.bin [shut]

It changes five places in the original, nine bytes in all, and stops if any of
them is not what it expects. With `shut`, the doors behind you close as they
always did, and only two places change.
"""
import sys
rom = bytearray(open(sys.argv[1], 'rb').read()); ours = open(sys.argv[2], 'rb').read()
if len(rom) != 4096 or len(ours) != 4096: sys.exit('Both parts must be 4K.')
TO_OURS = bytes([0x8D, 0xF8, 0xFF])             # store to $FFF8: our bank from the next instruction
def change(at, old, new):
    old = bytes.fromhex(old); i = at - 0xF000
    if rom[i:i+len(old)] != old: sys.exit(f'This ROM is not the one expected: at ${at:04X} it has {rom[i:i+len(old)].hex(" ")}.')
    rom[i:i+len(new)] = new
change(0xF8EF, 'a5 e4 29 03', TO_OURS)          # where it picks the next room's walls
change(0xF2D5, 'c6 da 4c', TO_OURS)             # where a life is lost
# The original shuts the door you came in by, and both side doors if you came from the side.
if 'shut' not in sys.argv[4:]:
    change(0xF8D4, '20 86', b'\x00')                # leave the sides open
    change(0xF837, 'ff 85', b'\x07')                # the top
    change(0xF135, 'ff 85', b'\x07')                # the bottom
open(sys.argv[3], 'wb').write(ours + bytes(rom))
print('Made', sys.argv[3])
