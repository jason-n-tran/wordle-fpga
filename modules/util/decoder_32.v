module decoder_32(out, in);
    input[4:0] in;
    output[31:0] out;


    wire[4:0] nn;
    not notin0(nn[0], in[0]);
    not notin1(nn[1], in[1]);
    not notin2(nn[2], in[2]);
    not notin3(nn[3], in[3]);
    not notin4(nn[4], in[4]);
    

    and a0  (out[0], nn[4], nn[3], nn[2], nn[1], nn[0]);
    and a1  (out[1], nn[4], nn[3], nn[2], nn[1], in[0]);
    and a2  (out[2], nn[4], nn[3], nn[2], in[1], nn[0]);
    and a3  (out[3], nn[4], nn[3], nn[2], in[1], in[0]);
    and a4  (out[4], nn[4], nn[3], in[2], nn[1], nn[0]);
    and a5  (out[5], nn[4], nn[3], in[2], nn[1], in[0]);
    and a6  (out[6], nn[4], nn[3], in[2], in[1], nn[0]);
    and a7  (out[7], nn[4], nn[3], in[2], in[1], in[0]);
    and a8  (out[8], nn[4], in[3], nn[2], nn[1], nn[0]);
    and a9  (out[9], nn[4], in[3], nn[2], nn[1], in[0]);
    and a10 (out[10], nn[4], in[3], nn[2], in[1], nn[0]);
    and a11 (out[11], nn[4], in[3], nn[2], in[1], in[0]);
    and a12 (out[12], nn[4], in[3], in[2], nn[1], nn[0]);
    and a13 (out[13], nn[4], in[3], in[2], nn[1], in[0]);
    and a14 (out[14], nn[4], in[3], in[2], in[1], nn[0]);
    and a15 (out[15], nn[4], in[3], in[2], in[1], in[0]);

    and a16  (out[16], in[4], nn[3], nn[2], nn[1], nn[0]);
    and a17  (out[17], in[4], nn[3], nn[2], nn[1], in[0]);
    and a18  (out[18], in[4], nn[3], nn[2], in[1], nn[0]);
    and a19  (out[19], in[4], nn[3], nn[2], in[1], in[0]);
    and a20  (out[20], in[4], nn[3], in[2], nn[1], nn[0]);
    and a21  (out[21], in[4], nn[3], in[2], nn[1], in[0]);
    and a22  (out[22], in[4], nn[3], in[2], in[1], nn[0]);
    and a23  (out[23], in[4], nn[3], in[2], in[1], in[0]);
    and a24  (out[24], in[4], in[3], nn[2], nn[1], nn[0]);
    and a25  (out[25], in[4], in[3], nn[2], nn[1], in[0]);
    and a26 (out[26], in[4], in[3], nn[2], in[1], nn[0]);
    and a27 (out[27], in[4], in[3], nn[2], in[1], in[0]);
    and a28 (out[28], in[4], in[3], in[2], nn[1], nn[0]);
    and a29 (out[29], in[4], in[3], in[2], nn[1], in[0]);
    and a30 (out[30], in[4], in[3], in[2], in[1], nn[0]);
    and a31 (out[31], in[4], in[3], in[2], in[1], in[0]);
endmodule