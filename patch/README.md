# The arcade half: a patch for your own *Berzerk*

Changes the 1982 Atari 2600 *Berzerk* so that rooms stay where they are. You supply your own ROM. This folder holds only our part: no ROM is in it, and the finished cartridge file is never put in git.

**Status, 2026-12-17:** a test build with three things in it: the rooms, a title screen with a menu, and a second player. The easiest way to try it is [the patcher page](https://mind-the-walls.retroverse.studio/patcher.html), which does the work in your browser.

![On the original, going out and back gives another room. Patched, it gives the same one](../docs/img/rooms-that-stay.png)

## What it changes

| | The original | Patched |
| --- | --- | --- |
| Go out and come back | Another room, picked at random | The same walls, and the robots start in the same places |
| The door behind you | Shut. If you came in from the side, both sides are shut | Open, or shut as it was: your choice |
| Lose a life | Another room | You wake in the same room |
| Switch on | Straight into game 1 | A title screen, with the twelve games in words. Or as it was: your choice |
| SELECT | The next game, by number | Back to the title. On the title, the next game |
| The other joystick | Does nothing | Push it and you are the chaser. Or nothing, as it was: your choice |
| Robots you shot | | Back again when you return. See "What will not fit" |

The map is 256 rooms across and 256 down, and is the same every time you play. There are 9,999 of them to choose from, each with a number, and the patcher page draws the one you choose. Walk off one edge and you come back on the other.

## Build and play

Put your own 4K ROM at `rom/berzerk.a26`. You need `dasm`, Python 3 and Stella, and Node for the tests.

```
make        build/rooms-8k.bin
make run    play it in Stella
make page   the patcher page, into ../site/patcher.html
make test   the checks below
```

`make -B BUILDING=1982` builds another map, and `make -B DOORS=shut` leaves the doors as they were. `WORD=WALLS LOOK=Blue HOW=solid` changes the title, and `WORD=none` leaves it out. `SECOND=no` turns the second player off. The colours are in `tools/looks.json`.

| In Stella | Key |
| --- | --- |
| Move and fire | Arrow keys and Space |
| Choose a game on the title | Left and right, then Space |
| The second player | Y up, G left, H down, J right |
| Start (RESET) | F2 (Fn+F2 on a Mac laptop) |
| Back to the title (SELECT) | F1 (Fn+F1 on a Mac laptop) |

On the title, a weak chaser is one you can shoot, and it comes back. Nothing stops a tough one. Game 12 is the quiet one, with robots that do not shoot and no chaser: a good way to look round.

## How it works

- **Eighteen bytes of the original change**, in eight places. The rest of its 4K is as it was.
- **Our part is a second 4K bank**, so the cartridge is 8K, the plainest kind (F8). The program part of it is full. About 120 bytes are free after the pictures.
- **Where a room was picked at random**, the program now steps into our bank, works out the room from its place on the map, and steps back.
- **The place on the map** is two bytes, one across and one down. The console has 128 bytes of memory and the original uses nearly all of them, but no instruction in it touches these two.
- **The doors** are one byte each.
- **The title** takes over at switch-on, and whenever SELECT is pressed in a game. To start, it sets the game's number and jumps to the place where the original's own RESET clears its memory. The word, the runner, the robots and the letters are ours ([`src/title.asm`](src/title.asm), [`tools/title.py`](tools/title.py)).

## The second player

Push the other joystick, in any game, and the chaser is yours ([`src/chaser.asm`](src/chaser.asm)).

- **It comes in three to six seconds**, at the door the walker used, and not twelve as in the original. In the next room it comes back without another push.
- **It goes through walls.** While there are robots it is a little slower than the walker, and when they are gone it is a little faster. The computer's own chaser is far slower until the robots are gone.
- **Let go for five seconds** and the computer takes over. In games 1, 4, 7 and 12, which have no chaser of their own, it leaves.
- **Where the chaser can be shot**, so can you. You are out for four to six seconds.
- **With seven robots in the room it cannot come** until one is shot, because the original keeps the chaser and the last robot in the same memory. That was 30 rooms in 150 on one walk.

It takes three bytes of the original, at the place where it asks if the game has a chaser. No new memory was needed. The original counts to 3 in one byte before the chaser comes and then leaves it alone, so from 4 up that byte counts how long since the second player let go.

## What has been checked

In the 6502.ts emulator, with no window:

- **Walks that end where they began**, ten of them, from two rooms long to eight. The original gave the same room 0 times, the patched one 10. The walker is moved to each door by hand, so this tests the rooms and not the fighting.
- All four wall plans turn up over 60 rooms.
- After losing a life you are in the same room.
- **Two minutes of each of the twelve games**, with the stick and button pushed at random. The place on the map changed only when a room did. Every frame was 262 lines.
- Stella reads the file as F8.
- **The title** kept to 262 lines for 3,000 frames. Each of the twelve games was started from it at ten different moments, and the right game began every time. SELECT came back to the title at the same game, every time. Going in or out, one frame may be a single line out.
- **The second player.** With nobody on the other joystick, all twelve games match the build without it, picture for picture, for 40 seconds each. With somebody there: one push brings the chaser in every game, it reaches all four edges and stops, it can catch the walker and be shot, and the computer takes it back. With both joysticks pushed at random for a minute and a half of each game, every frame was 262 lines.
- **The patcher page** makes the same file as `make`, byte for byte, for five sets of choices. It turns away files that are not the right ROM. The map it draws matched the cartridge in 25 of 25 rooms. No eight bytes in a row of the original are in our part, and the original is not in the page.

## Can it have all three?

The plan is for rooms, a title with a menu, and a second player, each a choice. All three are done. The rest is from reading the program.

| Part | Looks possible? | Why |
| --- | --- | --- |
| **Rooms that stay** | Done, as a test | |
| **Title and menu** | Done, as a test | *Berzerk*'s twelve games are three choices: do robots shoot, is the chaser away, shootable or unstoppable, and how often you earn a life. The menu says them in words |
| **Second player as the chaser** | Done, as a test | See above |
| **Diagonal shots** | Not looked at closely | The original holds unused values for them, and others have made it work. It would be our own code, off unless chosen |
| **A map** | Partly | It could show the rooms around you, since they can be worked out. It could not show where you have been |

## What will not fit

**Rooms that stay cleared.** The cartridge would have to remember which rooms you emptied, and the console has no memory left. The usual cure is a cartridge with 128 more bytes, but that kind puts its memory at the first 256 addresses of the program, where *Berzerk* already has its own instructions. That would be a rewrite. It is also the main idea of the open-world half, so it belongs there.

## Not decided

- Whether the map has a way out to find. The original has no end.
- What the title says. It is *ROBOTS* unless you change it. It is not *Berzerk*, which is Atari's name.

## Thanks

Dennis Debro's commented disassembly of *Berzerk* (2004) is where the memory map comes from, and what each part of the program does. *Berzerk* on the 2600 is by Dan Hitchens, and the arcade game is by Alan McNeil.
