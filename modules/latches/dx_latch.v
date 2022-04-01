module dx_latch(PC_out, inst_out, A_out, B_out, PC_in, inst_in, A_in, B_in, clk, en, clr);
    // en is write enable
    input clk, clr, en;
    input [31:0] PC_in, inst_in, A_in, B_in;
    output [31:0] PC_out, inst_out, A_out, B_out;
    
    register32 dx_PC_reg(.d(PC_in), .clk(clk), .q(PC_out), .clr(clr), .en(en));
    register32 dx_inst_reg(.d(inst_in), .clk(clk), .q(inst_out), .clr(clr), .en(en));
    register32 dx_A_reg(.d(A_in), .clk(clk), .q(A_out), .clr(clr), .en(en));
    register32 dx_B_reg(.d(B_in), .clk(clk), .q(B_out), .clr(clr), .en(en));
endmodule 
