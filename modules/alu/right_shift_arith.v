module right_shift_arith (
    out, in, shamt
);

    input [31:0] in;
    input [4:0] shamt;
    output [31:0] out;

    wire [31:0] shift16;
    assign shift16[31:0] = {{16{in[31]}}, in[31:16]};
    wire [31:0] step1;
    mux_2 s1(step1, shamt[4], in, shift16);

    wire [31:0] shift8;
    // assign shift8 = {step1[23:0], {8'b0}};
    assign shift8 = {{8{step1[31]}}, step1[31:8]};
    wire [31:0] step2;
    mux_2 s2(step2, shamt[3], step1, shift8);

    wire [31:0] shift4;
    // assign shift4 = {step2[27:0], {4'b0}};
    assign shift4 = {{4{step2[31]}}, step2[31:4]};
    wire [31:0] step3;
    mux_2 s3(step3, shamt[2], step2, shift4);

    wire [31:0] shift2;
    // assign shift2 = {step3[29:0], {2'b0}};
    assign shift2 = {{2{step3[31]}}, step3[31:2]};
    wire [31:0] step4;
    mux_2 s4(step4, shamt[1], step3, shift2);

    wire [31:0] shift1;
    // assign shift1 = {step4[30:0], {1'b0}};
    assign shift1 = {{1{step4[31]}}, step4[31:1]};
    mux_2 s5(out, shamt[0], step4, shift1);

endmodule