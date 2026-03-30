`timescale 1ns / 1ps
/**
 * sim_top.v - Full-system simulation top-level for Wordle FPGA project.
 *
 * Combines the MIPS processor pipeline with VGA display rendering,
 * replacing FPGA-specific components (PS/2 keyboard, Xilinx ILA) with
 * simulation-friendly input/output ports for use with a C++/SDL harness.
 *
 * Run the resulting executable from the project root directory so that
 * relative memory-file paths resolve correctly.
 */
module sim_top #(parameter CORDW = 10) (
    input        clk,              // main system clock
    input        reset,            // synchronous reset
    input        start_game,       // pulse to latch random target word
    input [31:0] letter,           // keyboard letter value for R15
    input        letter_en,        // write-enable strobe for R15

    // SDL-facing outputs (directly consumed by C++ harness)
    output reg [CORDW-1:0] sdl_sx, // horizontal pixel position
    output reg [CORDW-1:0] sdl_sy, // vertical pixel position
    output reg             sdl_de, // data enable (high in active area)
    output reg [7:0]       sdl_r,  // 8-bit red
    output reg [7:0]       sdl_g,  // 8-bit green
    output reg [7:0]       sdl_b   // 8-bit blue
);

    // =========================================================
    // Memory file paths — run executable from project root
    // =========================================================
    localparam FILES_PATH = "memfiles/";

    // =========================================================
    // Processor wiring (mirrors Wrapper.v, minus keyboard/ILA)
    // =========================================================
    wire        rwe, mwe;
    wire [4:0]  rd, rs1, rs2;
    wire [31:0] instAddr, instData;
    wire [31:0] rData, regA, regB;
    wire [31:0] memAddr, memDataIn, memDataOut;

    // Main Processing Unit
    processor CPU (
        .clock(clk), .reset(reset),
        .address_imem(instAddr), .q_imem(instData),
        .ctrl_writeEnable(rwe), .ctrl_writeReg(rd),
        .ctrl_readRegA(rs1), .ctrl_readRegB(rs2),
        .data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB),
        .wren(mwe), .address_dmem(memAddr),
        .data(memDataIn), .q_dmem(memDataOut)
    );

    // Instruction Memory (ROM)
    ROM #(.MEMFILE({FILES_PATH, "main.mem"}))
    InstMem (
        .clk(clk),
        .addr(instAddr[11:0]),
        .dataOut(instData)
    );

    // Processor Data Memory (RAM) — dictionary for binary-search validation
    localparam WORDS_DEPTH = 32 * 12947;
    RAM #(
        .MEMFILE({FILES_PATH, "words.mem"}),
        .READ_HEX(0),
        .DEPTH(WORDS_DEPTH),
        .ADDRESS_WIDTH(19)
    ) ProcMem (
        .clk(clk),
        .wEn(mwe),
        .addr(memAddr[18:0]),
        .dataIn(memDataIn),
        .dataOut(memDataOut)
    );

    // =========================================================
    // Random target-word selection (LFSR + word ROM)
    // =========================================================
    wire [11:0] randomNumber;
    reg  [11:0] randNumb = 0;
    lfsr lfsr_inst (.clk(clk), .rst(reset), .randNum(randomNumber));

    reg start_game_old = 0;
    reg start = 0;

    always @(posedge clk) begin
        if (start_game && start_game_old != start_game) begin
            randNumb <= randomNumber;
            start    <= 1'b1;
        end else begin
            start <= 1'b0;
        end
        start_game_old <= start_game;
    end

    wire [31:0] actual;
    read_words #(.FILES_PATH(FILES_PATH))
    read_words_inst (.clk(clk), .randAddress(randNumb), .word(actual));

    // =========================================================
    // Register File (with game-state outputs)
    // =========================================================
    wire [31:0] word1, word2, word3, word4, word5, word6;

    regfile RegisterFile (
        .clock(clk),
        .ctrl_writeEnable(rwe), .ctrl_reset(reset),
        .ctrl_writeReg(rd),
        .ctrl_readRegA(rs1), .ctrl_readRegB(rs2),
        .data_writeReg(rData),
        .data_readRegA(regA), .data_readRegB(regB),
        .letter(letter), .letter_en(letter_en),
        .actual(actual),  .actual_en(start),
        .word1(word1), .word2(word2), .word3(word3),
        .word4(word4), .word5(word5), .word6(word6)
    );

    // =========================================================
    // Pixel clock: divide main clock by 4 → 25 MHz equivalent
    // =========================================================
    reg [1:0] pixCounter = 0;
    always @(posedge clk) pixCounter <= pixCounter + 1;
    wire clk_pix = pixCounter[1];

    // =========================================================
    // VGA timing generator
    // =========================================================
    wire [CORDW-1:0] sx, sy;
    wire de;
    simple_480p display_timing (
        .clk_pix(clk_pix),
        .rst_pix(reset),
        .sx(sx), .sy(sy),
        .hsync(), .vsync(),
        .de(de)
    );

    // =========================================================
    // Display: board background + letter sprites
    // =========================================================
    wire board_pix;
    board #(.FILES_PATH(FILES_PATH))
    board_inst (.clk(clk_pix), .sx(sx), .sy(sy), .pix(board_pix));

    // Map word registers into an indexable array (dynamic)
    reg [31:0] words_in [0:5];
    always @* begin
        words_in[0] = word1;
        words_in[1] = word2;
        words_in[2] = word3;
        words_in[3] = word4;
        words_in[4] = word5;
        words_in[5] = word6;
    end

    // Current grid cell from pixel position
    reg [2:0] col;
    always @* begin
        if      (sx < 10'd208) col = 0;
        else if (sx < 10'd287) col = 1;
        else if (sx < 10'd366) col = 2;
        else if (sx < 10'd445) col = 3;
        else                   col = 4;
    end

    reg [2:0] row;
    always @* begin
        if      (sy < 10'd88)  row = 0;
        else if (sy < 10'd165) row = 1;
        else if (sy < 10'd242) row = 2;
        else if (sy < 10'd319) row = 3;
        else if (sy < 10'd396) row = 4;
        else                   row = 5;
    end

    // Sprite coordinate lookup (same layout as artix_wordle)
    localparam [49:0] x_coords = {10'd456, 10'd377, 10'd298, 10'd219, 10'd140};
    localparam [59:0] y_coords = {10'd401, 10'd324, 10'd247, 10'd170, 10'd93, 10'd16};

    reg [4:0]  char;
    reg [9:0]  spr_x;
    reg [9:0]  spr_y;
    integer ci, cj;
    always @* begin
        spr_x = 10'd0;
        spr_y = 10'd0;
        char  = 5'd0;
        for (ci = 0; ci < 5; ci = ci + 1) begin
            for (cj = 0; cj < 6; cj = cj + 1) begin
                if (col == ci[2:0] && row == cj[2:0]) begin
                    spr_x = x_coords[10*ci +: 10];
                    spr_y = y_coords[10*cj +: 10];
                    char  = words_in[cj][30 - 5*ci -: 5];
                end
            end
        end
    end

    wire letter_pix;
    letter #(.FILES_PATH(FILES_PATH))
    letter_inst (
        .clk(clk_pix), .sx(sx), .sy(sy),
        .pix(letter_pix),
        .spr_x(spr_x), .spr_y(spr_y),
        .char(char)
    );

    // =========================================================
    // Dynamic word comparison (green / yellow / gray)
    // =========================================================
    reg [9:0] result [0:5];   // 2 bits per letter × 5 letters = 10 bits per word

    integer ri, rj, rk;
    reg [4:0] guess_letter;
    reg [4:0] actual_letter;
    reg       found_yellow;

    always @* begin
        for (ri = 0; ri < 6; ri = ri + 1) begin
            result[ri] = 10'd0;
            for (rj = 0; rj < 5; rj = rj + 1) begin
                guess_letter  = words_in[ri][30 - 5*rj -: 5];
                actual_letter = actual[30 - 5*rj -: 5];
                if (guess_letter == actual_letter) begin
                    // Green: correct letter in correct position
                    result[ri][9 - 2*rj -: 2] = 2'd2;
                end else begin
                    // Check if letter exists anywhere in actual word → yellow
                    found_yellow = 1'b0;
                    for (rk = 0; rk < 5; rk = rk + 1) begin
                        if (guess_letter == actual[30 - 5*rk -: 5])
                            found_yellow = 1'b1;
                    end
                    result[ri][9 - 2*rj -: 2] = found_yellow ? 2'd1 : 2'd0;
                end
            end
        end
    end

    // =========================================================
    // Drawing / colour logic
    // =========================================================
    // A word row is "active" if any letter field is nonzero
    wire word_active = (words_in[row] != 32'd0);

    reg        square;
    reg [11:0] square_color;
    always @* begin
        square = word_active
              && (sx >= 127 + col * 79) && (sx <= 192 + 79 * col)
              && (sy >= 11 + 77 * row)  && (sy <= 75 + 77 * row);
            case (result[row][9 - col*2 -: 2])
                2'd2:    square_color = 12'h6A6;  // green
                2'd1:    square_color = 12'hDC7;  // yellow
                2'd0:    square_color = 12'h777;  // grey
                default: square_color = 12'hFFF;
            endcase
    end

    wire draw_letter = letter_pix && word_active;

    reg [3:0] paint_r, paint_g, paint_b;
    always @* begin
        paint_r = (draw_letter || board_pix) ? 4'h0 : square ? square_color[11:8] : 4'hF;
        paint_g = (draw_letter || board_pix) ? 4'h0 : square ? square_color[7:4]  : 4'hF;
        paint_b = (draw_letter || board_pix) ? 4'h0 : square ? square_color[3:0]  : 4'hF;
    end

    // =========================================================
    // SDL output registers (active on pixel-clock edge)
    // =========================================================
    always @(posedge clk_pix) begin
        sdl_sx <= sx;
        sdl_sy <= sy;
        sdl_de <= de;
        sdl_r  <= {2{paint_r}};   // 4-bit → 8-bit doubling
        sdl_g  <= {2{paint_g}};
        sdl_b  <= {2{paint_b}};
    end

endmodule
