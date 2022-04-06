CFLAGS = -O3
SDL_CFLAGS = `sdl2-config --cflags`
SDL_LDFLAGS = `sdl2-config --libs`

square: square.exe
flag_ethiopia: flag_ethiopia.exe
flag_sweden: flag_sweden.exe
colour: colour.exe
board: board.exe

%.exe: %.mk
	make -C ./obj_dir -f Vtop_$<

%.mk: ../modules/display/top_%.v
	verilator -f dir.txt -I../modules/display/ -cc -Wno-WIDTH -Wno-PINMISSING --trace $< --exe main_$(basename $@).cpp -o $(basename $@) \
		-CFLAGS "${SDL_CFLAGS}" -LDFLAGS "${SDL_LDFLAGS}"

all: square flag_ethiopia flag_sweden colour

clean:
	rm -rf ./obj_dir

.PHONY: all clean