module tff (q, T, clk, clr, en);
    input clk, T, clr, en;
    output q;
    wire w;
    xor xor1(w, T, q);
    dffe_ref dff(.q(q), .d(w), .clk(clk), .en(en), .clr(clr));
endmodule
