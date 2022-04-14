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
	inout ps2_data, 
	//output ready_LED,
	output LED0, output LED1, output LED2, output LED3, output LED4, output LED5, output LED6, output LED7,
	output LED8, output LED9, output LED10, output LED11, output LED12, output LED13, output LED14, output LED15);
	
	// Lab Memory Files Location
	localparam FILES_PATH = "C:/Users/jnt12/project_1/";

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
	   randNumb <= 12'b0;
	end
	
	reg upold, downold, leftold, rightold;
	wire[11:0] randomNumber;
	reg[11:0] randNumb;
	
    lfsr(.clk(clk), .rst(right), .randNum(randomNumber));
	
	always @(posedge clk) begin
        if(up && upold != up) begin
            y_square0 = y_square0 -1;
            
            #100;
        end
        
        else if(down && downold !=down) begin
            y_square0 = y_square0 +1;
            randNumb <= randomNumber;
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
	
	assign LED0 = randNumb[0];
	assign LED1 = randNumb[1];
	assign LED2 = randNumb[2];
	assign LED3 = randNumb[3];
	assign LED4 = randNumb[4];
	assign LED5 = randNumb[5];
	assign LED6 = randNumb[6];
	assign LED7 = randNumb[7];
	assign LED8 = randNumb[8];
	assign LED9 = randNumb[9];
	assign LED10 = randNumb[10];
	assign LED11 = randNumb[11];
	ila_0 debug(.clk(clk), .probe0(randomNumber), .probe1(randNumb));
	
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

    /*wire [7:0] rx_data;
	wire read_data;
	reg [7:0] rx_val;
	reg [7:0] rx_val1;
	reg [7:0] rx_val2;
	reg [7:0] rx_val3;
	reg [7:0] rx_val4;
	reg [7:0] rx_val5;
	reg [2:0] i;
	initial begin
        i <= 3'b0;
    end
	always @(posedge read_data) begin
	   if(rx_data[7] && !rx_data[2]) begin
	       rx_val4 <= rx_val3;
	       #10
	       rx_val2 <= rx_val1;
	       #10
	       rx_val <= rx_data;


	       i <= i+1;
	       if(i==4) i <= 0;
	   end
	end
	wire[7:0] w0, w1, w2, w3, w4, w5;
	assign w0 = rx_val;
	assign w1 = rx_val1;
	assign w2 = rx_val2;
	assign w3 = rx_val3;
	assign w4 = rx_val4;
	assign w5 = rx_val5;
	always @(negedge read_data) begin
	   if(rx_data[7] && !rx_data[2]) begin
	       rx_val5 <= rx_val4;
	       #10
	       rx_val3 <= rx_val2;
	       #10
	       rx_val1 <= rx_val;
	   end
	end
	
	Ps2Interface ps2(.ps2_clk(ps2_clk), .ps2_data(ps2_data), .clk(clk), .rst(), .tx_data(), .write_data(), .rx_data(rx_data), .read_data(read_data), .busy(), .err());
	//assign ready_LED = (rx_val == 8'hF0);
	//ila_1 debug(.clk(clk), .probe0(rx_val), .probe1(rx_val1), .probe2(rx_val2), .probe3(rx_val3), .probe4(rx_val4), .probe5(rx_val5), .probe6(rx_data), .probe7({7'd0, read_data}), .probe8(8'd0), .probe9(8'd0));
	assign LED0 = rx_val1[0]; //(rx_val2[0] == 1'b0); //
	assign LED1 = rx_val1[1]; //(rx_val2[1] == 1'b0); //
	assign LED2 = rx_val1[2]; //(rx_val2[2] == 1'b0); //
	assign LED3 = rx_val1[3]; //(rx_val2[3] == 1'b0); //
	assign LED4 = rx_val1[4]; //(rx_val2[4] == 1'b0); //
	assign LED5 = rx_val1[5]; //(rx_val2[5] == 1'b0); //
	assign LED6 = rx_val1[6]; //(rx_val2[6] == 1'b0); //
	assign LED7 = rx_val1[7]; //(rx_val2[7] == 1'b0); //
	assign LED8 = rx_data[0]; //(rx_val2[0] == 1'b1); //
	assign LED9 = rx_data[1]; //(rx_val2[1] == 1'b1); //
	assign LED10 = rx_data[2]; //(rx_val2[2] == 1'b1); //
	assign LED11 = rx_data[3]; //(rx_val2[3] == 1'b1); //
	assign LED12 = rx_data[4]; //(rx_val2[4] == 1'b1); //
	assign LED13 = rx_data[5]; //(rx_val2[5] == 1'b1); //
	assign LED14 = rx_data[6]; //(rx_val2[6] == 1'b1); //
	assign LED15 = rx_data[7]; //(rx_val2[7] == 1'b1); //
    
//    wire rx 
		
	RAM #(		
		.DEPTH(256), 				    
		.DATA_WIDTH(7),     
		.ADDRESS_WIDTH(8),    
		.MEMFILE({FILES_PATH, "ascii.mem"})) // Memory initialization
    asciiData(
        .clk(clk), 						 // Falling edge of the 100 MHz clk
		.addr({1'b0, rx_val2[6:0]}),					 // Image data address
		.dataOut(asciiAddress),				 // Color palette address
		.wEn(1'b0)						 // We're always reading
    );*/
	wire[6:0] asciiAddress, ascii1;
	wire letter_ready;
	//Keyboard_input kbin(.clk(clk), .ps2_clk(ps2_clk), .ps2_data(ps2_data), .ascii_val0(asciiAddress), .ascii_val1(ascii1), 
	//.LED0(LED0), .LED1(LED1), .LED2(LED2), .LED3(LED3), .LED4(LED4), .LED5(LED5), .LED6(LED6), .LED7(LED7), .LED8(LED8), .LED9(LED9), .LED10(LED10), .LED11(LED11), .LED12(LED12), .LED13(LED13), .LED14(LED14), .LED15(LED15), .letter_ready(letter_ready));
	Keyboard_input kbin(.clk(clk), .ps2_clk(ps2_clk), .ps2_data(ps2_data), .ascii_val0(asciiAddress), .ascii_val1(ascii1)); 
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
