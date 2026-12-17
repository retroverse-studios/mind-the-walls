# Put your own 4K ROM at rom/berzerk.a26, then:
#
#   make        build/rooms-8k.bin
#   make run    play it in Stella
#   make test   walk the map with no window, on the original and on the patched one,
#               then play two minutes of each of the twelve games (takes about two and a half minutes)

ROM = rom/berzerk.a26

all: build/rooms-8k.bin

build/mix.inc: tools/mix.py
	mkdir -p build
	python3 tools/mix.py $@

build/rooms-8k.bin: $(ROM) src/rooms.asm build/mix.inc tools/patch.py
	dasm src/rooms.asm -Ibuild -f3 -obuild/rooms.bin -lbuild/rooms.lst -sbuild/rooms.sym
	python3 tools/patch.py $(ROM) build/rooms.bin $@

run: build/rooms-8k.bin
	stella build/rooms-8k.bin

test: all
	node tools/walk.mjs $(ROM)
	node tools/walk.mjs build/rooms-8k.bin
	node tools/soak.mjs build/rooms-8k.bin

.PHONY: all run test
