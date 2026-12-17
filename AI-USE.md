# How AI is used to make Mind the Walls

Some people in the Atari 2600 scene would rather not play or support games made with AI. This page is here so they can decide with the facts in front of them. It will be updated as the work goes on.

## What generative AI models did

- **Design documents.** Wrote every document in this folder, and proposed many of the ideas in them, including the name and the three stories the concept is built from.
- **Research.** Read the published disassembly of *Berzerk* and a copy of its manual, and searched for who owns the game and what others have made from it.
- **Code.** Wrote all of the patch in [`patch/`](patch/): the 6507 assembly, the Python that joins the parts, and the test scripts.
- **Tests.** Ran the original and the patched game in an emulator with no window, and fixed the faults that showed up.

There is no art, sound, manual or web page yet.

## What I did

I had the idea of treating *Berzerk* as I had treated *Combat*: the real cartridge, patched, as the arcade game, and an open world of our own beside it. I chose the name from a list. Offered three stories, I asked for all three in one and brought a version of how they fit together, which is in [`docs/input-merged-concept.md`](docs/input-merged-concept.md). I asked for the patch to have rooms, a menu and a second player, each as a choice. [`JOURNAL.md`](JOURNAL.md) records it as it happened.

## What AI did not make

*Berzerk* itself: the arcade game by Alan McNeil at Stern Electronics, and the Atari 2600 game by Dan Hitchens. The commented disassembly by Dennis Debro. No code, art or text from any of them is in this repo. The patch names places in *Berzerk*'s memory that the disassembly describes, and checks for a few of the original's bytes before it changes them.

The tools: the [dasm](https://dasm-assembler.github.io/) assembler, the [Stella](https://stella-emu.github.io/) emulator, and [6502.ts](https://github.com/6502ts/6502.ts) by Christian Speckner.

## How the work is checked

I check the work by playing it. I play every game in Stella, in the browser, and from a Harmony cartridge on a real Atari 2600, early in the build and again when it is finished. I also have an UnoCart and a Wi-Fi cartridge and plan to test on those next. The first test build of the patch is new today, and what I find when I play it will go in [`JOURNAL.md`](JOURNAL.md). I do not review the code line by line; the automated checks do that job.

The automated checks walk round the map and back on both the original and the patched game, play two minutes of each of the twelve games with the stick pushed about at random, and count the TV lines of every frame. [`patch/README.md`](patch/README.md) lists them.

Mistakes may remain. If you find one, please [open an issue](https://github.com/retroverse-studios/mind-the-walls/issues) or send a pull request.

## The project history

The folder has been under git since the first day. Commits a model helped with carry a co-author line. Treat the whole project as made with AI help.

More of this kind of work is at [2600.retroverse.studio](https://2600.retroverse.studio/) and [worlds.retroverse.studio](https://worlds.retroverse.studio/), and the way of working is the subject of the book [*Design the Game, Direct the AI*](https://michael-borck.github.io/design-the-game-direct-ai/).
