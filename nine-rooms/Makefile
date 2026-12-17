# The nine-room test. Needs dasm and Python 3; `make check` needs the 2600 checker.
all: build/nine-rooms.bin

build/rooms.inc: tools/rooms.py ../patch/tools/title.py
	mkdir -p build
	python3 -B tools/rooms.py $@

build/nine-rooms.bin: src/nine.asm src/game.asm build/rooms.inc
	dasm src/nine.asm -Ibuild -Isrc -f3 -o$@ -lbuild/nine.lst -sbuild/nine.sym

run: all
	stella build/nine-rooms.bin

check: all
	node tools/check.mjs

.PHONY: all run check
