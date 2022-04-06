module board  #(parameter CORDW=10) (
    input clk,
    input [CORDW-1:0] sx,
    input [CORDW-1:0] sy,
    output pix
);
    localparam FILES_PATH = "/home/raymond/Desktop/Duke/ECE350/wordle/memfiles/";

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
		PALETTE_ADDRESS_WIDTH = $clog2(PALETTE_COLOR_COUNT)+1; // Use built in log2 Command

    wire [PIXEL_ADDRESS_WIDTH-1:0] imgAddress = sx + 640*sy;		
    
    RAM #(		
		.DEPTH(PIXEL_COUNT), 				     // Set RAM depth to contain every pixel
		.DATA_WIDTH(1),      // Set data width according to the color palette
        .ADDRESS_WIDTH(PIXEL_ADDRESS_WIDTH),
		.MEMFILE({FILES_PATH, "board.mem"}),
        .READ_HEX(0) ) 
	ImageData(
		.clk(clk), 						 // Falling edge of the 100 MHz clk
		.addr(imgAddress),					 // Image data address
		.dataOut(pix),				 // Color palette address
        .dataIn(1'bz),
		.wEn(1'b0)); 						 // We're always reading


endmodule

// // bread
//     RAM #(		
// 		.DEPTH(PIXEL_COUNT), 				     // Set RAM depth to contain every pixel
// 		.DATA_WIDTH(PALETTE_ADDRESS_WIDTH),      // Set data width according to the color palette
// 		.ADDRESS_WIDTH(PIXEL_ADDRESS_WIDTH),     // Set address width according to the pixel count
// 		.MEMFILE({FILES_PATH, "image.mem"})) // Memory initialization
// 	ImageData(
// 		.clk(clk_pix), 						 // Falling edge of the 100 MHz clk
// 		.addr(imgAddress),					 // Image data address
//         // .dataIn(),
// 		.dataOut(colorAddr),				 // Color palette address
// 		.wEn(1'b0)); 						 // We're always reading

// 	// Color Palette to Map Color Address to 12-Bit Color
// 	wire[BITS_PER_COLOR-1:0] colorData; // 12-bit color data at current pixel

// 	RAM #(
// 		.DEPTH(PALETTE_COLOR_COUNT), 		       // Set depth to contain every color		
// 		.DATA_WIDTH(BITS_PER_COLOR), 		       // Set data width according to the bits per color
// 		.ADDRESS_WIDTH(PALETTE_ADDRESS_WIDTH),     // Set address width according to the color count
// 		.MEMFILE({FILES_PATH, "colors.mem"}))  // Memory initialization
// 	ColorPalette(
// 		.clk(clk_pix), 							   	   // Rising edge of the 100 MHz clk
// 		.addr(colorAddr),					       // Address from the ImageData RAM
//         // .dataIn(),
// 		.dataOut(colorData),				       // Color at current pixel
// 		.wEn(1'b0)); 		
    