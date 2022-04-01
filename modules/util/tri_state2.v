module tri_state2(out, in, en);
    input [1:0] in;
    input en;
    output [1:0] out;
    assign out = en ? in : 2'bz;
endmodule