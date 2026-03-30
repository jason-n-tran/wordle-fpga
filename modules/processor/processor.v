/**
 * READ THIS DESCRIPTION!
 *
 * This is your processor module that will contain the bulk of your code submission. You are to implement
 * a 5-stage pipelined processor in this module, accounting for hazards and implementing bypasses as
 * necessary.
 *
 * Ultimately, your processor will be tested by a master skeleton, so the
 * testbench can see which controls signal you active when. Therefore, there needs to be a way to
 * "inject" imem, dmem, and regfile interfaces from some external controller module. The skeleton
 * file, Wrapper.v, acts as a small wrapper around your processor for this purpose. Refer to Wrapper.v
 * for more details.
 *
 * As a result, this module will NOT contain the RegFile nor the memory modules. Study the inputs 
 * very carefully - the RegFile-related I/Os are merely signals to be sent to the RegFile instantiated
 * in your Wrapper module. This is the same for your memory elements. 
 *
 *
 */
module processor(
    // Control signals
    clock,                          // I: The master clock
    reset,                          // I: A reset signal

    // Imem
    address_imem,                   // O: The address of the data to get from imem
    q_imem,                         // I: The data from imem

    // Dmem
    address_dmem,                   // O: The address of the data to get or put from/to dmem
    data,                           // O: The data to write to dmem
    wren,                           // O: Write enable for dmem
    q_dmem,                         // I: The data from dmem

    // Wordle I/Os (moved inside)
    letter, letter_en,
    actual, actual_en,
    word1, word2, word3, word4, word5, word6
	);

	// Control signals
	input clock, reset;
	
	// Imem
    output [31:0] address_imem;
	input [31:0] q_imem;

	// Dmem
	output [31:0] address_dmem, data;
	output wren;
	input [31:0] q_dmem;

	// Regfile (internal now)
	wire ctrl_writeEnable;
	wire [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	wire [31:0] data_writeReg;
	wire [31:0] data_readRegA, data_readRegB;

    input [31:0] letter, actual;
    input        letter_en, actual_en;
    output [31:0] word1, word2, word3, word4, word5, word6;


    // Regfile Instantiation
    regfile RegisterFile (
        .clock(clock), .ctrl_reset(reset),
        .ctrl_writeEnable(ctrl_writeEnable), .ctrl_writeReg(ctrl_writeReg),
        .ctrl_readRegA(ctrl_readRegA), .ctrl_readRegB(ctrl_readRegB),
        .data_writeReg(data_writeReg), .data_readRegA(data_readRegA), .data_readRegB(data_readRegB),
        .letter(letter), .letter_en(letter_en),
        .actual(actual), .actual_en(actual_en),
        .word1(word1), .word2(word2), .word3(word3), .word4(word4), .word5(word5), .word6(word6)
    );

    // stall logic
    wire is_stall;
    assign is_stall = ctrl_mult || ctrl_div || multdiv_running || stall_bypass;


    // FETCH / DECODE
    wire [31:0] pc, pc_next, pc_next_src;
    assign address_imem = pc;
    register32 pc_reg(.q(pc), .d(pc_next), .clk(clock), .clr(reset), .en(!is_stall));
    // pc increment
    add pc_add(.out(pc_next_src),.in0(pc),.in1(32'b1), .c0(1'b0));

    wire [31:0] fd_pc, fd_inst, fd_inst_in;
    assign fd_inst_in = (dx_is_jump || dx_is_jr || dx_branch_taken) ? 32'b0 : q_imem;
    fd_latch fd_latch(.PC_out(fd_pc), .inst_out(fd_inst), .PC_in(pc), .inst_in(fd_inst_in), .clk(!clock), .en(!is_stall), .clr(reset));

    wire [4:0] fd_op = fd_inst[31:27];
    wire fd_is_r_inst = !fd_op[4] && !fd_op[3] && !fd_op[2] && !fd_op[1] && !fd_op[0];
    wire fd_is_bex = fd_op[4] && !fd_op[3] && fd_op[2] && fd_op[1] && !fd_op[0];

    assign ctrl_readRegA = fd_inst[21:17];
    assign ctrl_readRegB = (fd_is_r_inst ) ? fd_inst[16:12] : (fd_is_bex ? 5'd30 : fd_inst[26:22]); 



    // DECODE / EXECUTE
    wire [31:0] dx_pc, dx_inst, dx_A, dx_B, alu_out;
    wire alu_ne, alu_lt, alu_overflow;

    wire [31:0] dx_inst_in = (dx_is_jump || dx_is_jr || dx_branch_taken)? 32'b0 :(is_stall ? 32'b0 : fd_inst);

    dx_latch dx_latch(.PC_out(dx_pc), .inst_out(dx_inst), .A_out(dx_A), .B_out(dx_B), .PC_in(fd_pc), .inst_in(dx_inst_in), .A_in(data_readRegA), .B_in(data_readRegB), .clk(!clock), .en(1'b1), .clr(reset));

    wire [4:0] dx_op, rd, rs, rt, shamt, dx_alu_op, alu_op;
    wire [16:0] imm;

    assign dx_op = dx_inst[31:27];
    assign rd = dx_inst[26:22];
    assign rs = dx_inst[21:17];
    assign rt = dx_inst[16:12];
    assign shamt = dx_inst[11:7];
    assign dx_alu_op = dx_inst[6:2];
    assign imm = dx_inst[16:0];

    wire [31:0] target;
    assign target = (dx_is_bex || dx_is_setx) ? xm_O_in : {5'b0 , dx_inst[26:0]};

    wire dx_is_r_inst = !dx_op[4] && !dx_op[3] && !dx_op[2] && !dx_op[1] && !dx_op[0];
    wire [31:0] sign_ext_imm;
    assign sign_ext_imm[16:0] = dx_inst[16:0];
    assign sign_ext_imm[31:17] = dx_inst[16] ? 15'b111111111111111 : 15'b0;

    // PC src 
    wire [31:0] pc_jump, pc_jump_reg, pc_branch;
    wire dx_is_bne, dx_is_blt, dx_is_beq, dx_is_branch, dx_branch_taken;

    wire dx_is_j = !dx_op[4] && !dx_op[3] && !dx_op[2] && !dx_op[1] && dx_op[0];
    wire dx_is_jr = !dx_op[4] && !dx_op[3] && dx_op[2] && !dx_op[1] && !dx_op[0];
    wire dx_is_jal = !dx_op[4] && !dx_op[3] && !dx_op[2] && dx_op[1] && dx_op[0];
    wire dx_is_jump = dx_is_j || dx_is_jal || (dx_is_bex && dx_B != 32'b0);

    assign dx_is_bne = !dx_op[4] && !dx_op[3] && !dx_op[2] && dx_op[1] && !dx_op[0];
    assign dx_is_blt = !dx_op[4] && !dx_op[3] && dx_op[2] && dx_op[1] && !dx_op[0];
    assign dx_is_beq = !dx_op[4] && dx_op[3] && !dx_op[2] && !dx_op[1] && dx_op[0];
    wire dx_is_bex = dx_op[4] && !dx_op[3] && dx_op[2] && dx_op[1] && !dx_op[0];
    assign dx_is_branch = dx_is_bne || dx_is_blt || dx_is_beq;

    assign pc_jump = target;
    assign pc_jump_reg = alu_B_in;
    add pc_branch_add(.out(pc_branch),.in0(dx_pc),.in1(sign_ext_imm), .c0(1'b0));
    
    // NOTE: For non-R instructions, A=rs=inst[21:17], B=rd=inst[26:22].
    // blt encodes: blt $rd_arg, $rs_arg → ALU computes A(rs)-B(rd).
    // alu_lt=1 means rs_arg < rd_arg. Branch when rd_arg < rs_arg → !alu_lt && alu_ne.
    assign dx_branch_taken = (dx_is_bne && alu_ne) || (dx_is_blt && !alu_lt && alu_ne) || (dx_is_beq && !alu_ne);

    tri_state32 tri_pc_j(pc_next, pc_jump, dx_is_jump);
    tri_state32 tri_pc_jr(pc_next, pc_jump_reg, dx_is_jr);
    tri_state32 tri_pc_branch(pc_next, pc_branch, dx_branch_taken);
    tri_state32 tri_default(pc_next, pc_next_src, !dx_is_jr && !dx_branch_taken && !dx_is_jump);


    // ALU

    wire [31:0] alu_A, alu_B, alu_A_in, alu_B_in, xm_O;
    wire [1:0] alu_bypass_selectA, alu_bypass_selectB;
    wire [31:0] rstatus;

    wire dx_nop = !dx_op[4] && !dx_op[3] && !dx_op[2] && !dx_op[1] && !dx_op[0];
    wire overflow = !dx_nop && (alu_overflow || (multdiv_err && multdiv_rdy)); // cant overflow on a nop
    wire [4:0] ovf_op = multdiv_rdy ? multdiv_inst[31:27] : dx_op;
    wire [4:0] ovf_alu_op =  multdiv_rdy ? multdiv_inst[6:2] : alu_op;
    wire ovf_r_inst = !ovf_op[4] && !ovf_op[3] && !ovf_op[2] && !ovf_op[1] && !ovf_op[0];
    wire ovf_add = ovf_r_inst && !ovf_alu_op[4] && !ovf_alu_op[3] && !ovf_alu_op[2] && !ovf_alu_op[1] && !ovf_alu_op[0];
    wire ovf_addi = !ovf_op[4] && !ovf_op[3] && !ovf_op[2] && !ovf_op[1] && ovf_op[0];
    wire ovf_sub = ovf_r_inst && !ovf_alu_op[4] && !ovf_alu_op[3] && !ovf_alu_op[2] && !ovf_alu_op[1] && ovf_alu_op[0];
    wire ovf_mul = ovf_r_inst && !ovf_alu_op[4] && !ovf_alu_op[3] && ovf_alu_op[2] && ovf_alu_op[1] && !ovf_alu_op[0];
    wire ovf_div = ovf_r_inst && !ovf_alu_op[4] && !ovf_alu_op[3] && ovf_alu_op[2] && ovf_alu_op[1] && ovf_alu_op[0];

    tri_state32 ovf0(.out(rstatus), .in(32'd1), .en(ovf_add) );
    tri_state32 ovf1(.out(rstatus), .in(32'd2), .en(ovf_addi) );
    tri_state32 ovf2(.out(rstatus), .in(32'd3), .en(ovf_sub) );
    tri_state32 ovf3(.out(rstatus), .in(32'd4), .en(ovf_mul) );
    tri_state32 ovf4(.out(rstatus), .in(32'd5), .en(ovf_div) );


    mux_4 alu_mux1(.out(alu_A_in), .select(alu_bypass_selectA), .in0(xm_O), .in1(data_writeReg), .in2(dx_A), .in3(32'b0));
    mux_4 alu_mux2(.out(alu_B_in), .select(alu_bypass_selectB), .in0(xm_O), .in1(data_writeReg), .in2(dx_B), .in3(32'b0));
 
    assign alu_A = alu_A_in;
    assign alu_B = (dx_is_r_inst || dx_is_branch) ? alu_B_in : sign_ext_imm;

    assign alu_op = dx_is_r_inst ? dx_alu_op : (dx_is_branch ? 5'b1 : 5'b0);


    // multdiv
    wire ctrl_mult, ctrl_div, multdiv_rdy, multdiv_running, multdiv_err;
  
    alu alu(.data_operandA(alu_A), .data_operandB(alu_B), .ctrl_ALUopcode((ctrl_mult || ctrl_div) ? 5'b0 : alu_op), .ctrl_shiftamt(shamt), .data_result(alu_out), .isNotEqual(alu_ne), .isLessThan(alu_lt), .overflow(alu_overflow));

    wire [31:0] multdiv_A, multdiv_B, multdiv_out, multdiv_inst;
    assign ctrl_mult = dx_is_r_inst && !alu_op[4] && !alu_op[3] && alu_op[2] && alu_op[1] && !alu_op[0];
    assign ctrl_div = dx_is_r_inst &&  !alu_op[4] && !alu_op[3] && alu_op[2] && alu_op[1] && alu_op[0];

    md_latch md_latch(.A_in(alu_A), .A_out(multdiv_A), .B_in(alu_B), .B_out(multdiv_B), .inst_in(dx_inst), .inst_out(multdiv_inst), 
        .rdy(multdiv_rdy), .is_running(multdiv_running), .clk(!clock), .en(ctrl_mult || ctrl_div), .clr(1'b0));

    // add exception handling
    multdiv multdiv1(.data_operandA(multdiv_A), .data_operandB(multdiv_B), .ctrl_MULT(ctrl_mult), .ctrl_DIV(ctrl_div), 
        .clock(!clock), .data_result(multdiv_out), .data_exception(multdiv_err), .data_resultRDY(multdiv_rdy));

    wire dx_is_setx = dx_op[4] && !dx_op[3] && dx_op[2] && !dx_op[1] && dx_op[0];

    wire [31:0] xm_O_in = overflow ? rstatus : (dx_is_setx ? target : (dx_is_jal ? dx_pc : alu_out));
    wire [31:0] xm_inst_in = dx_inst;

    // EXECUTE / MEMORY
    wire [31:0] xm_inst, xm_B;
    wire [4:0] xm_op;
    wire xm_ovf;
    xm_latch xm_latch(.inst_out(xm_inst), .O_out(xm_O), .B_out(xm_B), .inst_in(xm_inst_in), .O_in(xm_O_in), .B_in(alu_B_in), .ovf_in(overflow), .ovf_out(xm_ovf), .clk(!clock), .en(1'b1), .clr(reset));


    assign address_dmem = xm_O;
    wire mw_bypass;
    assign data = mw_bypass ? data_writeReg : xm_B;

    assign xm_op = xm_inst[31:27];
    wire xm_sw = !xm_op[4] && !xm_op[3] && xm_op[2] && xm_op[1] && xm_op[0];
    assign wren = xm_sw;

    // MEMORY / WRITEBACK
    wire [31:0] mw_inst, mw_O, mw_D; 
    wire mw_ovf;   
    mw_latch mw_latch(.inst_out(mw_inst), .O_out(mw_O), .D_out(mw_D), .inst_in(xm_inst), .O_in(xm_O), .D_in(q_dmem), .ovf_in(xm_ovf), .ovf_out(mw_ovf), .clk(!clock), .en(1'b1), .clr(reset));
    
    wire [4:0] mw_op = mw_inst[31:27];
    wire mw_is_r_inst = !mw_op[4] && !mw_op[3] && !mw_op[2] && !mw_op[1] && !mw_op[0];
    wire mw_is_addi = !mw_op[4] && !mw_op[3] &&  mw_op[2] && !mw_op[1] &&  mw_op[0];
    wire mw_is_lw = !mw_op[4] && mw_op[3] && !mw_op[2] && !mw_op[1] && !mw_op[0];
    wire mw_is_jal = !mw_op[4] && !mw_op[3] && !mw_op[2] && mw_op[1] && mw_op[0];
    wire mw_is_setx = mw_op[4] && !mw_op[3] && mw_op[2] && !mw_op[1] && mw_op[0];

    assign ctrl_writeReg = (mw_ovf || mw_is_setx) ? 5'd30 : ((multdiv_rdy && !multdiv_err) ? multdiv_inst[26:22] : (mw_is_jal ? 5'd31 : mw_inst[26:22]));
    assign ctrl_writeEnable = mw_is_r_inst || mw_is_addi || mw_is_lw || mw_is_jal || mw_is_setx || (multdiv_rdy && !multdiv_err);
    assign data_writeReg = mw_is_lw ? mw_D : (multdiv_rdy && !multdiv_err) ? multdiv_out : mw_O;

    wire [1:0] bypass_select;
    wire stall_bypass;
    bypass bypass(.bypass_selectA(alu_bypass_selectA), .bypass_selectB(alu_bypass_selectB), .mw_bypass(mw_bypass), .dx_inst(dx_inst), .xm_inst(xm_inst), .mw_inst(mw_inst), .xm_ovf(xm_ovf), .mw_ovf(mw_ovf));
    stall stall(.stall(stall_bypass), .fd_inst(fd_inst), .dx_inst(dx_inst));
endmodule
