module Keyboard_input(
input clk, 
inout ps2_clk,
inout ps2_data,
output[4:0][6:0] ascii_val,
output word_ready
);
wire [7:0] rx_data;
wire read_data;
reg [4:0][7:0] rx_val;
integer i = 0;

localparam FILES_PATH = "C:/Users/rdl30/Downloads/Lab5/Lab5/";
Ps2Interface ps2(.ps2_clk(ps2_clk), .ps2_data(ps2_data), .clk(clk), .rst(), .tx_data(), .write_data(), .rx_data(rx_data), .read_data(read_data), .busy(), .err());

wire[4:0][6:0] asciiAddress;
	
RAM #(		
	.DEPTH(256), 				    
	.DATA_WIDTH(7),     
	.ADDRESS_WIDTH(8),    
	.MEMFILE({FILES_PATH, "ascii.mem"})) // Memory initialization
asciiData(
    .clk(clk), 						 // Falling edge of the 100 MHz clk
	.addr(rx_val[i]),					 // Image data address
	.dataOut(asciiAddress[i]),				 // Color palette address
	.wEn(1'b0)						 // We're always reading
);

always @(posedge read_data) begin
	if(rx_data[7] && !rx_data[2]) begin
	    #1000
	    rx_val[i] <= rx_data;
		i = i + 1;
	end
	if(i == 4) begin
	    assign word_ready = 1'b1;
		assign ascii_val = asciiAddress;
	    i = 0;
    end
end
endmodule
