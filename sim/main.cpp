#include <cstdio>
#include <cstdint>
#include <queue>
#include <ctime>
#include <cstdlib>

#include <SDL3/SDL.h>
#include <SDL3/SDL_main.h>
#ifdef __EMSCRIPTEN__
#include <emscripten.h>
#endif

#include <verilated.h>
#include "Vsim_top.h"

// VGA active display area
static constexpr int H_RES = 640;
static constexpr int V_RES = 480;

struct Pixel {
    uint8_t a;  // alpha
    uint8_t b;
    uint8_t g;
    uint8_t r;
};

int main(int argc, char *argv[]) {
    // -----------------------------------------------------------
    // Parse optional flags
    // -----------------------------------------------------------
    bool trace_on = false;
    for (int i = 1; i < argc; ++i) {
        if (SDL_strcmp(argv[i], "--trace") == 0) trace_on = true;
    }

    // -----------------------------------------------------------
    // SDL3 initialisation
    // -----------------------------------------------------------
    if (!SDL_Init(SDL_INIT_VIDEO)) {
        SDL_Log("SDL_Init failed: %s", SDL_GetError());
        return 1;
    }

    SDL_Window   *window   = SDL_CreateWindow("Wordle – FPGA Simulation", H_RES * 2, V_RES * 2, SDL_WINDOW_RESIZABLE);
    if (!window) { SDL_Log("Window: %s", SDL_GetError()); return 1; }

    SDL_Renderer *renderer = SDL_CreateRenderer(window, NULL);
    if (!renderer) { SDL_Log("Renderer: %s", SDL_GetError()); return 1; }

    // Nearest-neighbour scaling keeps the pixel art crisp
    SDL_SetRenderLogicalPresentation(renderer, H_RES, V_RES,
                                     SDL_LOGICAL_PRESENTATION_LETTERBOX);

    SDL_Texture *texture = SDL_CreateTexture(renderer,
                                             SDL_PIXELFORMAT_RGBA8888,
                                             SDL_TEXTUREACCESS_STREAMING,
                                             H_RES, V_RES);
    if (!texture) { SDL_Log("Texture: %s", SDL_GetError()); return 1; }
    SDL_SetTextureScaleMode(texture, SDL_SCALEMODE_NEAREST);

    Pixel *framebuffer = new Pixel[H_RES * V_RES]();

    // -----------------------------------------------------------
    // Verilator model
    // -----------------------------------------------------------
    Verilated::commandArgs(argc, argv);

    Vsim_top *top = new Vsim_top;

    // -----------------------------------------------------------
    // Reset sequence
    // -----------------------------------------------------------
    top->clk         = 0;
    top->reset       = 1;
    top->start_game  = 0;
    top->letter      = 0;
    top->letter_en   = 0;

    std::queue<uint32_t> letter_queue;
    int letter_en_countdown = 0;


    // Hold reset for several clock cycles
    for (int i = 0; i < 20; ++i) {
        top->clk ^= 1;
        top->eval();
    }
    top->reset = 0;
    bool game_over = false;
    bool pending_reset = false;

    // -----------------------------------------------------------
    // Auto-start: load first secret word with random jitter
    // -----------------------------------------------------------
#ifdef __EMSCRIPTEN__
    // Hyper-random seed: mix seconds, high-res timer, and SDL performance counter
    unsigned int seed = (unsigned int)time(NULL) ^ 
                       (unsigned int)emscripten_get_now() ^ 
                       (unsigned int)SDL_GetPerformanceCounter();
    srand(seed);
#else
    srand(time(NULL));
#endif

    // 1. Shuffle the LFSR to a random position FIRST
    for (int i = 0; i < (100 + (rand() % 4096)); ++i) {
        top->clk ^= 1;
        top->eval();
    }

    // 2. Pulse start_game AFTER shuffling
    top->start_game = 1;
    top->clk ^= 1; top->eval(); // poedge
    top->clk ^= 1; top->eval(); // delay
    top->start_game = 0;

    // 3. Reset the processor
    letter_queue.push(32); 

    // We pulse letter_en for a small burst of clock cycles so the
    // register file reliably captures it.
    // letter_queue: letters queued by keypress; each fires when R15==0

    // -----------------------------------------------------------
    // Main simulation loop
    // -----------------------------------------------------------
    uint64_t sim_time   = 20;   // continues from reset
    uint64_t frame_count = 0;
    uint64_t start_ticks = SDL_GetPerformanceCounter();
    bool     running     = true;

#ifdef __EMSCRIPTEN__
    struct Context {
        Vsim_top *top;
        SDL_Texture *texture;
        SDL_Renderer *renderer;
        Pixel *framebuffer;
        std::queue<uint32_t> *letter_queue;
        int *letter_en_countdown;
        uint64_t *sim_time;
        uint64_t *frame_count;
        bool *game_over;
        bool *pending_reset;
    } ctx = {top, texture, renderer, framebuffer, &letter_queue, &letter_en_countdown, &sim_time, &frame_count, &game_over, &pending_reset};

    auto main_loop = [](void* arg) {
        Context *c = (Context*)arg;
        Vsim_top *top = c->top;
        SDL_Texture *texture = c->texture;
        SDL_Renderer *renderer = c->renderer;
        Pixel *framebuffer = c->framebuffer;
        std::queue<uint32_t> *letter_queue = c->letter_queue;
        int *letter_en_countdown = c->letter_en_countdown;
        uint64_t *sim_time = c->sim_time;
        uint64_t *frame_count = c->frame_count;
        bool *game_over = c->game_over;
        bool *pending_reset = c->pending_reset;

        // Run until we hit the next frame presentation point or ~1 million cycles
        for (int i = 0; i < 1000000; ++i) {
            // Handle pending reset jitter logic
            if (*pending_reset) {
                // Random jitter
                for(int j=0; j < (rand() % 4096); j++) { top->clk ^= 1; top->eval(); }
                top->start_game = 1;
                top->clk ^= 1; top->eval(); // poedge
                top->clk ^= 1; top->eval(); // pulse
                top->start_game = 0;
                letter_queue->push(32); // Send reset to processor
                *pending_reset = false;
                *game_over = false; // Reset local status
                printf("STATUS:START\n");
                fflush(stdout);
            }

            top->clk ^= 1;
            top->eval();
            (*sim_time)++;

            // --- Letter injection ---
            if (*letter_en_countdown > 0) {
                --(*letter_en_countdown);
                if (*letter_en_countdown == 0)
                    top->letter_en = 0;
            }
            if (!letter_queue->empty() && top->letter_en == 0) {
                top->letter    = letter_queue->front();
                top->letter_en = 1;
                *letter_en_countdown = 4;
                letter_queue->pop();
            }

            // Capture pixel
            if (top->sdl_de) {
                int x = top->sdl_sx;
                int y = top->sdl_sy;
                if (x >= 0 && x < H_RES && y >= 0 && y < V_RES) {
                    Pixel *p = &framebuffer[y * H_RES + x];
                    p->a = 0xFF; p->b = top->sdl_b; p->g = top->sdl_g; p->r = top->sdl_r;
                }
            }

            // Frame presentation point
            static bool in_active_area = false;
            if (top->sdl_de && !in_active_area) {
                if (top->sdl_sx == 0 && top->sdl_sy == 0) {
                    SDL_UpdateTexture(texture, nullptr, framebuffer, H_RES * sizeof(Pixel));
                    SDL_RenderClear(renderer);
                    SDL_RenderTexture(renderer, texture, nullptr, nullptr);
                    SDL_RenderPresent(renderer);
                    (*frame_count)++;
                    
                    // --- Win/Loss Detection for UI ---
                    bool any_match = false;
                    uint32_t words[6] = {top->debug_word1, top->debug_word2, top->debug_word3, 
                                        top->debug_word4, top->debug_word5, top->debug_word6};
                    
                    for(int row=0; row<6; row++) {
                        if ((words[row] & 0xFFFFFFFE) == (top->debug_actual & 0xFFFFFFFE) && (words[row] & 0x1)) {
                            any_match = true;
                        }
                    }

                    if (any_match && !(*game_over)) {
                        printf("STATUS:WIN\n");
                        fflush(stdout);
                        *game_over = true;
                    } else if (!any_match && (words[5] & 0x1) && !(*game_over)) {
                        // All rows full and no match
                        printf("STATUS:LOSS:%08x\n", (unsigned int)top->debug_actual);
                        fflush(stdout);
                        *game_over = true;
                    }

                    // Live console feedback
                    printf("F%llu: PC:%08x Inst:%08x R15:%08x R1:%08x R2:%08x R3:%08x R4:%08x R5:%08x R6:%08x\n",
                           (unsigned long long)*frame_count, (unsigned int)top->debug_pc, 
                           (unsigned int)top->debug_inst, (unsigned int)top->debug_r15,
                           (unsigned int)top->debug_word1, (unsigned int)top->debug_word2,
                           (unsigned int)top->debug_word3, (unsigned int)top->debug_word4,
                           (unsigned int)top->debug_word5, (unsigned int)top->debug_word6);
                    fflush(stdout);
                    in_active_area = true;
                    return; // Presentation finished, yield to browser
                }
            }
            in_active_area = top->sdl_de;

            // SDL Events (periodic)
            if ((*sim_time) % 500000 == 0) {
                SDL_Event ev;
                while (SDL_PollEvent(&ev)) {
                    if (ev.type == SDL_EVENT_QUIT) emscripten_cancel_main_loop();
                    if (ev.type == SDL_EVENT_KEY_DOWN) {
                        if (ev.key.repeat) break;
                        if (ev.key.scancode >= SDL_SCANCODE_A && ev.key.scancode <= SDL_SCANCODE_Z) {
                            uint32_t code = (ev.key.scancode - SDL_SCANCODE_A) + 1;
                            letter_queue->push(code);
                            printf("Key down: %c (queued code %d)\n", (char)('A' + code - 1), code);
                            fflush(stdout);
                        }
                        if (ev.key.scancode == SDL_SCANCODE_SPACE) { 
                            *pending_reset = true;
                            printf("Key down: SPACE (Randomizing...)\n"); 
                            fflush(stdout);
                        }
                        if (ev.key.scancode == SDL_SCANCODE_BACKSPACE) {
                            letter_queue->push(127);
                            printf("Key down: BACKSPACE\n");
                            fflush(stdout);
                        }
                        if (ev.key.scancode == SDL_SCANCODE_RETURN) {
                            letter_queue->push(10);
                            printf("Key down: RETURN (Submit)\n");
                            fflush(stdout);
                        }
                        if (ev.key.scancode == SDL_SCANCODE_ESCAPE) emscripten_cancel_main_loop();
                    }
                    if (ev.key.scancode == SDL_SCANCODE_SPACE) top->start_game = 0;
                }
            }
        }
    };

    emscripten_set_main_loop_arg(main_loop, &ctx, 0, 1);
#else
    while (running) {
        // Toggle clock & evaluate
        top->clk ^= 1;
        top->eval();
        sim_time++;

        // --- Letter injection ---
        if (letter_en_countdown > 0) {
            --letter_en_countdown;
            if (letter_en_countdown == 0)
                top->letter_en = 0;
        }
        // Drain queue: fire next letter if previous done
        if (!letter_queue.empty() && top->letter_en == 0) {
            top->letter    = letter_queue.front(); // Positive integer (1-26)
            top->letter_en = 1;
            letter_en_countdown = 4; // VERY short pulse: 4 half cycles (2 full cycles)
            letter_queue.pop();
        }

        // -------------------------------------------------------
        // Capture pixel when data-enable is active
        // -------------------------------------------------------
        if (top->sdl_de) {
            int x = top->sdl_sx;
            int y = top->sdl_sy;
            if (x >= 0 && x < H_RES && y >= 0 && y < V_RES) {
                Pixel *p = &framebuffer[y * H_RES + x];
                p->a = 0xFF;
                p->b = top->sdl_b;
                p->g = top->sdl_g;
                p->r = top->sdl_r;
            }
        }

        // -------------------------------------------------------
        // Poll events every ~250k cycles for responsiveness
        // and handle frame presentation at the end of the sync period
        // -------------------------------------------------------
        if (sim_time % 250000 == 0) {
            SDL_Event ev;
            while (SDL_PollEvent(&ev)) {
                switch (ev.type) {
                case SDL_EVENT_QUIT:
                    running = false;
                    break;

                case SDL_EVENT_KEY_DOWN:
                    if (ev.key.repeat) break;   // ignore key-repeat

                    // Letters A-Z: encode as 1..26 (1=A) with bit31 set to signal key-press.
                    // The assembly wait-loop (blt R15, R0) stays while R15 < 0 (bit31=1).
                    // letter_en fires for just 5 cycles so the processor can clear R15 itself.
                    if (ev.key.scancode >= SDL_SCANCODE_A && ev.key.scancode <= SDL_SCANCODE_Z) {
                        uint32_t code = (ev.key.scancode - SDL_SCANCODE_A) + 1; // 1=A..26=Z
                        letter_queue.push(code);  // enqueue; fires when R15==0
                        SDL_Log("Key down: %c (queued code %d, queue size %zu)",
                                (char)('A' + code - 1), code, letter_queue.size());
                    }

                    // Space  -> Generate new secret word AND signal reset
                    if (ev.key.scancode == SDL_SCANCODE_SPACE) {
                        top->start_game = 1;
                        letter_queue.push(32); // Send 'Reset' code to processor
                        SDL_Log("Key down: SPACE (Loading new word & Reset)");
                    }

                    // Backspace -> Delete last letter
                    if (ev.key.scancode == SDL_SCANCODE_BACKSPACE) {
                        letter_queue.push(127);
                        SDL_Log("Key down: BACKSPACE");
                    }

                    // Enter  -> Submit guess
                    if (ev.key.scancode == SDL_SCANCODE_RETURN) {
                        letter_queue.push(10); 
                        SDL_Log("Key down: RETURN (Submit)");
                    }

                    // Escape  -> quit
                    if (ev.key.scancode == SDL_SCANCODE_ESCAPE) {
                        running = false;
                    }
                    break;

                case SDL_EVENT_KEY_UP:
                    if (ev.key.scancode == SDL_SCANCODE_SPACE) {
                        top->start_game = 0;
                    }
                    break;
                }
            }
        }

        // Present frame when we reach the start of the visible area
        // (y=0, x=0) after having finished a sweep.
        static bool in_active_area = false;
        if (top->sdl_de && !in_active_area) {
             if (top->sdl_sx == 0 && top->sdl_sy == 0) {
                SDL_UpdateTexture(texture, nullptr, framebuffer, H_RES * sizeof(Pixel));
                SDL_RenderClear(renderer);
                SDL_RenderTexture(renderer, texture, nullptr, nullptr);
                SDL_RenderPresent(renderer);
                frame_count++;
                // Dump debug occasionally
                printf("F%llu: PC:%08x Inst:%08x R15:%08x R1:%08x R2:%08x R3:%08x R4:%08x R5:%08x R6:%08x\n",
                       (unsigned long long)frame_count, (unsigned int)top->debug_pc, 
                       (unsigned int)top->debug_inst, (unsigned int)top->debug_r15,
                       (unsigned int)top->debug_word1, (unsigned int)top->debug_word2,
                       (unsigned int)top->debug_word3, (unsigned int)top->debug_word4,
                       (unsigned int)top->debug_word5, (unsigned int)top->debug_word6);
                fflush(stdout);
             }
        }
        in_active_area = top->sdl_de;
    }
#endif

    // -----------------------------------------------------------
    // Cleanup
    // -----------------------------------------------------------
    uint64_t end_ticks = SDL_GetPerformanceCounter();
    double   duration  = static_cast<double>(end_ticks - start_ticks)
                       / SDL_GetPerformanceFrequency();
    double   fps       = static_cast<double>(frame_count) / duration;
    SDL_Log("Frames: %llu  Duration: %.1f s  FPS: %.1f",
            (unsigned long long)frame_count, duration, fps);

    top->final();
    delete top;

    SDL_DestroyTexture(texture);
    SDL_DestroyRenderer(renderer);
    SDL_DestroyWindow(window);
    SDL_Quit();
    return 0;
}
