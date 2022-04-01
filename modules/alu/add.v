module add (
    out, c32, c31, in0, in1, c0
);
    input [31:0] in0, in1;
    input c0;
    output [31:0] out;
    output c32, c31;

    wire [3:0] g, p;
    wire c8, c16, c24, c32;
    wire p0c0, p1g0, p1p0c0, p2g1, p2p1g0, p2p1p0c0;
    wire p3g2, p3p2g1, p3p2p1g0, p3p2p1p0c0;
    wire [7:0] c31_24;


    cla_block8 block0(.out(out[7:0]), .g_out(g[0]), .p_out(p[0]), .in0(in0[7:0]), .in1(in1[7:0]), .cin(c0));
    and p0c0(p0c0, p[0], c0);
    or c8(c8, g[0], p0c0);
    
    cla_block8 block1(.out(out[15:8]), .g_out(g[1]), .p_out(p[1]), .in0(in0[15:8]), .in1(in1[15:8]), .cin(c8));
    and p1g0(p1g0, p[1],g[0]);
    and p1p0c0(p1p0c0, p[1], p[0], c0);
    or c16(c16, g[1], p1g0, p1p0c0);
    
    cla_block8 block2(.out(out[23:16]), .g_out(g[2]), .p_out(p[2]), .in0(in0[23:16]), .in1(in1[23:16]), .cin(c16));
    and p2g1(p2g1, p[2], g[1]);
    and p2p1g0(p2p1g0, p[2], p[1],g[0]);
    and p2p1p0c0(p2p1p0c0, p[2], p[1],p[0],c0);
    or c24(c24, g[2], p2g1, p2p1g0, p2p1p0c0);

    cla_block8 block3(.out(out[31:24]), .c(c31_24), .g_out(g[3]), .p_out(p[3]), .in0(in0[31:24]), .in1(in1[31:24]), .cin(c24));
    and p3g2(p3g2, p[3], g[2]);
    and p3p2g1(p3p2g1, p[3], p[2], g[1]);
    and p3p2p1g0(p3p2p1g0, p[3], p[2], p[1], g[0]);
    and p3p2p1p0c0(p3p2p1p0c0, p[3], p[2], p[1], p[0], c0);
    or c32(c32, g[3], p3g2, p3p2g1, p3p2p1g0, p3p2p1p0c0);

    assign c31 = c31_24[7];


endmodule