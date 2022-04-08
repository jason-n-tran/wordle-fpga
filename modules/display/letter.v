module letter  #(parameter CORDW=10, parameter FILES_PATH="") (
    input clk,
    input [4:0] char,
    input [CORDW-1:0] sx,
    input [CORDW-1:0] sy,
    input [CORDW-1:0] spr_x,
    input [CORDW-1:0] spr_y,
    output pix
);
    // localparam FILES_PATH = "/home/raymond/Desktop/Duke/ECE350/wordle/memfiles/";

    // VGA Timing Generation for a Standard VGA Screen
	localparam 
		VIDEO_WIDTH = 640,  // Standard VGA Width
		VIDEO_HEIGHT = 480; // Standard VGA Height
    // Image Data to Map Pixel Location to Color Address
	localparam 
		PIXEL_COUNT = VIDEO_WIDTH*VIDEO_HEIGHT, 	             // Number of pixels on the screen
		PIXEL_ADDRESS_WIDTH = $clog2(PIXEL_COUNT),           // Use built in log2 command
		BITS_PER_COLOR = 12, 	  								 // Nexys A7 uses 12 bits/color
		PALETTE_COLOR_COUNT = 256, 								 // Number of Colors available
		PALETTE_ADDRESS_WIDTH = $clog2(PALETTE_COLOR_COUNT)+1, // Use built in log2 Command
        CHARACTER_COUNT = 50*50*94, // 36 characters 94 sprites
		CHARACTER_ADDRESS_WIDTH = $clog2(CHARACTER_COUNT) + 1,
		CHARACTER_DATA_WIDTH = 50*50;

    wire [PIXEL_ADDRESS_WIDTH-1:0] imgAddress = sx + 640*sy;		
    wire imgData;
    // TODO: FIGURE OUT HOW TO SELECT A SINGLE LETTER

	RAM #(		
		.DEPTH(CHARACTER_COUNT), 				     // Set RAM depth to contain every char
		.DATA_WIDTH(1),      // Set data width according to the color palette
		.ADDRESS_WIDTH(CHARACTER_ADDRESS_WIDTH+1),     // Set address with according to the pixel count
		.MEMFILE({FILES_PATH, "sprites.mem"}),
        .READ_HEX(0) ) 
    SpriteData(
        .clk(clk), 						 // Falling edge of the 100 MHz clk
		.addr((65+char-33)*50*50 + (sx-spr_x) + (sy-spr_y)*50),					 // Image data address
        // .addr(img),					 // Image data address
		.dataOut(imgData),				 // Color palette address
        .dataIn(),
		.wEn(1'b0)						 // We're always reading
    );

    wire inX = (sx > spr_x) && (sx < spr_x+50);
    wire inY = (sy > spr_y) && (sy < spr_y+50);
    assign pix = inX && inY && imgData;


endmodule