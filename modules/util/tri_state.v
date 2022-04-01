module tri_state(out, in, en);
    input in;
    input en;
    output out;
    assign out = en ? in : 1'bz;
endmodule