# What the original does

Notes on the 1982 Atari 2600 *Berzerk*, for both halves of this project. Three kinds of source, kept apart.

## Found by running it

On one ROM (4K, MD5 `136f75c4dd02c29283752b7e5799f978`), in an emulator with no window.

- There are **four wall plans**. Each new room is one of them, and never the same one twice running.
- **Nothing is remembered.** Ten walks that ended where they began gave a different room ten times. Losing a life also brings a new room.
- **The door you came in by is shut.** Come in from the side and both side doors are shut, so the only ways on are up and down. Come in from the top or bottom and only that door is shut.
- No instruction touches two bytes of the console's memory, `$FA` and `$FB`. No instruction names the two addresses that switch banks in an 8K cartridge.

## From Dennis Debro's commented disassembly (2004)

- Programmed by Dan Hitchens.
- Up to eight robots in a room.
- A new room is picked from a random number in one short run of instructions. That is where the patch goes in.
- The chaser borrows the memory of one robot, and shares the player's picture on alternate frames.
- The cartridge is full. All 4K is used, apart from a few bytes at the end.

## Read elsewhere

- **The manual** ([AtariAge's copy](https://www.atariage.com/2600/manuals_old/berzerk.html)): you are the last of a small party from Earth, stranded on the planet Mazeon, whose robots are the Automazeons. Evil Otto is the mind behind them. Every way out leads to another maze, and no end is given. Robots are 50 points each, with 10 more for each one if you clear the room. Twelve games, which differ in three things: whether robots shoot, whether Evil Otto is absent, shootable or unstoppable, and how often you earn a life.
- **The arcade game** (Alan McNeil, Stern, 1980) makes its rooms from their position on a map ([Wikipedia](https://en.wikipedia.org/wiki/Berzerk_(video_game))). The 2600 version does not. The patch brings the idea back with rooms of its own choosing; it does not copy the arcade game's map.
- **Who owns it.** Atari bought *Berzerk* and *Frenzy* from Stern in March 2023 ([Atari](https://atari.com/blogs/newsroom/atari-announces-acquisition-of-berzerk-and-frenzy-ip)), and has since sold new versions. So there is no ROM here, and not their name on ours.

## What others have done, so as not to repeat it

- ***Berzerk: Voice Enhanced*** by Mike Mika (2002) added the arcade game's speech.
- ***Berzerk Enhanced Edition***, [sold by Atari](https://atari.com/products/berzerk-enhanced-edition) for the 2600, has robot voices, diagonal shots and new graphics. Dennis Debro is named in forum posts as having worked on it; his page could not be read to confirm that.
- There are dozens of fan versions with new pictures, and at least one AtariAge thread about new mazes. The threads could not be opened from here. **Read them before publishing anything**, above all for rooms that stay put or two players at once.
