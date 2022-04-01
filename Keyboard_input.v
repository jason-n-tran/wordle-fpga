module Keyboard_input(
input clk, 
inout ps2_clk,
inout ps2_data,
output ascii_val
);
wire [7:0] rx_data;
	wire read_data;
	reg [7:0] rx_val;
	always @(posedge read_data) begin
	   rx_val <= rx_data;
	end

Ps2Interface ps2(.ps2_clk(ps2_clk), .ps2_data(ps2_data), .clk(clk), .rst(), .tx_data(), .write_data(), .rx_data(rx_data), .read_data(read_data), .busy(), .err());

wire[6:0] asciiAddress;
	
	RAM #(		
		.DEPTH(256), 				    
		.DATA_WIDTH(7),     
		.ADDRESS_WIDTH(8),    
		.MEMFILE({FILES_PATH, "ascii.mem"})) // Memory initialization
    asciiData(
        .clk(clk), 						 // Falling edge of the 100 MHz clk
		.addr(rx_val),					 // Image data address
		.dataOut(asciiAddress),				 // Color palette address
		.wEn(1'b0)						 // We're always reading
    );
assign  ascii_val = asciiAddress;
endmodule