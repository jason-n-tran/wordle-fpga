module Keyboard_input(
input clk, 
inout ps2_clk,
inout ps2_data,
output[6:0] ascii_val0,
output[6:0] ascii_val1,
output LED0, output LED1, output LED2, output LED3, output LED4, output LED5, output LED6, output LED7,
output LED8, output LED9, output LED10, output LED11, output LED12, output LED13, output LED14, output LED15,
output letter_ready
);
wire [7:0] rx_data;
wire read_data;
reg [7:0] rx_val0;
reg [7:0] rx_val1;
wire[6:0] asciiAddress0;
wire[6:0] asciiAddress1;
reg a;

localparam FILES_PATH = "C:/Users/rdl30/final-project-team-12/memfiles/";
Ps2Interface ps2(.ps2_clk(ps2_clk), .ps2_data(ps2_data), .clk(clk), .rst(), .tx_data(), .write_data(), .rx_data(rx_data), .read_data(read_data), .busy(), .err());

always @(posedge read_data) begin
	   if(rx_data[7] && !rx_data[2]) begin
	       #100
	       rx_val0 <= rx_data;
	   end
	end
always @(negedge read_data) begin
	a <= 1'b0;
	if(rx_data[7] && !rx_data[2]) begin
	    #100
	    rx_val1 <= rx_val0;
	    a <= 1'b1;
	end
end
	
RAM #(		
	.DEPTH(256), 				    
	.DATA_WIDTH(7),     
	.ADDRESS_WIDTH(8),    
	.MEMFILE({FILES_PATH, "ascii.mem"})) // Memory initialization
asciiData(
    .clk(clk), 						 // Falling edge of the 100 MHz clk
	.addr({1'b0, rx_val0[6:0]}),					 // Image data address
	.dataOut(asciiAddress0),				 // Color palette address
	.wEn(1'b0)						 // We're always reading
);

RAM #(		
	.DEPTH(256), 				    
	.DATA_WIDTH(7),     
	.ADDRESS_WIDTH(8),    
	.MEMFILE({FILES_PATH, "ascii.mem"})) // Memory initialization
asciiData1(
    .clk(clk), 						 // Falling edge of the 100 MHz clk
	.addr({1'b0, rx_val1[6:0]}),					 // Image data address
	.dataOut(asciiAddress1),				 // Color palette address
	.wEn(1'b0)						 // We're always reading
);

    assign LED0 = rx_val0[0]; //(rx_val2[0] == 1'b0); //
	assign LED1 = rx_val0[1]; //(rx_val2[1] == 1'b0); //
	assign LED2 = rx_val0[2]; //(rx_val2[2] == 1'b0); //
	assign LED3 = rx_val0[3]; //(rx_val2[3] == 1'b0); //
	assign LED4 = rx_val0[4]; //(rx_val2[4] == 1'b0); //
	assign LED5 = rx_val0[5]; //(rx_val2[5] == 1'b0); //
	assign LED6 = rx_val0[6]; //(rx_val2[6] == 1'b0); //
	assign LED7 = rx_val0[7]; //(rx_val2[7] == 1'b0); //
	assign LED8 = rx_data[0]; //(rx_val2[0] == 1'b1); //
	assign LED9 = rx_data[1]; //(rx_val2[1] == 1'b1); //
	assign LED10 = rx_data[2]; //(rx_val2[2] == 1'b1); //
	assign LED11 = rx_data[3]; //(rx_val2[3] == 1'b1); //
	assign LED12 = rx_data[4]; //(rx_val2[4] == 1'b1); //
	assign LED13 = rx_data[5]; //(rx_val2[5] == 1'b1); //
	assign LED14 = rx_data[6]; //(rx_val2[6] == 1'b1); //
	assign LED15 = rx_data[7]; //(rx_val2[7] == 1'b1); //

assign ascii_val0 = asciiAddress0;
assign ascii_val1 = asciiAddress1;
assign letter_ready = a;

endmodule
