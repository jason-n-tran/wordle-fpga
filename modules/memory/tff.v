module tff (q, T, clk, clr);
    input clk, rest, T, clr;
    output q;
    wire w;
    xor xor1(w, T, q);
    dffe_ref dff(.q(q), .d(w), .clk(clk), .en(1'b1), .clr(clr));
endmodule