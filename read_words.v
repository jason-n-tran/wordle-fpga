module read_words(
    input clk,
    input[11:0] randAddress,
    output[31:0] word
);
    localparam FILES_PATH = "D:/Documents/Duke/ECE350/final-project-team-12/";
    wire[31:0] string;

    RAM #(		
		.DEPTH(2315), 				    
		.DATA_WIDTH(32),     
		.ADDRESS_WIDTH(12),    
    .READ_HEX(0),
		.MEMFILE({FILES_PATH, "words.mem"})) // Memory initialization
    WordleAnswersData(
        .clk(clk), 						 // Falling edge of the 100 MHz clk
		.addr(randAddress),					 // Image data address
		.dataOut(word),				 // Color palette address
		.wEn(1'b0)						 // We're always reading
    );

    //assign word = string;
endmodule