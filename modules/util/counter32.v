module counter32(q, T, clk, reset);
    input T, clk, reset;
    output [4:0] q;

    tff tff0(.q(q[0]), .T(T), .clk(clk), .clr(reset));

    tff tff1(.q(q[1]), .T(q[0]), .clk(clk), .clr(reset));

    wire q01;
    and q01(q01, q[0], q[1]);

    tff tff2(.q(q[2]), .T(q01), .clk(clk), .clr(reset));

    wire q012;
    and q012(q012, q01, q[2]);

    tff tff3(.q(q[3]), .T(q012), .clk(clk), .clr(reset));

    wire q0123;
    and q0123(q0123, q012, q[3]);
    tff tff4(.q(q[4]), .T(q0123), .clk(clk), .clr(reset));

endmodule