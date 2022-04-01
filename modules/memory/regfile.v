module regfile (
	clock,
	ctrl_writeEnable, ctrl_reset, ctrl_writeReg,
	ctrl_readRegA, ctrl_readRegB, data_writeReg,
	data_readRegA, data_readRegB
);

	input clock, ctrl_writeEnable, ctrl_reset;
	input [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	input [31:0] data_writeReg;

	output [31:0] data_readRegA, data_readRegB;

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
		for(i=1; i < 32; i = i+1) begin: gen_reg
			wire [31:0] read;
			wire en;
			and enable(en, write_select[i], ctrl_writeEnable);
			register32 register(.d(data_writeReg), .clk(clock), .q(read), .clr(ctrl_reset), .en(en));
			tri_state32 tri_a(.out(data_readRegA), .in(read), .en(readRegA_select[i]));
			tri_state32 tri_b(.out(data_readRegB), .in(read), .en(readRegB_select[i]));
		end
	endgenerate


endmodule
