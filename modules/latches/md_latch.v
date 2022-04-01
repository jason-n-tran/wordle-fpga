module md_latch(A_in, A_out, B_in, B_out, inst_in, inst_out, rdy, is_running, clk, en, clr);
    // en is write enable
    input clk, clr, en;
    input [31:0] A_in, B_in, inst_in;
    output [31:0] A_out, B_out, inst_out;
    input rdy;
    output is_running;
    
    register32 md_A_reg(.d(A_in), .clk(clk), .q(A_out), .clr(clr), .en(en));
    register32 md_B_reg(.d(B_in), .clk(clk), .q(B_out), .clr(clr), .en(en));
    register32 md_inst_reg(.d(inst_in), .clk(clk), .q(inst_out), .clr(clr), .en(en));
    dffe_ref dff_run(.q(is_running), .d(1'b1), .clk(clk), .en(en), .clr(rdy));
endmodule 
