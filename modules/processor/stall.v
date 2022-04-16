module stall(stall, fd_inst, dx_inst);
    output stall;
    input [31:0] fd_inst, dx_inst, xm_inst, mw_inst;

    wire [4:0] fd_rs = fd_inst[21:17];
    wire [4:0] fd_rt = fd_inst[16:12];
    wire [4:0] fd_op = fd_inst[31:27];

    wire [4:0] dx_rs = dx_inst[21:17];
    wire [4:0] dx_rd = dx_inst[16:12];
    wire [4:0] dx_op = dx_inst[31:27];

    wire fd_sw = !fd_op[4] && !fd_op[3] && fd_op[2] && fd_op[1] && fd_op[0];
    wire fd_is_r_inst = !fd_op[4] && !fd_op[3] && !fd_op[2] && !fd_op[1] && !fd_op[0];
    wire fd_is_addi = !fd_op[4] && !fd_op[3] && fd_op[2] && !fd_op[1] && fd_op[0];
    wire fd_is_branch = (!fd_op[4] & !fd_op[3] & !fd_op[2] & fd_op[1] & !fd_op[0]) ||
        (!fd_op[4] & !fd_op[3] & fd_op[2] & fd_op[1] & !fd_op[0]) ||
        (!fd_op[4] && fd_op[3] && !fd_op[2] && !fd_op[1] && fd_op[0]);

    wire fd_uses_alu = fd_is_r_inst || fd_is_addi || fd_is_branch;
    wire [15:0] fd_imm = fd_inst[16:0];
    wire dx_lw = !dx_op[4] && dx_op[3] && !dx_op[2] && !dx_op[1] && !dx_op[0];
    wire [15:0] dx_imm = dx_inst[16:0];

    assign stall = dx_lw && fd_uses_alu && (( fd_rs == dx_rd) || ( (fd_rt == dx_rd) && !fd_sw) );
endmodule