module cla_block8(out, c, g_out, p_out, in0, in1, cin);
    // 8 bit cla top level block
    input [7:0] in0, in1;
    input cin;
    output [7:0] out;
    output g_out, p_out;
    
    wire pc;
    wire [7:0] g, p, h , pp;
    output [7:0] c;
    assign c[0] = cin;
    wire p0c0, p1g0, p1p0c0, p2g1, p2p1g0, p2p1p0c0;
    wire p3g2, p3p2g1, p3p2p1g0, p3p2p1p0c0, p4g3, p4p3g2, p4p3p2g1, p4p3p2p1g0, p4p3p2p1p0c0;
    wire p5g4, p5p4g3, p5p4p3g2, p5p4p3p2g1, p5p4p3p2p1g0, p5p4p3p2p1p0c0;
    wire p6g5, p6p5g4, p6p5p4g3, p6p5p4p3g2, p6p5p4p3p2g1, p6p5p4p3p2p1g0, p6p5p4p3p2p1p0c0;
    wire p7g6, p7p6g5, p7p6p5g4, p7p6p5p4g3, p7p6p5p4p3g2, p7p6p5p4p3p2g1, p7p6p5p4p3p2p1g0, p7p6p5p4p3p2p1p0c0;

    // p
    or p0(p[0], in0[0], in1[0]);
    or p1(p[1], in0[1], in1[1]);
    or p2(p[2], in0[2], in1[2]);
    or p3(p[3], in0[3], in1[3]);
    or p4(p[4], in0[4], in1[4]);
    or p5(p[5], in0[5], in1[5]);
    or p6(p[6], in0[6], in1[6]);
    or p7(p[7], in0[7], in1[7]);
    // g
    and g0(g[0], in0[0], in1[0]);
    and g1(g[1], in0[1], in1[1]);
    and g2(g[2], in0[2], in1[2]);
    and g3(g[3], in0[3], in1[3]);
    and g4(g[4], in0[4], in1[4]);
    and g5(g[5], in0[5], in1[5]);
    and g6(g[6], in0[6], in1[6]);
    and g7(g[7], in0[7], in1[7]);

    // P_
    and p(p_out, p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]);
    
    and h0(h[0], g[0], p[7], p[6], p[5], p[4], p[3], p[2], p[1]);
    and h1(h[1], g[1], p[7], p[6], p[5], p[4], p[3], p[2]);
    and h2(h[2], g[2], p[7], p[6], p[5], p[4], p[3]);
    and h3(h[3], g[3], p[7], p[6], p[5], p[4]);
    and h4(h[4], g[4], p[7], p[6], p[5]);
    and h5(h[5], g[5], p[7], p[6]);
    and h6(h[6], g[6], p[7]);
    assign h[7] = g[7];

    // G_
    or g(g_out, h[7], h[6], h[5], h[4], h[3], h[2], h[1], h[0]);

    // and g0c0(g0c0, p[0], c0);
    // or c8(c8, g[0], p0c0);

    // sum
    // and p0(p0, p[7:0]);

    and p0c0(p0c0, p[0], cin);
    or c1(c[1], g[0], p0c0);

    and p1g0(p1g0, p[1],g[0]);
    and p1p0c0(p1p0c0, p[1], p[0], cin);
    or c2(c[2], g[1], p1g0, p1p0c0);

    and p2g1(p2g1, p[2], g[1]);
    and p2p1g0(p2p1g0, p[2], p[1],g[0]);
    and p2p1p0c0(p2p1p0c0, p[2], p[1], p[0], cin);
    or c3(c[3], g[2], p2g1, p2p1g0, p2p1p0c0);

    and p3g2(p3g2, p[3], g[2]);
    and p3p2g1(p3p2g1, p[3], p[2], g[1]);
    and p3p2p1g0(p3p2p1g0, p[3], p[2], p[1], g[0]);
    and p3p2p1p0c0(p3p2p1p0c0, p[3], p[2], p[1], p[0], cin);
    or c4(c[4], g[3], p3g2, p3p2g1, p3p2p1g0, p3p2p1p0c0);

    and p4g3(p4g3, p[4], g[3]);
    and p4p3g2(p4p3g2, p[4], p[3], g[2]);
    and p4p3p2g1(p4p3p2g1, p[4], p[3], p[2], g[1]);
    and p4p3p2p1g0(p4p3p2p1g0, p[4], p[4], p[3], p[2], p[1],g[0]);
    and p4p3p2p1p0c0(p4p3p2p1p0c0, p[4], p[3], p[2], p[1], p[0], cin);
    or c5(c[5], g[4], p4g3, p4p3g2, p4p3p2g1, p4p3p2p1g0, p4p3p2p1p0c0);

    and p5g4(p5g4, p[5], g[4]);
    and p5p4g3(p5p4g3, p[5],p[4], g[3]);
    and p5p4p3g2(p5p4p3g2, p[5],p[4], p[3], g[2]);
    and p5p4p3p2g1(p5p4p3p2g1, p[5],p[4], p[3], p[2], g[1]);
    and p5p4p3p2p1g0(p5p4p3p2p1g0, p[5],p[4], p[4], p[3], p[2], p[1],g[0]);
    and p5p4p3p2p1p0c0(p5p4p3p2p1p0c0, p[5],p[4], p[3], p[2], p[1], p[0], cin);
    or c6(c[6], g[5], p5g4, p5p4g3, p5p4p3g2, p5p4p3p2g1, p5p4p3p2p1g0, p5p4p3p2p1p0c0);

    and p6g5(p6g5, p[6], g[5]);
    and p6p5g4(p6p5g4, p[6], p[5], g[4]);
    and p6p5p4g3(p6p5p4g3, p[6], p[5],p[4], g[3]);
    and p6p5p4p3g2(p6p5p4p3g2, p[6], p[5],p[4], p[3], g[2]);
    and p6p5p4p3p2g1(p6p5p4p3p2g1, p[6], p[5],p[4], p[3], p[2], g[1]);
    and p6p5p4p3p2p1g0(p6p5p4p3p2p1g0, p[6], p[5],p[4], p[4], p[3], p[2], p[1],g[0]);
    and p6p5p4p3p2p1p0c0(p6p5p4p3p2p1p0c0, p[6], p[5],p[4], p[3], p[2], p[1], p[0], cin);
    or c7(c[7], g[6], p6g5, p6p5g4, p6p5p4g3, p6p5p4p3g2, p6p5p4p3p2g1, p6p5p4p3p2p1g0, p6p5p4p3p2p1p0c0);

    // and p7g6(p7g6, p[7], g[6]);
    // and p7p6g5(p7p6g5, p[7], p[6], g[5]);
    // and p7p6p5g4(p7p6p5g4, p[7], p[6], p[5], g[4]);
    // and p7p6p5p4g3(p7p6p5p4g3, p[7], p[6], p[5],p[4], g[3]);
    // and p7p6p5p4p3g2(p7p6p5p4p3g2, p[7], p[6], p[5],p[4], p[3], g[2]);
    // and p7p6p5p4p3p2g1(p7p6p5p4p3p2g1, p[7], p[6], p[5],p[4], p[3], p[2], g[1]);
    // and p7p6p5p4p3p2p1g0(p7p6p5p4p3p2p1g0, p[7], p[6], p[5],p[4], p[4], p[3], p[2], p[1],g[0]);
    // and p7p6p5p4p3p2p1p0c0(p7p6p5p4p3p2p1p0c0, p[7], p[6], p[5],p[4], p[3], p[2], p[1], p[0], c[0));

    xor sum0(out[0], in0[0], in1[0], cin);
    xor sum1(out[1], in0[1], in1[1], c[1]);
    xor sum2(out[2], in0[2], in1[2], c[2]);
    xor sum3(out[3], in0[3], in1[3], c[3]);
    xor sum4(out[4], in0[4], in1[4], c[4]);
    xor sum5(out[5], in0[5], in1[5], c[5]);
    xor sum6(out[6], in0[6], in1[6], c[6]);
    xor sum7(out[7], in0[7], in1[7], c[7]);

endmodule