`timescale 1 ns/ 100 ps
module VGAController(     
	input clk, 			// 100 MHz System Clock
	input reset, 		// Reset Signal
	output hSync, 		// H Sync Signal
	output vSync, 		// Veritcal Sync Signal
	output[3:0] VGA_R,  // Red Signal Bits
	output[3:0] VGA_G,  // Green Signal Bits
	output[3:0] VGA_B,  // Blue Signal Bits
	input up,
	input down,
	input left,
	input right,
	inout ps2_clk,
	inout ps2_data);
	
	// Lab Memory Files Location
	localparam FILES_PATH = "C:/Users/rdl30/Downloads/Lab5/Lab5/";

	// Clock divider 100 MHz -> 25 MHz
	wire clk25; // 25MHz clock

	reg[1:0] pixCounter = 0;      // Pixel counter to divide the clock
    assign clk25 = pixCounter[1]; // Set the clock high whenever the second bit (2) is high
	always @(posedge clk) begin
		pixCounter <= pixCounter + 1; // Since the reg is only 3 bits, it will reset every 8 cycles
	end

	// VGA Timing Generation for a Standard VGA Screen
	localparam 
		VIDEO_WIDTH = 640,  // Standard VGA Width
		VIDEO_HEIGHT = 480; // Standard VGA Height

	wire active, screenEnd;
	wire[9:0] x;
	wire[8:0] y;
	reg[9:0] x_square;
	reg[8:0] y_square;
    reg[9:0] x_square0;
	reg[9:0] y_square0;
	initial begin
	   x_square <= 10'd320;
	   y_square <= 9'd240;
	   x_square0 <= x_square;
	   y_square0 <= y_square;
	   upold <= 1'b0;
	   downold <= 1'b0;
	   leftold <= 1'b0;
	   rightold <= 1'b0;
	end
	
	reg upold, downold, leftold, rightold;
	

	
	always @(posedge clk) begin
        if(up && upold != up) begin
            y_square0 = y_square0 -1;
            
            #100;
        end
        
        else if(down && downold !=down) begin
            y_square0 = y_square0 +1;
            
            #100;
        end
        
        else if(left && leftold != left) begin
            x_square0 = x_square0 -1;
            
            #100;
        end
        
        else if(right && rightold != right) begin
            x_square0 = x_square0 +1;
            
            #100;
         end
         if(x == x_square +50 && y == y_square +50) begin
            x_square <= x_square0;
            y_square <= y_square0;
         end
         if(x_square > 590 || x_square < 0) begin
            x_square <= 590;
         end
         if(y_square >430 || y_square <0) begin
            y_square <= 430;
         end
         upold <= up;
         downold <= down;
         rightold <= right;
         leftold <= left;
	end
	
	VGATimingGenerator #(
		.HEIGHT(VIDEO_HEIGHT), // Use the standard VGA Values
		.WIDTH(VIDEO_WIDTH))
	Display( 
		.clk25(clk25),  	   // 25MHz Pixel Clock
		.reset(reset),		   // Reset Signal
		.screenEnd(screenEnd), // High for one cycle when between two frames
		.active(active),	   // High when drawing pixels
		.hSync(hSync),  	   // Set Generated H Signal
		.vSync(vSync),		   // Set Generated V Signal
		.x(x), 				   // X Coordinate (from left)
		.y(y)); 			   // Y Coordinate (from top)	   

	// Image Data to Map Pixel Location to Color Address
	localparam 
		PIXEL_COUNT = VIDEO_WIDTH*VIDEO_HEIGHT, 	             // Number of pixels on the screen
		PIXEL_ADDRESS_WIDTH = $clog2(PIXEL_COUNT) + 1,           // Use built in log2 command
		BITS_PER_COLOR = 12, 	  								 // Nexys A7 uses 12 bits/color
		PALETTE_COLOR_COUNT = 256, 								 // Number of Colors available
		PALETTE_ADDRESS_WIDTH = $clog2(PALETTE_COLOR_COUNT) + 1, // Use built in log2 Command
		CHARACTER_COUNT = 50*50*94, // 36 characters 94 sprites
		CHARACTER_ADDRESS_WIDTH = $clog2(CHARACTER_COUNT) + 1,
		CHARACTER_DATA_WIDTH = 50*50;

    wire [7:0] rx_data;
	wire read_data;
	reg [7:0] rx_val;
	always @(posedge read_data) begin
	   rx_val <= rx_data;
	end
	
	Ps2Interface ps2(.ps2_clk(ps2_clk), .ps2_data(ps2_data), .clk(clk), .rst(), .tx_data(), .write_data(), .rx_data(rx_data), .read_data(read_data), .busy(), .err());
	
    wire[6:0] asciiAddress;
//    wire rx 
	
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
	
	RAM #(		
		.DEPTH(CHARACTER_COUNT), 				     // Set RAM depth to contain every char
		.DATA_WIDTH(8),      // Set data width according to the color palette
		.ADDRESS_WIDTH(CHARACTER_ADDRESS_WIDTH+1),     // Set address with according to the pixel count
		.MEMFILE({FILES_PATH, "sprites.mem"})) // Memory initialization
    SpriteData(
        .clk(clk), 						 // Falling edge of the 100 MHz clk
		.addr((asciiAddress-33)*50*50 + (x-x_square) + (y-y_square)*50),					 // Image data address
		.dataOut(textColorAddress),				 // Color palette address
		.wEn(1'b0)						 // We're always reading
    );
    


	wire [PIXEL_ADDRESS_WIDTH-1:0] imgAddress;  	 // Image address for the image data
	wire [PALETTE_ADDRESS_WIDTH-1:0] colorAddr;
	wire textColorAddress; 	 // Color address for the color palette
	assign imgAddress = x + 640*y;				 // Address calculated coordinate

	RAM #(		
		.DEPTH(PIXEL_COUNT), 				     // Set RAM depth to contain every pixel
		.DATA_WIDTH(PALETTE_ADDRESS_WIDTH),      // Set data width according to the color palette
		.ADDRESS_WIDTH(PIXEL_ADDRESS_WIDTH),     // Set address width according to the pixel count
		.MEMFILE({FILES_PATH, "image2.mem"})) // Memory initialization
	ImageData(
		.clk(clk), 						 // Falling edge of the 100 MHz clk
		.addr(imgAddress),					 // Image data address
		.dataOut(colorAddr),				 // Color palette address
		.wEn(1'b0)); 						 // We're always reading

    wire in_x = (x < x_square + 50 && x >= x_square) ? 1'b1 : 1'b0;
    wire in_y = (y < y_square + 50 && y >= y_square) ? 1'b1 : 1'b0;
//    parameter [PALETTE_ADDRESS_WIDTH-1:0] box_color = 'd137;
    wire[PALETTE_ADDRESS_WIDTH-1:0] new_colorAddr = (in_x && in_y) ?  {7'd0, textColorAddress} : colorAddr;

	// Color Palette to Map Color Address to 12-Bit Color
	wire[BITS_PER_COLOR-1:0] colorData; // 12-bit color data at current pixel

	RAM #(
		.DEPTH(PALETTE_COLOR_COUNT), 		       // Set depth to contain every color		
		.DATA_WIDTH(BITS_PER_COLOR), 		       // Set data width according to the bits per color
		.ADDRESS_WIDTH(PALETTE_ADDRESS_WIDTH),     // Set address width according to the color count
		.MEMFILE({FILES_PATH, "colors2.mem"}))  // Memory initialization
	ColorPalette(
		.clk(clk), 							   	   // Rising edge of the 100 MHz clk
		.addr(new_colorAddr),					       // Address from the ImageData RAM
		.dataOut(colorData),				       // Color at current pixel
		.wEn(1'b0)); 						       // We're always reading
	

	// Assign to output color from register if active
	wire[BITS_PER_COLOR-1:0] colorOut; 			  // Output color 
	assign colorOut = active ? colorData : 12'd0; // When not active, output black

	// Quickly assign the output colors to their channels using concatenation
	assign {VGA_R, VGA_G, VGA_B} = colorOut;
endmodule