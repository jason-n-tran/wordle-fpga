module multdiv(
	data_operandA, data_operandB, 
	ctrl_MULT, ctrl_DIV, 
	clock, 
	data_result, data_exception, data_resultRDY);

    input [31:0] data_operandA, data_operandB;
    input ctrl_MULT, ctrl_DIV, clock;

    output [31:0] data_result;
    output data_exception, data_resultRDY;

    wire is_mult, is_div;
    dffe_ref ctrl_mult_reg (.q(is_mult), .d(ctrl_MULT), .clk(clock), .en(ctrl_MULT | ctrl_DIV), .clr(1'b0));
    dffe_ref ctrl_div_reg  (.q(is_div),  .d(ctrl_DIV),  .clk(clock), .en(ctrl_MULT | ctrl_DIV), .clr(1'b0));

    wire [4:0] mult_counter;
    wire [31:0] mult_output;
    wire mult_overflow;
    counter32 mult_count(.q(mult_counter), .T(1'b1), .clk(clock), .reset(ctrl_MULT));
    mult mult(.A(data_operandA), .B(data_operandB), .clk(clock), .count(mult_counter), .prod(mult_output), .overflow(mult_overflow));

    wire [5:0] div_counter;
    wire [31:0] div_output;
    wire div_error;
    counter64 div_count(.q(div_counter), .T(1'b1), .clk(clock), .reset(ctrl_DIV));
    div div(.A(data_operandA), .B(data_operandB), .clk(clock), .count(div_counter), .quotient(div_output), .error(div_error));

    wire multRDY = mult_counter[4] && !mult_counter[3] && !mult_counter[2] && !mult_counter[1] && mult_counter[0];
    wire divRDY = div_counter[5] && !div_counter[4] && !div_counter[3] && !div_counter[2] && !div_counter[1] && !div_counter[0];
 
    // tri_state data_multRDY(data_resultRDY, multRDY, is_mult);
    // tri_state data_divRDY(data_resultRDY, divRDY, is_div);
    assign data_resultRDY = (is_mult && multRDY) || (is_div && divRDY);

    tri_state32 mult_res(data_result, mult_output, is_mult && multRDY);
    tri_state32 div_res (data_result, div_output,  is_div && divRDY);

    tri_state mult_data_ex(data_exception, mult_overflow, is_mult);
    tri_state div_data_ex(data_exception, div_error, is_div);
endmodule