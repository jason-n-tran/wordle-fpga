module counter64(q, T, clk, reset);
    input T, clk, reset;
    output [5:0] q;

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

    wire q01234;
    and q01234(q01234, q0123, q[4]);
    tff tff5(.q(q[5]), .T(q01234), .clk(clk), .clr(reset));

endmodule