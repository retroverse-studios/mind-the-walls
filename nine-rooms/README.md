# Nine rooms

A small test cartridge for the open-world half, made before there is a spec, to answer questions that only playing can answer. Nine rooms, three by three. The idea is inspired by *Berzerk*. The code, pictures and sounds are our own, so there is no ROM to bring.

![The kitchen before and after it was rebuilt, the walls getting hot, the watchman breaking into the cupboard, a room that holds still, and the room that never moved](../docs/img/nine-rooms.png)

## Play

```
make run     play it in Stella
make check   have a script play it, with no window
```

You need `dasm`, Python 3 and Stella, and Node for the check.

| Control | In Stella |
| --- | --- |
| Walk | Arrow keys |
| Start again (RESET) | F2 (Fn+F2 on a Mac laptop) |

There is no title, no gun and no way to die. You start in the lobby.

- **A room you leave is rebuilt.** Go back and the walls are somewhere else. You see them go up.
- **To make a room hold still**, stand quietly beside its robot. It stops to look at you. After about five seconds it puts its tools down, the light comes on, and that room never changes again.
- **The walls notice when you stay.** They warm up while you stand still, and cool while you walk. Bumping into one warms it too. In a room that holds still they leave you alone.
- **When they are hot, the watchman comes.** You hear him first. He comes in the way you did and walks straight at you, through walls, and leaves gaps in them. If he reaches you, he walks you out to the lobby. Leave the room and he is gone.
- **One room has no open way in.** It is above the workshop, and its door is inside a cupboard.
- **The yellow marks** under the picture are the rooms that hold still, laid out as they are in the building. The one that blinks is where you are.

```
PANTRY ------- LINEN ROOM     (the room that
   |               |            never moved)
   |               |                |
KITCHEN ------ THE LOBBY ------ WORKSHOP
   |               |                |
BOILERS ------ POST ROOM ------- STORES
```

## What to look for

1. Is it interesting to stand still while the walls warm up?
2. Is leading the watchman through a wall fun, or fiddly?
3. Does a room that holds still feel like a prize?
4. Can you tell that a room has changed, or does it only feel lost?

The numbers to change are at the top of `src/nine.asm`: how fast you walk, how fast he does, how quickly the walls warm, and how long a robot takes to stop.

## What the script found

- **The watchman was too fast.** At the first speed, a script that plans several seconds ahead could not once get him to open the cupboard and then get round him. Slowed by about a quarter, it did so in eight rooms out of eight, usually in about twenty seconds, and was caught twice. That is the speed he has now. He walks at a little under half your pace.
- **The cupboard could be shut for good.** You could win over the robot in it through the wall. The room then held still, so the watchman never came to break in. That robot is now out of earshot.
- **The six open rooms can all be made to hold still** in about a minute, by a script that knows where to go. That may be too easy.

## What has been checked

By `tools/check.mjs`, in an emulator with no window:

- Every door, on foot, and each leads to the right room.
- A room changed on every one of forty visits, and did not once it held still.
- Sitting with a robot, standing about until the watchman comes, being walked out, and the cupboard.
- Ten minutes of a guest who goes anywhere at random, and is never found inside a wall.
- Every frame is 262 lines.

`tools/rooms.py` makes the rooms. Each has eight pillars, and each pillar has one wall going up, down, left or right, which is how the arcade *Berzerk* made its rooms. It keeps 64 arrangements, and checks that a guest can walk from any door to every part of each.

## What it does not have

A story, voices, a title, anything to carry, or more than one kind of robot. Gaps the watchman makes are mended when you leave, apart from the cupboard, because there is no memory yet to keep them.

It is an 8K cartridge with 128 bytes of extra memory (F8SC), which holds the walls. That is how he can break them. One 4K half is full, and the other is empty.
