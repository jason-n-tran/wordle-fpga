CFLAGS = -O3
SDL_CFLAGS = `sdl2-config --cflags`
SDL_LDFLAGS = `sdl2-config --libs`

square: square.exe
wordle: wordle.exe
bread: bread.exe

%.exe: %.mk
	make -C ./obj_dir -f Vtop_$<

%.mk: ../modules/display/top_%.v
	verilator -f dir.txt -I../modules/display/ -cc -Wno-WIDTH -Wno-WIDTHCONCAT --trace $< --exe main_$(basename $@).cpp -o $(basename $@) \
		-CFLAGS "${SDL_CFLAGS}" -LDFLAGS "${SDL_LDFLAGS}"

all: square wordle bread

clean:
	rm -rf ./obj_dir

.PHONY: all clean