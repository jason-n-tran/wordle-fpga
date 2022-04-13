module Keyboard_input(
input clk, 
inout ps2_clk,
inout ps2_data,
output[6:0] ascii_val0,
output[6:0] ascii_val1,
);
wire [7:0] rx_data;
wire read_data;
reg [7:0] rx_val0;
reg [7:0] rx_val1;
wire[6:0] asciiAddress0;
wire[6:0] asciiAddress1;

localparam FILES_PATH = "C:/Users/rdl30/Downloads/Lab5/Lab5/";
Ps2Interface ps2(.ps2_clk(ps2_clk), .ps2_data(ps2_data), .clk(clk), .rst(), .tx_data(), .write_data(), .rx_data(rx_data), .read_data(read_data), .busy(), .err());

always @(posedge read_data) begin
	   if(rx_data[7] && !rx_data[2]) begin
	       #10
	       rx_val0 <= rx_data;
	   end
	end
	always @(negedge read_data) begin
	   if(rx_data[7] && !rx_data[2]) begin
	       rx_val1 <= rx_val0;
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
asciiData(
    .clk(clk), 						 // Falling edge of the 100 MHz clk
	.addr({1'b0, rx_val1[6:0]}),					 // Image data address
	.dataOut(asciiAddress1),				 // Color palette address
	.wEn(1'b0)						 // We're always reading
);

assign ascii_val0 = asciiAddress0;
assign ascii_val1 = asciiAddress1;

endmodule
