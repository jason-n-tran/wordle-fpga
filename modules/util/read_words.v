module read_words #(parameter FILES_PATH = "../memfiles/") (
    input clk,
    input[11:0] randAddress,
    output[31:0] word
);

    RAM #(		
		.DEPTH(2315), 				    
		.DATA_WIDTH(32),     
		.ADDRESS_WIDTH(12),    
    .READ_HEX(0),
		.MEMFILE({FILES_PATH, "wordle_answers.mem"})) // Memory initialization
    WordleAnswersData(
        .clk(clk), 						 // Falling edge of the 100 MHz clk
		.addr(randAddress),					 // Image data address
		.dataOut(word),				 // Color palette address
		.wEn(1'b0)						 // We're always reading
    );

    //assign word = string;
endmodule