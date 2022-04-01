module alu(data_operandA, data_operandB, ctrl_ALUopcode, ctrl_shiftamt, data_result, isNotEqual, isLessThan, overflow);
        
    input [31:0] data_operandA, data_operandB;
    input [4:0] ctrl_ALUopcode, ctrl_shiftamt;

    output [31:0] data_result;
    output isNotEqual, isLessThan, overflow;

    wire [31:0] ADD, SUBTRACT, AND, OR, SLL, SRA, NULL;
    wire [2:0] c32_31_a, c32_31_b;
    wire [31:0] inverted_B, B_in;
    wire cin_0, cin_1;

    assign cin_0 = 0;
    assign cin_1 = 1;

    not inverted[31:0](inverted_B, data_operandB);

    bit_and bit_and0(AND, data_operandA, data_operandB);
    bit_or bit_or0(OR, data_operandA, data_operandB);
    add add0(.out(ADD), .c32(c32_31_a[1]), .c31(c32_31_a[0]), .in0(data_operandA), .in1(data_operandB), .c0(cin_0));
    add sub(.out(SUBTRACT), .c32(c32_31_b[1]), .c31(c32_31_b[0]), .in0(data_operandA), .in1(inverted_B), .c0(cin_1));
    left_shift sll(.out(SLL), .in(data_operandA), .shamt(ctrl_shiftamt));
    right_shift_arith sra(.out(SRA), .in(data_operandA), .shamt(ctrl_shiftamt));


    wire overflow_a, overflow_b;

    xor overflow_a(overflow_a, c32_31_a[1], c32_31_a[0]);
    xor overflow_b(overflow_b, c32_31_b[1], c32_31_b[0]);

    assign overflow = ctrl_ALUopcode[0] == 1 ? overflow_b: overflow_a;

    or ne(isNotEqual, 
        SUBTRACT[31], SUBTRACT[30], SUBTRACT[29], SUBTRACT[28], SUBTRACT[27], SUBTRACT[26], SUBTRACT[25], SUBTRACT[24],
        SUBTRACT[23], SUBTRACT[22], SUBTRACT[21], SUBTRACT[20], SUBTRACT[19], SUBTRACT[18], SUBTRACT[17], SUBTRACT[16],
        SUBTRACT[15], SUBTRACT[14], SUBTRACT[13], SUBTRACT[12], SUBTRACT[11], SUBTRACT[10], SUBTRACT[9], SUBTRACT[8],
        SUBTRACT[7], SUBTRACT[6], SUBTRACT[5], SUBTRACT[4], SUBTRACT[3], SUBTRACT[2], SUBTRACT[1], SUBTRACT[0]
    );

    wire lt_over, lt_1;
    and lt_over(lt_over, data_operandA[31], inverted_B[31]);

    and lt1(lt_1, isNotEqual, SUBTRACT[31]);
    assign isLessThan = overflow == 1 ? lt_over : lt_1;

    mux_8 opmux(data_result, ctrl_ALUopcode[2:0], ADD, SUBTRACT, AND, OR, SLL, SRA, NULL, NULL);
endmodule

// module alu(data_operandA, data_operandB, ctrl_ALUopcode,
// 			ctrl_shiftamt, data_result, isNotEqual, isLessThan, overflow);

// 	input [31:0] data_operandA, data_operandB;
// 	input [4:0] ctrl_ALUopcode, ctrl_shiftamt;
// 	output [31:0] data_result;
// 	output isNotEqual, isLessThan, overflow;
	
// 	wire signed[31:0] inner_A, inner_B;
// 	reg signed[31:0] inner_result;
// 	reg inner_cout;
	
// 	assign inner_A = data_operandA;
// 	assign inner_B = data_operandB;
// 	assign data_result = inner_result;
	
// 	assign isNotEqual = inner_A != inner_B;
// 	assign isLessThan = inner_A < inner_B;
// 	assign overflow = inner_cout != inner_result[31];
	
// 	always @(ctrl_ALUopcode or inner_A or inner_B or ctrl_shiftamt)
// 		begin
// 			// Default state for other ctrl_ALUopcode states
// 			{inner_cout, inner_result} = inner_A + inner_B;
// 			case (ctrl_ALUopcode)
// 				0 : {inner_cout, inner_result} = inner_A + inner_B;  // ADD
// 				1 : {inner_cout, inner_result} = inner_A - inner_B;	// SUBTRACT
// 				2 : inner_result = inner_A & inner_B;  			// AND
// 				3 : inner_result = inner_A | inner_B;  			// OR
// 				4 : inner_result = inner_A << ctrl_shiftamt;		// SLL
// 				5 : inner_result = inner_A >>> ctrl_shiftamt;	// SRA
// 			endcase
// 		end
	
// endmodule