module mult(A, B, clk, count, prod, overflow);
    // modified booth's multiplier
    input [31:0] A, B; //A is multiplicand, B is multiplier
    input [4:0] count;
    input clk;
    output [31:0] prod;
    output overflow;

    // init is initial state of register, prodmult is intermediate steps, inp decides which to input into reg_prod based on count
    wire signed [64:0] init, prodmult_prev, prodmult, inp;
    assign init[0] = 1'b0; // helper bit for Booth's
    assign init[32:1] = B[31:0];
    assign init[64:33] = 32'b0;
    assign inp = (!count[0] && !count[1] && !count[2] && !count[3] && !count[4]) ? init : prodmult_prev >>> 2;

    register_prod reg_prod(.d(inp), .q(prodmult), .clk(clk), .clr(1'b0), .en(1'b1));

    wire doNothing, shift, add;

    assign doNothing = (!prodmult[2] && !prodmult[1] && !prodmult[0]) || (prodmult[2] && prodmult[1] && prodmult[0]);
    assign shift = (prodmult[2] && !prodmult[1] && !prodmult[0]) || (!prodmult[2] && prodmult[1] && prodmult[0]);
    assign add = !prodmult[2]; // 000 -> do nothing, 001, 010, 011 add


    wire [31:0] shifted, multiplicand, sum, addend;
    assign multiplicand = doNothing ? 32'b0 : A;
    assign shifted = multiplicand <<< 1;
    assign addend = add ? (shift ? shifted : multiplicand) : (shift ? ~shifted : ~multiplicand); // invert add
    // assign addend = add ? (shift ? shiftA : A) : (shift ? ~shiftA : ~A); // invert add

    add adder(.out(sum), .in0(prodmult[64:33]), .in1(addend), .c0(!add)); // carry in 1 for subtraction

    assign prodmult_prev[64:33] = sum;
    assign prodmult_prev[32:0] = prodmult[32:0];
    assign prod = prodmult[32:1];

    wire left_all_zeros = ~|prodmult[64:32];    // all ones in left 32 bits and msb of product
    wire left_all_ones = &prodmult[64:32];      // all zeroes in left 32 bits and msb of product
    nor nor0(sign_overflow, left_all_zeros, left_all_ones);
    wire max_neg_overflow = A[31] && B[31] && prod[31]; // neg A and neg B should produce a positive product
    or overflow(overflow, sign_overflow, max_neg_overflow);

endmodule