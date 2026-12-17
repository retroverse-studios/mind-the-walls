# Put your own 4K ROM at rom/berzerk.a26, then:
#
#   make        build/rooms-8k.bin
#   make run    play it in Stella
#   make page   the web page that patches and plays a visitor's own ROM
#   make test   walk the map with no window, on the original and on the patched one,
#               play two minutes of each of the twelve games, and test the page
#               (takes about two and a half minutes)
#
# Options:  BUILDING=1 to 9999   each number is another map
#           DOORS=shut           the door behind you closes, as in the original
#
# After changing one, use make -B.

ROM = rom/berzerk.a26
BUILDING = 22
DOORS = open

all: build/rooms-8k.bin

build/mix.inc: tools/mix.py Makefile
	mkdir -p build
	python3 tools/mix.py $(BUILDING) $@

build/rooms-8k.bin: $(ROM) src/rooms.asm build/mix.inc tools/patch.py
	dasm src/rooms.asm -Ibuild -f3 -obuild/rooms.bin -lbuild/rooms.lst -sbuild/rooms.sym
	python3 tools/patch.py $(ROM) build/rooms.bin $@ $(DOORS)

page/node_modules:
	cd page && npm ci

page: all page/node_modules
	cd page && node build.mjs

run: build/rooms-8k.bin
	stella build/rooms-8k.bin

test: page
	node tools/walk.mjs $(ROM)
	node tools/walk.mjs build/rooms-8k.bin
	node tools/test-page.mjs
	node tools/soak.mjs build/rooms-8k.bin

.PHONY: all page run test
