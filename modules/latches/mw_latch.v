module mw_latch(inst_out, O_out, D_out, inst_in, O_in, D_in, ovf_in, ovf_out, clk, en, clr);
    // en is write enable
    input clk, clr, en, ovf_in;
    input [31:0] inst_in, O_in, D_in;
    output [31:0] inst_out, O_out, D_out;
    output ovf_out;

    register32 mw_inst_reg(.d(inst_in), .clk(clk), .q(inst_out), .clr(clr), .en(en));
    register32 mw_O_reg(.d(O_in), .clk(clk), .q(O_out), .clr(clr), .en(en));
    register32 mw_D_reg(.d(D_in), .clk(clk), .q(D_out), .clr(clr), .en(en));
    dffe_ref dff_ovf(.q(ovf_out), .d(ovf_in), .clk(clk), .en(en), .clr(clr));
endmodule 
