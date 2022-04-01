module register32(d, clk, q, clr, en);
    // en is write enable
    input clk, clr, en;
    input [31:0] d;
    output [31:0] q;
    
    genvar j;
    generate
        for(j=0; j<32; j=j+1) begin: loop_dff
           dffe_ref dff(.q(q[j]), .d(d[j]), .clk(clk), .en(en), .clr(clr));
        end
    endgenerate

endmodule 
