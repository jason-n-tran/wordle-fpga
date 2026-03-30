module div(A, B, clk, count, quotient, error);
    // A/B (A is the dividend, B is the divisor)
    input[31:0] A, B;
    input clk;
    input[5:0] count;
    output[31:0] quotient;
    output error;

    wire negA, negB;
    assign negA = A[31];
    assign negB = B[31];

    wire [31:0] posA, posB;
    add absA(.out(posA), .in0(negA ? ~A : A), .in1(32'b0), .c0(negA));
    add absB(.out(posB), .in0(negB ? ~B : B), .in1(32'b0), .c0(negB));

    // init is initial state of register, prodmult is intermediate steps, inp decides which to input into reg_prod based on count
    wire signed [63:0] init, RQ_next, RQ, inp;
    assign init[63:32] = 1'b0; // Initialize A
    assign init[31:0]  = posA;
    assign inp = (!count[0] && !count[1] && !count[2] && !count[3] && !count[4] && !count[5]) ? init <<< 1: RQ_next <<< 1;

    register64 reg_div(.d(inp), .q(RQ), .clk(clk), .clr(1'b0), .en(1'b1));
    
    wire do_add;
    assign do_add = RQ[63];
    wire [31:0] sum, prev_sum, addend; // new R
    assign addend = do_add ? posB : ~posB;

    add adder(.out(sum), .in0(RQ[63:32]), .in1(addend), .c0(!do_add));
    add prev_adder(.out(prev_sum), .in0(sum), .in1(posB), .c0(1'b0));
    wire signR = sum[31];
    assign RQ_next[0] = signR ? 1'b0 : 1'b1;
    wire lsb = signR ? 1'b0 : 1'b1;

    assign RQ_next[63:32] = (count[5] && !count[4] && !count[3] && !count[2] && !count[1] && !count[0] && signR) ? prev_sum : sum;
    assign RQ_next[31:1] = RQ[31:1];
    wire [31:0] abs_quotient, neg_quotient;
    assign abs_quotient = RQ_next[31:0];
    wire is_neg = negA ^ negB;
    add final_inst(.out(quotient), .in0(is_neg ? ~abs_quotient : abs_quotient), .in1(32'b0), .c0(is_neg));
    
    wire [31:0] remainder = RQ_next[63:32];
    assign error = ~|B[31:0]; 

endmodule