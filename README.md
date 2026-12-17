# Mind the Walls

An open-world game for the **Atari 2600**, inspired by *Berzerk* (Atari, 1982): a maze of rooms, robots that shoot, walls that kill, and something smiling that comes for you if you stay too long.

*Dot & Dash* came first: its prototype became the arcade game, and an open world grew out of it. That raised the question of which popular old cartridges could seed an open world too. *Berzerk* was picked because it was a real arcade game before it was a cartridge.

There are two things here, and they are separate:

- **Mind the Walls** is the open world, a game of our own, with its own pictures, sounds and story. It needs no ROM.
- **Robots: a Berzerk hack** is where it started: a page that patches your own *Berzerk* ROM.

**[The page](https://mind-the-walls.retroverse.studio/)** is about the open world, and **[the hack's page](https://mind-the-walls.retroverse.studio/patcher.html)** adds our part to your own ROM, to play there or save.

**Status, 2026-12-17:** the first day. The patch has three things working: rooms that stay where they are, a title screen with a menu, and a second player who is the chaser. The open world has a first test cartridge, [nine rooms](nine-rooms/README.md) and no story, to find out if the idea is any fun.

![On the original, going out and back gives another room. Patched, it gives the same one](docs/img/rooms-that-stay.png)

In the 2600 *Berzerk* every door leads to a room picked at random, and the one you left is gone. The patch gives each room a place on a map. The open world asks who has been moving the walls.

| File | What |
| --- | --- |
| [`docs/ideas.md`](docs/ideas.md) | The open world so far: the rule, the story, the places, and what is open. **Gives away the story** |
| [`docs/input-merged-concept.md`](docs/input-merged-concept.md) | The concept Michael brought, and what was kept and questioned. **Gives away the story** |
| [`docs/the-original.md`](docs/the-original.md) | What the 1982 cartridge does, who owns it, and what others have made from it |
| [`patch/README.md`](patch/README.md) | The patch: how to build it, how it works, what has been checked, and what will not fit |
| [`nine-rooms/README.md`](nine-rooms/README.md) | The first test of the open world: how to play it, and what to look for |
| [`site/`](site/) | The web page and the patcher. `patch/page/` is what the patcher is built from |
| [`JOURNAL.md`](JOURNAL.md) | What was asked, suggested, turned down and decided, session by session |
| [`AI-USE.md`](AI-USE.md) | Which parts generative AI models made, and what Michael did |

There is no *Berzerk* ROM here, and no patched one. Atari owns the game. This project is not connected with Atari.

It follows [*Dot & Dash*](https://dot-and-dash.retroverse.studio/), which has an arcade game and an open-world game, and *Twenty-Seven Fields*, which does the same for *Combat*.

## Others who have worked on *Berzerk*

Mike Mika gave the 2600 game its voices in 2002, and Dennis Debro and John Payson gave its robots diagonal shots in 2006. Atari now sells a [*Berzerk Enhanced Edition*](https://atari.com/products/berzerk-enhanced-edition) with both. If you want those today, that is the cartridge to buy. This patch changes the rooms instead. Diagonal shots may come later as an option, in our own code. The voices are the arcade game's own recordings, so they stay out.

The open-world game is planned to speak too, with voices recorded for it and lines of its own. Its robots have been waiting a long time to say something, and it is not "Intruder alert".

I looked for an earlier version with rooms that stay put and did not find one. If you made one, or know who did, please [tell me](https://github.com/retroverse-studios/mind-the-walls/issues) and I will credit it here. [`docs/the-original.md`](docs/the-original.md) says what was checked.

## Who made this, and how

I have followed the Atari 2600 scene for years and I am not an expert on this machine. The people who made *Berzerk*, took it apart and wrote down how it works are.

The documents, code and web pages here were written by generative AI models under my direction. I brought the idea and I choose what the game is. [`AI-USE.md`](AI-USE.md) has the details.
