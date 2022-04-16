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

	// 32 registers
	tri_state32 tri_a0(.out(data_readRegA), .in(32'b0), .en(readRegA_select[0]));
	tri_state32 tri_b0(.out(data_readRegB), .in(32'b0), .en(readRegB_select[0]));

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

		for(i=17; i < 32; i = i+1) begin: gen_reg2
			wire [31:0] read;
			wire en;
			and enable(en, write_select[i], ctrl_writeEnable);
			register32 register(.d(data_writeReg), .clk(clock), .q(read), .clr(ctrl_reset), .en(en));
			tri_state32 tri_a(.out(data_readRegA), .in(read), .en(readRegA_select[i]));
			tri_state32 tri_b(.out(data_readRegB), .in(read), .en(readRegB_select[i]));
		end
	endgenerate


	wire [31:0] read1;
	wire en1;
	and enable(en1, write_select[1], ctrl_writeEnable);
	register32 register1(.d(data_writeReg), .clk(clock), .q(word1), .clr(ctrl_reset), .en(en1));
	tri_state32 tri_a1(.out(data_readRegA), .in(word1), .en(readRegA_select[1]));
	tri_state32 tri_b1(.out(data_readRegB), .in(word1), .en(readRegB_select[1]));

	wire [31:0] read2;
	wire en2;
	and enable2(en2, write_select[2], ctrl_writeEnable);
	register32 register2(.d(data_writeReg), .clk(clock), .q(word2), .clr(ctrl_reset), .en(en2));
	tri_state32 tri_a2(.out(data_readRegA), .in(word2), .en(readRegA_select[2]));
	tri_state32 tri_b2(.out(data_readRegB), .in(word2), .en(readRegB_select[2]));

	wire [31:0] read3;
	wire en3;
	and enable3(en3, write_select[3], ctrl_writeEnable);
	register32 register3(.d(data_writeReg), .clk(clock), .q(word3), .clr(ctrl_reset), .en(en3));
	tri_state32 tri_a3(.out(data_readRegA), .in(word3), .en(readRegA_select[3]));
	tri_state32 tri_b3(.out(data_readRegB), .in(word3), .en(readRegB_select[3]));

	wire [31:0] read4;
	wire en4;
	and enable4(en4, write_select[4], ctrl_writeEnable);
	register32 register4(.d(data_writeReg), .clk(clock), .q(word4), .clr(ctrl_reset), .en(en4));
	tri_state32 tri_a4(.out(data_readRegA), .in(word4), .en(readRegA_select[4]));
	tri_state32 tri_b4(.out(data_readRegB), .in(word4), .en(readRegB_select[4]));

	wire [31:0] read5;
	wire en5;
	and enable5(en5, write_select[5], ctrl_writeEnable);
	register32 register5(.d(data_writeReg), .clk(clock), .q(word5), .clr(ctrl_reset), .en(en5));
	tri_state32 tri_a5(.out(data_readRegA), .in(word5), .en(readRegA_select[5]));
	tri_state32 tri_b5(.out(data_readRegB), .in(word5), .en(readRegB_select[5]));

	wire [31:0] read6;
	wire en6;
	and enable6(en6, write_select[6], ctrl_writeEnable);
	register32 register6(.d(data_writeReg), .clk(clock), .q(word6), .clr(ctrl_reset), .en(en6));
	tri_state32 tri_a6(.out(data_readRegA), .in(word6), .en(readRegA_select[6]));
	tri_state32 tri_b6(.out(data_readRegB), .in(word6), .en(readRegB_select[6]));

	// letter
	wire [31:0] read15;
	register32 register15(.d(letter), .clk(clock), .q(read15), .clr(ctrl_reset), .en(letter_en));
	tri_state32 tri_a15(.out(data_readRegA), .in(read15), .en(readRegA_select[15]));
	tri_state32 tri_b15(.out(data_readRegB), .in(read15), .en(readRegB_select[15]));
	// actual
	wire [31:0] read16;
	register32 register16(.d(actual), .clk(clock), .q(read16), .clr(ctrl_reset), .en(actual_en));
	tri_state32 tri_a16(.out(data_readRegA), .in(read16), .en(readRegA_select[16]));
	tri_state32 tri_b16(.out(data_readRegB), .in(read16), .en(readRegB_select[16]));


endmodule
