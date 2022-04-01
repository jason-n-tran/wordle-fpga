module fd_latch(PC_out, inst_out, PC_in, inst_in, clk, en, clr);
    // en is write enable
    input clk, clr, en;
    input [31:0] PC_in, inst_in;
    output [31:0] PC_out, inst_out;
    
    register32 fd_PC_reg(.d(PC_in), .clk(clk), .q(PC_out), .clr(clr), .en(en));
    register32 fd_inst_reg(.d(inst_in), .clk(clk), .q(inst_out), .clr(clr), .en(en));
endmodule 
