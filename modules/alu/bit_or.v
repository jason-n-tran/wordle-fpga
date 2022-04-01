module bit_or(out, in0, in1);
    input select;
    input [31:0] in0, in1;
    output [31:0] out;

    or or32 [31:0] (out, in0, in1);
endmodule