module top_wordle #(parameter CORDW=10) (  // coordinate width
    input       clk_pix,             // pixel clock
    input       sim_rst,             // sim reset
    output      reg [CORDW-1:0] sdl_sx,  // horizontal SDL position
    output      reg [CORDW-1:0] sdl_sy,  // vertical SDL position
    output      reg sdl_de,              // data enable (low in blanking interval)
    output      reg [7:0] sdl_r,         // 8-bit red
    output      reg [7:0] sdl_g,         // 8-bit green
    output      reg [7:0] sdl_b          // 8-bit blue
    );

    localparam FILES_PATH = "/home/raymond/Desktop/Duke/ECE350/wordle/memfiles/";

    // VGA Timing Generation for a Standard VGA Screen
	localparam 
		VIDEO_WIDTH = 640,  // Standard VGA Width
		VIDEO_HEIGHT = 480; // Standard VGA Height
    // Image Data to Map Pixel Location to Color Address
	localparam 
		PIXEL_COUNT = VIDEO_WIDTH*VIDEO_HEIGHT, 	             // Number of pixels on the screen
		PIXEL_ADDRESS_WIDTH = $clog2(PIXEL_COUNT)+1,           // Use built in log2 command
		BITS_PER_COLOR = 12, 	  								 // Nexys A7 uses 12 bits/color
		PALETTE_COLOR_COUNT = 256, 								 // Number of Colors available
		PALETTE_ADDRESS_WIDTH = $clog2(PALETTE_COLOR_COUNT)+1; // Use built in log2 Command

    // display sync signals and coordinates
    wire [CORDW-1:0] sx, sy;
    wire de;
    simple_480p display_inst (
        .clk_pix,
        .rst_pix(sim_rst),
        .sx,
        .sy,
        .hsync(),
        .vsync(),
        .de
    );


    wire [PIXEL_ADDRESS_WIDTH-1:0] imgAddress;
	wire [PALETTE_ADDRESS_WIDTH-1:0] colorAddr;
    wire [PALETTE_ADDRESS_WIDTH-1:0] imgData;

    assign imgAddress = sx + 640*sy;		
    // wire imgData;

    RAM #(		
		.DEPTH(PIXEL_COUNT), 				     // Set RAM depth to contain every pixel
		.DATA_WIDTH(1),      // Set data width according to the color palette
        .ADDRESS_WIDTH(PIXEL_ADDRESS_WIDTH),
		.MEMFILE({FILES_PATH, "board.mem"}),
        .READ_HEX(0) ) 
	ImageData(
		.clk(clk_pix), 						 // Falling edge of the 100 MHz clk
		.addr(imgAddress),					 // Image data address
		.dataOut(imgData),				 // Color palette address
        .dataIn(),
		.wEn(1'b0)); 						 // We're always reading

    reg pix;
    always @*
        pix = imgData;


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
    
    reg [3:0] paint_r, paint_g, paint_b;

    always @* begin
        paint_r = (pix) ? 4'h0 : 4'hF;
        paint_g = (pix) ? 4'h0 : 4'hF;
        paint_b = (pix) ? 4'h0 : 4'hF;
    end

    // SDL output (8 bits per colour channel)
    always @(posedge clk_pix) begin
        sdl_sx <= sx;
        sdl_sy <= sy;
        sdl_de <= de;
        sdl_r <= {2{paint_r}};  // double signal width from 4 to 8 bits
        sdl_g <= {2{paint_g}};
        sdl_b <= {2{paint_b}};
        // sdl_r <= {2{colorData[11:8]}};  // double signal width from 4 to 8 bits
        // sdl_g <= {2{colorData[7:4]}};
        // sdl_b <= {2{colorData[3:0]}};
    end
    // initial begin
    //      $dumpfile("board.vcd");
    //      $dumpvars();
    // end
    // assign sdl_r = {2{colorData[11:8]}};
    // assign sdl_g = {2{colorData[7:4]}};
    // assign sdl_b = {2{colorData[3:0]}};
    // assign {sdl_r, sdl_g, sdl_b} = colorData;

endmodule
