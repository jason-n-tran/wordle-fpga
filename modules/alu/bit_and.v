module bit_and(out, in0, in1);
    input select;
    input [31:0] in0, in1;
    output [31:0] out;

    // and a1(out, in0, in1);
    // integer i;
    and and32 [31:0] (out, in0, in1);
endmodule