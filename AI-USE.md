# How AI is used to make Mind the Walls

Some people in the Atari 2600 scene would rather not play or support games made with AI. This page is here so they can decide with the facts in front of them. It will be updated as the work goes on.

## What generative AI models did

- **Design documents.** Wrote every document in this folder, and proposed many of the ideas in them, including the name and the three stories the concept is built from.
- **Research.** Read the published disassembly of *Berzerk* and a copy of its manual, and searched for who owns the game and what others have made from it.
- **Code.** Wrote all of the patch in [`patch/`](patch/): the 6507 assembly, the Python that joins the parts, and the test scripts. Wrote all of the nine-room test cartridge in [`nine-rooms/`](nine-rooms/), with its rules, figures and sounds.
- **Web pages.** Wrote the words and code of [the page](https://mind-the-walls.retroverse.studio/) and the patcher.
- **Pictures.** Drew the building, the robots and the lit room on the page, and the runner, robots and lettering on the patch's title screen, as code. The pictures of the game are taken from the original and patched cartridges running in an emulator. The moving one is played by a script.
- **Tests.** Ran the original and the patched game in an emulator with no window, and fixed the faults that showed up.

The sounds are a click in the title's menu, and the hum, steps and notes in the nine-room test. There is no voice, manual or art for the open-world game yet.

## What I did

I had the idea of treating *Berzerk* as I had treated *Combat*: the real cartridge, patched, as the arcade game, and an open world of our own beside it. I chose the name from a list. Offered three stories, I asked for all three in one and brought a version of how they fit together, which is in [`docs/input-merged-concept.md`](docs/input-merged-concept.md). I asked for the patch to have rooms, a menu and a second player, each as a choice. I asked whether the story could have two endings instead of one, and agreed the plan for three that came of it. I asked for the web page and the patcher, and for a title screen with a runner and robots chasing each other, in a gradient or one colour. [`JOURNAL.md`](JOURNAL.md) records it as it happened.

## The song

*Every Room I Leave*, the song on the game's page, is not in the cartridge. Generative AI models wrote its words, from the landing page, and made its music and singing. Michael Borck picked it by ear from three takes. [How the song was made](https://third-voice.retroverse.studio/making-of.html) is told in the Third Voice project, which keeps a song for each game.

## What AI did not make

*Berzerk* itself: the arcade game by Alan McNeil at Stern Electronics, and the Atari 2600 game by Dan Hitchens. The commented disassembly by Dennis Debro. No code, art or text from any of them is in this repo. The patch names places in *Berzerk*'s memory that the disassembly describes, and checks for a few of the original's bytes before it changes them.

The tools: the [dasm](https://dasm-assembler.github.io/) assembler, the [Stella](https://stella-emu.github.io/) emulator, and [6502.ts](https://github.com/6502ts/6502.ts) by Christian Speckner, which is also the emulator inside the patcher page. The licences of the packages it uses are at the foot of that page. The lettering on the page is Josefin Sans and Mulish, from Google Fonts.

## How the work is checked

I check the work by playing it. I play every game in Stella, in the browser, and from a Harmony cartridge on a real Atari 2600, early in the build and again when it is finished. I also have an UnoCart and a Wi-Fi cartridge and plan to test on those next. The first test build of the patch is new today, and what I find when I play it will go in [`JOURNAL.md`](JOURNAL.md). I do not review the code line by line; the automated checks do that job.

The automated checks walk round the map and back on both the original and the patched game, play two minutes of each of the twelve games with the stick pushed about at random, start every game from the title at ten different moments, put a second player on the other joystick in every game, and count the TV lines of every frame. They also check that the patcher page makes exactly the same file as the build does, and that it holds nothing of the original. [`patch/README.md`](patch/README.md) lists them. Another script plays the nine-room test: it walks through every door, sits with the robots, is caught, and gets into the closed room.

Mistakes may remain. If you find one, please [open an issue](https://github.com/retroverse-studios/mind-the-walls/issues) or send a pull request.

## The project history

The folder has been under git since the first day. Commits a model helped with carry a co-author line. Treat the whole project as made with AI help.

More of this kind of work is at [2600.retroverse.studio](https://2600.retroverse.studio/) and [worlds.retroverse.studio](https://worlds.retroverse.studio/), and the way of working is the subject of the book [*Design the Game, Direct the AI*](https://michael-borck.github.io/design-the-game-direct-ai/).
