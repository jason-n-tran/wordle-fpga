module register64(d, clk, q, clr, en);
    // en is write enable
    input clk, clr, en;
    input [63:0] d;
    output [63:0] q;
    
    genvar j;
    generate
        for(j=0; j<64; j=j+1) begin: loop_dff
           dffe_ref dff(.q(q[j]), .d(d[j]), .clk(clk), .en(en), .clr(clr));
        end
    endgenerate

endmodule 
