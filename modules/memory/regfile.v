module regfile (
	clock,
	ctrl_writeEnable, ctrl_reset, ctrl_writeReg,
	ctrl_readRegA, ctrl_readRegB, data_writeReg,
	data_readRegA, data_readRegB,
	letter, letter_en,
	actual, actual_en,
	word1, word2, word3, word4, word5, word6
);

	input clock, ctrl_writeEnable, ctrl_reset, letter_en, actual_en;
	input [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	input [31:0] data_writeReg, letter, actual;

	output [31:0] data_readRegA, data_readRegB;
	output [31:0] word1, word2, word3, word4, word5, word6;

	wire [31:0] write_select;
	decoder_32 write_decoder(.out(write_select), .in(ctrl_writeReg));

	wire [31:0] readRegA_select;
	decoder_32 regA_decoder(.out(readRegA_select), .in(ctrl_readRegA));

	wire [31:0] readRegB_select;
	decoder_32 regB_decoder(.out(readRegB_select), .in(ctrl_readRegB));

	// R0: hardwired zero
	tri_state32 tri_a0(.out(data_readRegA), .in(32'b0), .en(readRegA_select[0]));
	tri_state32 tri_b0(.out(data_readRegB), .in(32'b0), .en(readRegB_select[0]));

	// R1-R6: general-purpose working registers (mid, left, right, guess, search, search_res)
	genvar i;
	generate
		for(i=1; i < 7; i = i+1) begin: gen_reg1
			wire [31:0] read;
			wire en;
			and enable(en, write_select[i], ctrl_writeEnable);
			register32 register(.d(data_writeReg), .clk(clock), .q(read), .clr(ctrl_reset), .en(en));
			tri_state32 tri_a(.out(data_readRegA), .in(read), .en(readRegA_select[i]));
			tri_state32 tri_b(.out(data_readRegB), .in(read), .en(readRegB_select[i]));
		end
	endgenerate

	// R7-R12: word1-word6 (game word outputs for display)
	wire en7;
	and enable7(en7, write_select[7], ctrl_writeEnable);
	register32 register7(.d(data_writeReg), .clk(clock), .q(word1), .clr(ctrl_reset), .en(en7));
	tri_state32 tri_a7(.out(data_readRegA), .in(word1), .en(readRegA_select[7]));
	tri_state32 tri_b7(.out(data_readRegB), .in(word1), .en(readRegB_select[7]));

	wire en8;
	and enable8(en8, write_select[8], ctrl_writeEnable);
	register32 register8(.d(data_writeReg), .clk(clock), .q(word2), .clr(ctrl_reset), .en(en8));
	tri_state32 tri_a8(.out(data_readRegA), .in(word2), .en(readRegA_select[8]));
	tri_state32 tri_b8(.out(data_readRegB), .in(word2), .en(readRegB_select[8]));

	wire en9;
	and enable9(en9, write_select[9], ctrl_writeEnable);
	register32 register9(.d(data_writeReg), .clk(clock), .q(word3), .clr(ctrl_reset), .en(en9));
	tri_state32 tri_a9(.out(data_readRegA), .in(word3), .en(readRegA_select[9]));
	tri_state32 tri_b9(.out(data_readRegB), .in(word3), .en(readRegB_select[9]));

	wire en10;
	and enable10(en10, write_select[10], ctrl_writeEnable);
	register32 register10(.d(data_writeReg), .clk(clock), .q(word4), .clr(ctrl_reset), .en(en10));
	tri_state32 tri_a10(.out(data_readRegA), .in(word4), .en(readRegA_select[10]));
	tri_state32 tri_b10(.out(data_readRegB), .in(word4), .en(readRegB_select[10]));

	wire en11;
	and enable11(en11, write_select[11], ctrl_writeEnable);
	register32 register11(.d(data_writeReg), .clk(clock), .q(word5), .clr(ctrl_reset), .en(en11));
	tri_state32 tri_a11(.out(data_readRegA), .in(word5), .en(readRegA_select[11]));
	tri_state32 tri_b11(.out(data_readRegB), .in(word5), .en(readRegB_select[11]));

	wire en12;
	and enable12(en12, write_select[12], ctrl_writeEnable);
	register32 register12(.d(data_writeReg), .clk(clock), .q(word6), .clr(ctrl_reset), .en(en12));
	tri_state32 tri_a12(.out(data_readRegA), .in(word6), .en(readRegA_select[12]));
	tri_state32 tri_b12(.out(data_readRegB), .in(word6), .en(readRegB_select[12]));

	// R13-R14: general-purpose (letter_count, guess_count)
	generate
		for(i=13; i < 15; i = i+1) begin: gen_reg_mid
			wire [31:0] read;
			wire en;
			and enable(en, write_select[i], ctrl_writeEnable);
			register32 register(.d(data_writeReg), .clk(clock), .q(read), .clr(ctrl_reset), .en(en));
			tri_state32 tri_a(.out(data_readRegA), .in(read), .en(readRegA_select[i]));
			tri_state32 tri_b(.out(data_readRegB), .in(read), .en(readRegB_select[i]));
		end
	endgenerate

	// R15: letter — writable by external keyboard (letter_en) OR by processor
	// Processor write allows the assembly to clear R15 after reading a letter.
	wire [31:0] read15;
	wire en15_proc;
	and enable15_proc(en15_proc, write_select[15], ctrl_writeEnable);
	wire        en15 = en15_proc | letter_en;
	wire [31:0] d15  = letter_en ? letter : data_writeReg;
	register32 register15(.d(d15), .clk(clock), .q(read15), .clr(ctrl_reset), .en(en15));
	tri_state32 tri_a15(.out(data_readRegA), .in(read15), .en(readRegA_select[15]));
	tri_state32 tri_b15(.out(data_readRegB), .in(read15), .en(readRegB_select[15]));

	// R16: actual (target word, written by external actual_en signal)
	wire [31:0] read16;
	register32 register16(.d(actual), .clk(clock), .q(read16), .clr(ctrl_reset), .en(actual_en));
	tri_state32 tri_a16(.out(data_readRegA), .in(read16), .en(readRegA_select[16]));
	tri_state32 tri_b16(.out(data_readRegB), .in(read16), .en(readRegB_select[16]));

	// R17-R31: general-purpose
	generate
		for(i=17; i < 32; i = i+1) begin: gen_reg2
			wire [31:0] read;
			wire en;
			and enable(en, write_select[i], ctrl_writeEnable);
			register32 register(.d(data_writeReg), .clk(clock), .q(read), .clr(ctrl_reset), .en(en));
			tri_state32 tri_a(.out(data_readRegA), .in(read), .en(readRegA_select[i]));
			tri_state32 tri_b(.out(data_readRegB), .in(read), .en(readRegB_select[i]));
		end
	endgenerate

endmodule
