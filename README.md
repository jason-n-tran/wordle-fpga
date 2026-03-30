# FPGA Wordle

<!-- LOGO placeholder -->

[![Live Demo](https://img.shields.io/badge/Demo-Live_Preview-0078D4?logo=google-chrome&logoColor=white&style=for-the-badge)](https://fpga-wordle.pages.dev)
![Verilog](https://img.shields.io/badge/Verilog-HDL-blue?style=for-the-badge)
![MIPS Assembly](https://img.shields.io/badge/MIPS-Assembly-orange?style=for-the-badge)
![Platform](https://img.shields.io/badge/FPGA-Artix--7-green?style=for-the-badge)
![C++](https://img.shields.io/badge/C%2B%2B-17-blue?style=for-the-badge)
![SDL3](https://img.shields.io/badge/SDL-3-red?style=for-the-badge)
![Wasm](https://img.shields.io/badge/WebAssembly-Wasm-purple?style=for-the-badge)

A fully hardware-implemented Wordle game running on a custom 5-stage pipelined MIPS processor. The game runs entirely on an Artix-7 FPGA with VGA display output and PS/2 keyboard input — or as a **Live WebAssembly Demo** in your browser via Verilator + Emscripten.

A fully hardware-implemented Wordle game running on a custom 5-stage pipelined MIPS processor. The game runs entirely on an Artix-7 FPGA with VGA display output and PS/2 keyboard input — or on your desktop via Verilator + SDL3 simulation, no FPGA hardware required.

<!-- Screenshot: a photo or simulation capture showing the 6x5 Wordle grid rendered on a VGA display with colored letter squares (green, yellow, gray) -->
![Project Screenshot](Screenshot.png)

---

## Table of Contents

- [About The Project](#about-the-project)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
- [Usage](#usage)
  - [Desktop Simulation (No FPGA)](#desktop-simulation-no-fpga)
  - [FPGA Deployment](#fpga-deployment)
  - [Assembling Custom Programs](#assembling-custom-programs)
- [Architecture](#architecture)
- [Roadmap](#roadmap)
- [License](#license)
- [Contact / Support](#contact--support)

---

## About The Project

### Motivation

Traditional Wordle exists only as a web application. This project brings the game down to the bare metal — a custom CPU designed from scratch executes the game logic in assembly, renders to a VGA display via hardware sprites, and reads input from a PS/2 keyboard. It demonstrates a complete hardware-software co-design pipeline: processor architecture, ISA design, assembly programming, memory-mapped I/O, and real-time display rendering.

### Key Features

- **Custom 5-Stage Pipelined MIPS Processor** — Fetch, Decode, Execute, Memory, and Writeback stages with data forwarding (EX-EX, MEM-EX bypass) and load-use hazard stalling
- **Full Wordle Game Logic in Assembly** — Keyboard input capture (with Backspace support), 5-letter word accumulation, dictionary validation via binary search over 12,946 words, and win/lose detection across 6 guesses.
- **VGA Display System** — 640×480 @ 60Hz output with sprite-based letter rendering (50×50px per character), color-coded result squares (green, yellow, gray), and a premium glassmorphic simulation UI.
- **PS/2 Keyboard Interface** — Scan code reception, ASCII conversion via lookup ROM, and register-mapped input delivery to the processor pipeline.
- **Enhanced Randomization** — Hardware LFSR pseudo-random number generator combined with high-resolution sub-millisecond jitter for unique answer selection on every reset.
- **WebAssembly Deployment** — Complete cross-compilation of the Verilated hardware model into Wasm, allowing for authentic gate-level simulation in modern browsers.

### Built With

![Verilog](https://img.shields.io/badge/Verilog-2001-blue?style=flat-square)
![VHDL](https://img.shields.io/badge/VHDL-PS2_Interface-purple?style=flat-square)
![MIPS](https://img.shields.io/badge/MIPS-Assembly-orange?style=flat-square)
![Verilator](https://img.shields.io/badge/Verilator-Simulation-brightgreen?style=flat-square)
![SDL3](https://img.shields.io/badge/SDL3-Graphics-red?style=flat-square)
![CMake](https://img.shields.io/badge/CMake-Build-blue?style=flat-square)
![Python](https://img.shields.io/badge/Python-Scripts-yellow?style=flat-square)

---

## Getting Started

### Prerequisites

**For Desktop Simulation (recommended):**

| Tool | Version | Purpose |
|------|---------|---------|
| [CMake](https://cmake.org/download/) | >= 3.16 | Build system |
| [Verilator](https://verilator.org/guide/latest/install.html) | >= 5.0 | Verilog simulation |
| C++ Compiler | C++17 | MinGW-w64 (Windows) or GCC/Clang |
| [Git](https://git-scm.com/) | any | CPM downloads SDL3 automatically |

On Windows with [MSYS2](https://www.msys2.org/):

```bash
pacman -S mingw-w64-x86_64-verilator mingw-w64-x86_64-cmake mingw-w64-x86_64-gcc
```

**For FPGA Deployment:**

| Tool | Purpose |
|------|---------|
| [Vivado](https://www.xilinx.com/products/design-tools/vivado.html) | Xilinx FPGA synthesis & bitstream generation |
| Nexys A7 (Artix-7) Board | Target FPGA hardware |
| VGA Monitor | Display output |
| PS/2 Keyboard | Game input |

### Installation

```bash
# Clone the repository
git clone https://github.com/your-org/final-project-team-12.git
cd final-project-team-12

# Build the desktop simulation
cd sim
cmake -B build
cmake --build build
```

> **Note:** SDL3 is fetched automatically by [CPM](https://github.com/cpm-cmake/CPM.cmake) during the CMake configure step. No manual SDL installation required.

---

## Usage

### Desktop Simulation (No FPGA)

Run the simulation from the **project root directory** so memory file paths resolve correctly:

```bash
# From the project root
./sim/build/wordle_sim
```

**Controls:**

| Key | Action |
|-----|--------|
| `Enter` | Start a new game (selects a random target word) |
| `A` – `Z` | Type a letter |
| `Escape` | Quit |

**Optional flags:**

```bash
# Enable VCD waveform tracing (saves first 5 frames for debugging)
./sim/build/wordle_sim --trace
```

### Browser (WebAssembly)

Build and run the authentic hardware simulation directly in your browser:

1. **Compile to Wasm**:
   ```bash
   emcc -O3 -o wordle.html sim/main.cpp wasm_gen/*.cpp wasm_gen/include/verilated.cpp -Iwasm_gen -lSDL3 -sUSE_ZLIB=1 -sALLOW_MEMORY_GROWTH=1 --preload-file memfiles@memfiles --shell-file shell.html
   ```
2. **Serve Locally**:
   ```bash
   npx serve .
   ```
3. Open `http://localhost:3000/wordle.html`

### FPGA Deployment

1. Open Vivado and create a new project targeting the **Artix-7 xc7a100t** (Nexys A7).
2. Add all Verilog sources from `modules/` and the root-level `dffe_ref.v`.
3. Add `Ps2Interface.vhd` as a VHDL source.
4. Set `Wrapper.v` as the top module.
5. Add `constraints1.xdc` as the constraints file.
6. Update hardcoded memory file paths in:
   - `modules/processor/Wrapper.v` (line 48, 122)
   - `modules/display/artix_wordle.v` (line 17)
   - `modules/util/Keyboard_input.v` (line 19)
   - `modules/util/read_words.v` (line 1)
7. Generate the bitstream and program the FPGA.

### Assembling Custom Programs

The repository includes a cross-platform MIPS assembler with custom instruction and register support:

```bash
# Windows
assemblers/windows/asm.exe -i custom_inst.csv -r custom_reg.csv -o memfiles/main.mem assembly/main.s

# macOS (Apple Silicon)
assemblers/mac_m1/asm -i custom_inst.csv -r custom_reg.csv -o memfiles/main.mem assembly/main.s

# Linux
assemblers/linux/asm -i custom_inst.csv -r custom_reg.csv -o memfiles/main.mem assembly/main.s
```

**Custom register aliases** (defined in `custom_reg.csv`):

| Alias | Register | Purpose |
|-------|----------|---------|
| `$guess` | `$r4` | Current guess accumulator |
| `$word1`–`$word6` | `$r7`–`$r12` | Submitted guesses (displayed on screen) |
| `$letter_count` | `$r13` | Letters typed in current guess |
| `$guess_count` | `$r14` | Number of completed guesses |
| `$letter` | `$r15` | Current keyboard input |
| `$actual` | `$r16` | Target word to guess |

---

## Architecture

```
┌───────────────────────────────────────────────────────────────────┐
│                        sim_top / Wrapper                         │
├───────────────┬───────────────┬───────────────┬──────────────────┤
│               │               │               │                  │
│   Processor   │   Register    │    Memory     │     Display      │
│   (5-stage    │   File        │               │     System       │
│    pipeline)  │   (32 regs)   │               │                  │
│               │               │               │                  │
│  ┌─────────┐  │  R0: zero     │  ROM: 4K×32   │  simple_480p     │
│  │ Fetch   │  │  R1-R6: GPR   │  (main.mem)   │  (VGA timing)    │
│  │ Decode  │  │  R7-R12:      │               │                  │
│  │ Execute │──│   word1-word6 │  RAM: 12947   │  board.v         │
│  │ Memory  │  │   (→ display) │  ×32          │  (background)    │
│  │ Writebk │  │  R15: letter  │  (words.mem)  │                  │
│  └─────────┘  │  R16: actual  │               │  letter.v        │
│               │               │               │  (sprites)       │
│  bypass.v     │               │  LFSR + ROM   │                  │
│  stall.v      │               │  (answers)    │  Color logic     │
│  multdiv.v    │               │               │  (G/Y/Gray)      │
└───────────────┴───────────────┴───────────────┴──────────────────┘
         │                                               │
    Keyboard Input                                  VGA / SDL
  (PS/2 or SDL events)                           (640×480 @ 60Hz)
```

**Processor Pipeline:** Each instruction flows through 5 stages separated by pipeline latches (`fd_latch`, `dx_latch`, `xm_latch`, `mw_latch`). Data hazards are resolved by the `bypass` module (forwarding from EX and MEM stages), and load-use hazards insert a stall via the `stall` module. Multiply and divide operations run in a dedicated multi-cycle unit with its own `md_latch`.

**Display Pipeline:** The 100 MHz system clock is divided to a 25 MHz pixel clock. On each pixel clock, `simple_480p` generates VGA coordinates (`sx`, `sy`). The `board` module renders the grid background from a bitmap, and the `letter` module renders character sprites. A combinational comparison block scores each guess against the target word to determine tile colors.

**Word Encoding:** Each 32-bit word stores 5 letters in 5-bit fields:
```
[ bit 31 ] [ 30:26 ] [ 25:21 ] [ 20:16 ] [ 15:11 ] [ 10:6 ] [ 5:0 ]
  valid?    letter1   letter2   letter3   letter4   letter5   padding
```
Letters are encoded as `A=0, B=1, ..., Z=25`.

---

## Roadmap

- [x] 5-stage pipelined MIPS processor with hazard handling
- [x] VGA display rendering with sprite-based letter grid
- [x] PS/2 keyboard input and game loop in assembly
- [x] Desktop simulation via Verilator + SDL3
- [x] Dictionary validation via binary search (12,946 words)
- [ ] Proper Wordle scoring with duplicate-letter frequency handling
- [x] Backspace key support (delete last typed letter)
- [ ] On-screen keyboard with color state feedback
- [x] Win/loss screen animation and game restart

---

## License

Distributed under the MIT License. See `LICENSE.txt` for more information.

---

## Contact / Support

- **Email:** [tran219jn@gmail.com](mailto:tran219jn@gmail.com)
- **Website:** [jasontran.pages.dev](https://jasontran.pages.dev/)
