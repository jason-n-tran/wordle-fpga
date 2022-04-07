module lfsr
   (
    input             clk,
    input rst,
   output[11:0] randNum
    );
   wire w0, w1, w2, w3, w4, w5, w6, w7, w8, w9, w10, w11, w12, w13, w14;

   dffe_ref dff0(w0, w14|rst, clk, 1'b1, 1'b0);
   dffe_ref dff1(w1, w0, clk, 1'b1, 1'b0);
   dffe_ref dff2(w2, w1, clk, 1'b1, 1'b0);
   dffe_ref dff3(w3, w2, clk, 1'b1, 1'b0);
   dffe_ref dff4(w4, w3, clk, 1'b1, 1'b0);
   dffe_ref dff5(w5, w4, clk, 1'b1, 1'b0);
   dffe_ref dff6(w6, w5, clk, 1'b1, 1'b0);
   dffe_ref dff7(w7, w6, clk, 1'b1, 1'b0);
   dffe_ref dff8(w8, w7, clk, 1'b1, 1'b0);
   dffe_ref dff9(w9, w8, clk, 1'b1, 1'b0);
   dffe_ref dff10(w10, w9, clk, 1'b1, 1'b0);
   dffe_ref dff11(w11, w10, clk, 1'b1, 1'b0);
   xor(w12, w11, w10);
   xor(w13, w12, w9);
   xor(w14, w13, w3);
   assign randNum = {w11, w10, w9, w8, w7, w6, w5, w4, w3, w2, w1, w0};

endmodule