module bypass(bypass_selectA, bypass_selectB, mw_bypass, dx_inst, xm_inst, mw_inst, xm_ovf, mw_ovf);
    output [1:0] bypass_selectA, bypass_selectB;
    output mw_bypass;
    input [31:0] dx_inst, xm_inst, mw_inst;
    input xm_ovf, mw_ovf;

    wire [4:0] dx_rs = dx_inst[21:17];
    wire [4:0] dx_rd = dx_inst[16:12];
    wire [4:0] dx_rt = dx_inst[26:22];
    wire [4:0] dx_op = dx_inst[31:27];

    wire [4:0] xm_rd = (xm_is_setx || xm_ovf ) ? 5'd30 : xm_inst[26:22];
    wire [4:0] xm_op = xm_inst[31:27];

    wire [4:0] mw_rd = (mw_is_setx || mw_ovf ) ? 5'd30 :mw_inst[26:22];
    wire [4:0] mw_op = mw_inst[31:27];

    wire xm_is_setx = xm_op[4] && !xm_op[3] && xm_op[2] && !xm_op[1] && xm_op[0];
    wire mw_is_setx = mw_op[4] && !mw_op[3] && mw_op[2] && !mw_op[1] && mw_op[0];

    wire dx_is_sw = !dx_op[4] && !dx_op[3] && dx_op[2] && dx_op[1] && dx_op[0];
    wire dx_is_r_inst = !dx_op[4] && !dx_op[3] && !dx_op[2] && !dx_op[1] && !dx_op[0];

    wire xm_is_sw = !xm_op[4] && !xm_op[3] && xm_op[2] && xm_op[1] && xm_op[0];
    wire xm_is_branch = (!xm_op[4] & !xm_op[3] & !xm_op[2] & xm_op[1] & !xm_op[0]) ||
        (!xm_op[4] & !xm_op[3] & xm_op[2] & xm_op[1] & !xm_op[0]) ||
        (!xm_op[4] && xm_op[3] && !xm_op[2] && !xm_op[1] && xm_op[0]);

    wire mw_is_sw = !mw_op[4] && !mw_op[3] && mw_op[2] && mw_op[1] && mw_op[0];
    wire mw_is_branch = (!mw_op[4] & !mw_op[3] & !mw_op[2] & mw_op[1] & !mw_op[0]) ||
        (!mw_op[4] & !mw_op[3] & mw_op[2] & mw_op[1] & !mw_op[0]) ||
        (!mw_op[4] && mw_op[3] && !mw_op[2] && !mw_op[1] && mw_op[0]);

    wire [4:0] dx_r2 = dx_is_r_inst ? dx_rd : dx_rt;

    wire dx_rs_xm_rd_eq = (dx_rs == xm_rd) && (xm_rd != 5'b0);
    wire dx_rs_mw_rd_eq = (dx_rs == mw_rd) && (mw_rd != 5'b0);

    wire bypassA0 = !xm_is_sw && !xm_is_branch && dx_rs_xm_rd_eq;
    wire bypassA1 = !mw_is_sw && !mw_is_branch && dx_rs_mw_rd_eq;

    tri_state2 sA0(.out(bypass_selectA), .in(2'd0), .en(bypassA0));
    tri_state2 sA1(.out(bypass_selectA), .in(2'd1), .en(bypassA1 && !bypassA0));
    tri_state2 sA2(.out(bypass_selectA), .in(2'd2), .en(!bypassA0 && !bypassA1));

    wire dx_r2_xm_rd_eq = (dx_r2 == xm_rd) && (xm_rd != 5'b0);
    wire dx_r2_mw_rd_eq = (dx_r2 == mw_rd) && (mw_rd != 5'b0);

    wire bypassB0 = !xm_is_sw && !xm_is_branch && dx_r2_xm_rd_eq;
    wire bypassB1 = !mw_is_sw && !mw_is_branch && dx_r2_mw_rd_eq;

    tri_state2 sB0(.out(bypass_selectB), .in(2'd0), .en(bypassB0));
    tri_state2 sB1(.out(bypass_selectB), .in(2'd1), .en(bypassB1 && !bypassB0));
    tri_state2 sB2(.out(bypass_selectB), .in(2'd2), .en(!bypassB0 && !bypassB1));


    // mw_bypass
    assign mw_bypass = (xm_is_sw) && (xm_rd == mw_rd); // first term is sw opcode

endmodule