`timescale 1ns / 1ps
/**
 * 
 * READ THIS DESCRIPTION:
 *
 * This is the Wrapper module that will serve as the header file combining your processor, 
 * RegFile and Memory elements together.
 *
 * This file will be used to generate the bitstream to upload to the FPGA.
 * We have provided a sibling file, Wrapper_tb.v so that you can test your processor's functionality.
 * 
 * We will be using our own separate Wrapper_tb.v to test your code. You are allowed to make changes to the Wrapper files 
 * for your own individual testing, but we expect your final processor.v and memory modules to work with the 
 * provided Wrapper interface.
 * 
 * Refer to Lab 5 documents for detailed instructions on how to interface 
 * with the memory elements. Each imem and dmem modules will take 12-bit 
 * addresses and will allow for storing of 32-bit values at each address. 
 * Each memory module should receive a single clock. At which edges, is 
 * purely a design choice (and thereby up to you). 
 * 
 * You must change line 36 to add the memory file of the test you created using the assembler
 * For example, you would add sample inside of the quotes on line 38 after assembling sample.s
 *
 **/

module Wrapper (
	input clock,
	input reset,
	output vga_hsync,
	output vga_vsync,
	output [3:0] vga_r,
	output [3:0] vga_g,
	output [3:0] vga_b,
	input start_game,
	inout ps2_clk,
	inout ps2_data
);

	wire rwe, mwe;
	wire[4:0] rd, rs1, rs2;
	wire[31:0] instAddr, instData, 
		rData, regA, regB,
		memAddr, memDataIn, memDataOut;


	// ADD YOUR MEMORY FILE HERE
	localparam INSTR_FILE = "C:/Users/rdl30/final-project-team-12/memfiles/main";
	localparam WORDS_DEPTH = 32 * 12947;
	
	// Main Processing Unit
	processor CPU(.clock(clock), .reset(reset), 
								
		// ROM
		.address_imem(instAddr), .q_imem(instData),
									
		// Regfile
		.ctrl_writeEnable(rwe),     .ctrl_writeReg(rd),
		.ctrl_readRegA(rs1),     .ctrl_readRegB(rs2), 
		.data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB),
									
		// RAM
		.wren(mwe), .address_dmem(memAddr), 
		.data(memDataIn), .q_dmem(memDataOut)); 
	
	// Instruction Memory (ROM)
	ROM #(.MEMFILE({INSTR_FILE, ".mem"}))
	InstMem(.clk(clock), 
		.addr(instAddr[11:0]), 
		.dataOut(instData));
	
	wire [31:0] word1, word2, word3, word4, word5, word6;

	wire[11:0] randomNumber;
	reg[11:0] randNumb;
	
    lfsr lfsr(.clk(clock), .rst(reset), .randNum(randomNumber));
	reg start_game_old;
	initial begin
		randNumb = 0;
	end

	reg start;

	always @(posedge clock) begin
		if(start_game && start_game_old != start_game) begin
			randNumb <= randomNumber;
			start <= 1'b1;
		end
		start_game_old <= start_game;
	end
	wire [31:0] actual;
	read_words read_words(.clk(clock), .randAddress(randNumb), .word(actual));

	wire [6:0] ascii0, ascii1;
	wire [31:0] letter;
	assign letter = ascii0 - 65 + {1'b1, 31'b0};
	wire letter_ready;

	Keyboard_input kbin(.clk(clock), .ps2_clk(ps2_clk), .ps2_data(ps2_data), .ascii_val0(ascii0), .ascii_val1(ascii1), .letter_ready); 

	// Register File
	regfile RegisterFile(.clock(clock), 
		.ctrl_writeEnable(rwe), .ctrl_reset(reset), 
		.ctrl_writeReg(rd),
		.ctrl_readRegA(rs1), .ctrl_readRegB(rs2), 
		.data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB),
		.letter(letter), .letter_en(letter_ready), .actual(actual), .actual_en(start),
		.word1, .word2, .word3, .word4, .word5, .word6);

	// reg [31:0] words_in [5:0];
	// always @* begin
	// 	words_in[0] = word1;
	// 	words_in[1] = word2;
	// 	words_in[2] = word3;
	// 	words_in[3] = word4;
	// 	words_in[4] = word5;
	// 	words_in[5] = word6;
	// end
						
	// Processor Memory (RAM)
	RAM #(.MEMFILE("C:/Users/rdl30/final-project-team-12/memfiles/words.mem"), .READ_HEX(0), .DEPTH(WORDS_DEPTH), .ADDRESS_WIDTH(19))
	ProcMem(.clk(clock), 
		.wEn(mwe), 
		.addr(memAddr[18:0]), 
		.dataIn(memDataIn), 
		.dataOut(memDataOut));

	artix_wordle display(.clk(clock), .reset(reset), .word1, .word2, .word3, .word4, .word5, .word6, .vga_hsync(vga_hsync), .vga_vsync(vga_vsync), .vga_r, .vga_g, .vga_b);
    ila_0 ila_0(.clk(clock), .probe0(letter), .probe1(letter_ready));
endmodule
