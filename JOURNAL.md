# Journal

What was asked, what came back, what was turned down and why, in the order it happened. Newest at the bottom. Michael's words are shortened and tidied; where they are in quotation marks, only spelling and slips are changed. "The model" is the generative AI model in the session. This is the raw material for a `MAKING-OF.md` later.

The full record of each session is kept on Michael's machine in `journal-raw/`, which is not in git.

**Spoilers.** It gives away the story.

## 2026-12-17, session 1: whose walls are they?

### Before the session

Michael had the idea of treating *Berzerk* like *Combat* while the first *Twenty-Seven Fields* test cartridge was being made. A note was written then for another session to start from. It listed four odd rules of the game that could be taken as the truth about a place, and marked its own facts as unchecked.

### 1. Names, a folder, and ideas for a world

**Asked.** To read that note and start as *Twenty-Seven Fields* did: find some names, make a folder under git, keep a journal, push to GitHub. "Use the real ROM as the arcade version", brainstorm stories for the open world, and look in his book for open-world ideas, since it already mentions this one.

**Checked first.**

- *Atari owns it.* Bought from Stern in March 2023, and sold again since.
- *Speech and diagonal shots are taken.* Atari's own *Enhanced Edition* for the 2600 has both.
- *The size.* 4K, and full, as the note said.
- *How rooms are made.* One of four wall plans, at random. The arcade game worked its rooms out from their place on a map. The 2600 version forgets.

**What the book gave.** An arena opens with doors, a reason to win that lies outside the fight, and a rival with a life of its own. *Berzerk* has the doors. The book says so too, and calls it "an arena repeated". So the work is in the second one.

**The idea that came from putting the two together.** The original forgets a room as soon as you leave it, and gives only points for clearing one. If the robots are who rebuild the rooms, then clearing a room makes it hold still. The fight buys you a place that will still be there.

**Names.** *Hold Still* and *House Rules* were dropped, as other games have them. Offered: *Mind the Walls*, *First Guest*, *The Moving Rooms*.

**Offered for the story.** The hosts, who are getting a room ready for a guest and have never met one. The night watchman, who is trying to walk you out. The last shift, which nobody told to stop.

**Offered for the patch.** Rooms that stay put, a title and menu, or a second player as the chaser.

### 2. All of it

**Decided by Michael.**

- The name is *Mind the Walls*.
- All three stories in one. He brought a version that joins them: the robots are the staff, the walls give the orders, the watchman is the one who remembers, and at the end you can leave or sit down and take the shift. It is kept in full in `docs/input-merged-concept.md`.
- All three parts of the patch, as options, with the second player joining when someone picks up the other joystick. He asked whether that is possible, or whether the rooms would need "a basic rewrite".

**Came back.** `docs/ideas.md`, built on his version, and a test of the rooms.

**Questioned by the model, for Michael to settle.**

- His version has something sealed in the walls as well as a building waiting for a guest. The model thinks that is two secrets, and proposes one: the walls are what is awake, and the watchman was the last guest.
- A third ending, where the staff are given somewhere to sit and everyone can leave.
- *Twenty-Seven Fields* also ends by asking whether to stop the thing that keeps everyone going. The two need to stay apart.

### 3. Are the rooms a rewrite?

No. Nine bytes of the original change, and the rest is a small program in a second bank.

**How it went.**

1. The disassembly would not build with today's assembler, so the places to change were found by looking for their bytes in the ROM.
2. The two bytes of memory the disassembly thought were unused are unused. A place on a map needs two: one across, one down.
3. The first test walked out of a room and could not get back. The test was not at fault. The original shuts the door behind you, and both side doors if you came from the side. So rooms that stay are no use until the doors do too. Each door turned out to be one byte.
4. The same ten walks, there and back: the original gave the same room 0 times, the patched game 10.

**What went wrong.**

- The first long test was written so that it could not see the fault it was looking for. It was corrected and run again, with the same result.
- The first picture for the README said a room was gone when the original had, by luck, dealt the same walls again. Another example was used, and the labels now match the pictures.

**What will not fit.** Rooms that stay cleared. The console has no memory left for it, and the usual extra memory would sit on top of the original's own program. That is left for the open world, whose main idea it is.

**Open.** How it feels to play with the doors open. The questions at the end of `docs/ideas.md`. The title, the menu and the second player, which have been read about and not tried.

### 4. Who got there first?

**Asked.** How the enhanced version speaks, and whether it needs an AtariVox. Michael had searched for earlier hacks like ours and not found any. He suggested a note asking people to say if they know of one, so it can be credited, and a line on why speech and diagonal shots are left out.

**Came back.** It uses recordings through the console's own sound chip, with the screen blank. The walking test was run on the *Berzerk* hacks in his own collection: 34 forget their rooms as the original does, and 10 could not be tested. Wording for the README was drafted.

**Suggested by the model.** Leave out "unless we get permission", and point people to Atari's cartridge instead.

**Asked.** Why the voices and diagonal shots from hacks made before Atari's purchase could not be used, with credit. Weren't they open source?

**Came back.** The model had been firmer than the facts. No licence was found for either, and the purchase makes no difference, since somebody owned the game before. But the two are not alike. The voices are the arcade game's recordings. Diagonal shots are an idea, and can be done in our own code.

**Decided by Michael.** Diagonal shots may come later as an option. The arcade voices stay out. The open world gets voices recorded for it, with a hint of that in the README.

### 5. One ending or two?

**Asked.** Michael did not choose between the thing sealed in the walls and the building waiting for a guest. "Is it possible to have two endings? So we keep both, and depending on the journey have different endings or something? Getting too hard? Or is this how an open world should be?"

**Came back.** It is not too hard, since the game already remembers which rooms were emptied and which were helped. The truth stays the same, and the staff tell it two ways. Three endings: for a journey that mostly emptied rooms, for one that mostly helped, and for one that helped and worked out who the watchman is. The last choice is still the player's. The lobby shows which way it is going, and nothing counts it.

**Decided by Michael.** Yes to that. It is in `docs/ideas.md`.

### 6. A page of its own

**Asked.** Whether there was a landing page and a patch page yet. Michael had already pointed mind-the-walls.retroverse.studio at GitHub, and wanted what *Twenty-Seven Fields* has. He will test the patch.

**Came back.** Both pages. The patcher also has two things that were not asked for:

- *Numbered buildings.* The map came from one table of shuffled numbers, so 9,999 tables cost no more than one. The page draws the map of the one you choose.
- *Doors open or shut.* This was an open question. It is now the player's choice, and open unless they change it.

**What went wrong.**

- The first building chosen as the usual one had the same walls above and below the start. Another was picked, with four different rooms close by.
- The script that plays for the moving picture died in the first room every time until it learned to shoot robots near it.
- In the first drawing of the building, robots stood on top of walls, and the chairs were the colour of the carpet.

**Open.** How the rooms feel to play. The title, the menu and the second player come after that.

### 7. A title

**Asked.** A title page for the patched game, as *Combat* has, where the word is TANKS in case the real name was too much. A gradient or solid colours to choose from. The main character animated under the title, followed by some of the robots, or following them.

**Came back.** The word is ROBOTS unless you change it. In a corridor of live walls, three robots chase a runner out to the right. Then he turns and chases them back, and shoots two. The runner and robots are new drawings, not the 1982 ones. Seven colour schemes, each as a gradient or solid, or no title at all.

**Added by the model.** A menu, since a title has to start something. Left and right choose one of the twelve games, and words say what it is. SELECT during a game comes back to the title.

**What went wrong.**

- The right half of the word came out backwards, because a setting for the corridor was still on.
- Starting a game made one frame far too long, enough to make a television jump. The title was tidying up for longer than the original allows there.
- A check found nine bytes in a row the same as the original's. They were the usual way any 2600 game draws six columns of letters. The order was changed, so that none of the original is in our part.

**Asked, while it was being made.** A box of other patch ideas, with why each is in or out, close to the button that makes the game. The credits at the foot of the page were too far from it.

**Came back.** "Other ideas for this patch", under the television and beside the Play button: a second player, diagonal shots, a map, robot voices, and rooms that stay empty. Each has a word for where it stands, the reason, and who did it first.

**Open.** Whether ROBOTS is the right word.

### 8. The second player

**Asked.** "Yes, start on the second player."

**Came back.** Push the other joystick and you are the chaser. The plan had two limits, and both are gone or smaller. The wait for the chaser is about five seconds, not twelve. And it works in all twelve games, including the four that have no chaser.

**Found by measuring.** The computer's chaser moves ten steps a second while there are robots. The walker does 26. A person given the computer's speed would have had little to do, so theirs is 22, and 30 once the robots are gone, which is what the computer gets then.

**What went wrong.**

- The first test held the walker still by writing the wrong pose, which was the first frame of dying. Two checks passed for the wrong reason. There is now one more, where nobody touches the joystick and the walker must come to no harm.
- Shooting the second player cost them a third of a second. It now costs the full wait.
- The program part of our bank ran out of room, and the small tables had to move.

**Asked, while it was being made.** A coming-soon card for the open world on the 2600 site, the patcher page among its tools, and Mind the Walls in the list that retroverse.studio picks four games from.

**Open.** Whether 22 steps a second is the right speed for a person. Whether the chaser should come sooner or later.

### 9. Nine rooms

**Asked.** "Please continue." The next thing on the list was the small test of the open world: nine rooms, no story, and four questions from `docs/ideas.md`.

**Came back.** A cartridge, in `nine-rooms/`. To have something to play, the model settled some things the notes leave open, for this test only:

- *No gun.* A room is made to hold still by standing beside its robot. Whether the game has a gun is still open.
- *The watchman is heard before he is seen*, and leaving the room is enough to lose him.
- *One room is shut away in a cupboard* that only he can open, to test the idea that the thing you run from is the key.
- *The words in it* are the model's: "This way out", "Thank you", and the names of the rooms.

**Found by testing.** At the watchman's first speed, a script that planned ahead could never get round him. The cupboard could also be shut for good, by winning over the robot in it through the wall. Both are changed.

**What went wrong.** Entering a room from the right put you straight back out, and off the edge of the building. The guest could slip over the corner of a wall. The walls took too long to draw in one frame when a room had four doors.

**Open.** The four questions. Whether the six open rooms are too easy: the script does them all in a minute.

### 10. Where the idea came from

**Asked.** Is it obvious that the open world is inspired by *Berzerk*, and should we say so? And was *Berzerk* the first open-world game?

**Came back.** It was not obvious, so the page, the 2600 site card and the nine-room README now say "inspired by". They do not say "extends", because the open world uses nothing from the 1982 game. *Berzerk* was not the first open world. The 9,999 is the number of buildings in our patch. The arcade game has 65,536 rooms, and a room keeps its walls when you go back. The landing page now says so, and credits Alan McNeil: the patch brings back something the arcade game had.

**What went wrong.** The model first wrote that the patch has room layouts of its own. It uses the cartridge's four sets of walls, and only the map is ours. The page was wrong for a few minutes.

### 11. Two names for two things

**Asked.** The hack and the open world shared one name, and that was confusing. Michael's suggestion was to call the hack what its title screen says. He also told the story of where all this came from, in his words: "I wrote Dot and Dash, and the prototype became the arcade version, and I then thought, umm... are there any popular old 4K carts that could seed an open world game, so I chose *Combat* (came with almost every console) and *Berzerk* (cause it was actually an arcade game)."

**Came back.** The hack is now **Robots: a Berzerk hack** everywhere it is listed, and the links go straight to its page. **Mind the Walls** means the open world and nothing else. The landing page used to show the two as halves of one thing. It now starts with the open world, shows frames from the test cartridge, and tells the story above under "Where it started", with the hack beside it.

## Commits, for the making-of

| Commit | Parts | What |
| --- | --- | --- |
| `dbafcad` | 1 to 3 | The concept, the journal, the AI statement, and rooms that stay |
| `64023ce` | 4 | Credits for earlier versions, and voices of our own |
| `acdf1cd` | 5 and 6 | Three endings, the web page and the patcher |
| `3174b94` | 7 | The title screen and menu, and the other ideas |
| `a8b303b` | 8 | The second player |
| `f3efce6` | 9 | The nine-room test |
| `158c897`, `1ffb135`, `b0d81e6` | 10 | Saying what it is inspired by |
| the next one | 11 | Two names for two things, and a landing page about the open world |
