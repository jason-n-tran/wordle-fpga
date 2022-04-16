module artix_wordle #(parameter CORDW=10) (  // coordinate width
    input       clk,             // pixel clock
    input       reset,             // sim reset
    input       word1,
    input       word2,
    input       word3,
    input       word4,
    input       word5,
    input       word6,
    output      reg vga_hsync,
    output      reg vga_vsync,
    output      reg [3:0] vga_r,         // 4-bit red
    output      reg [3:0] vga_g,         // 4-bit green
    output      reg [3:0] vga_b          // 4-bit blue
    );

    localparam FILES_PATH = "C:/Users/rdl30/final-project-team-12/memfiles/";

	wire clk_pix; // 25MHz clock

	reg[1:0] pixCounter = 0;      // Pixel counter to divide the clock
    assign clk_pix = pixCounter[1]; // Set the clock high whenever the second bit (2) is high
	always @(posedge clk) begin
		pixCounter <= pixCounter + 1; // Since the reg is only 3 bits, it will reset every 8 cycles
	end

    // display sync signals and coordinates
    wire [CORDW-1:0] sx, sy;
    wire hsync, vsync, de;
    simple_480p display_inst (
        .clk_pix,
        .rst_pix(reset),
        .sx,
        .sy,
        .hsync,
        .vsync,
        .de
    );

    wire board_pix;

    reg [31:0] words_in [5:0];
    reg [31:0] actual;

    wire letter_pix;

    board  #(.FILES_PATH(FILES_PATH)) board(.clk(clk_pix), .sx(sx), .sy(sy), .pix(board_pix));

    reg[2:0] col;
    always @* begin
        if (sx < 10'd208)
            col = 0;
        else if (sx < 10'd287)
            col = 1; 
        else if (sx < 10'd366)
            col = 2; 
        else if (sx < 10'd445)
            col = 3; 
        else if (sx < 10'd524)
            col = 4; 
    end

    reg[2:0] row;
    always @* begin
        if (sy < 10'd88)
            row = 0;
        else if (sy < 10'd165)
            row = 1; 
        else if (sy < 10'd242)
            row = 2; 
        else if (sy < 10'd319)
            row = 3; 
        else if (sy < 10'd396)
            row = 4; 
        else
            row = 5; 
    end

    reg [4:0] char;
    reg [9:0] spr_x;
    reg [9:0] spr_y;

    localparam [49:0] x_coords = {10'd456, 10'd377, 10'd298, 10'd219, 10'd140};
    localparam [59:0] y_coords = {10'd401, 10'd324, 10'd247, 10'd170, 10'd93, 10'd16};
    
    integer i,j;
    always @(row, col) begin
        for (i = 0; i < 5; i = i+1) begin
            for (j = 0; j < 6; j = j + 1) begin
                if(col == i && row == j) begin
                    spr_x = x_coords[10*i +: 10];
                    spr_y = y_coords[10*j +: 10];
                    char = words_in[j][30-5*i -: 5];
                end
            end
        end
    end

    letter #(.FILES_PATH(FILES_PATH)) letter(.clk(clk_pix), .sx(sx), .sy(sy), .pix(letter_pix), .spr_x(spr_x), .spr_y(spr_y), .char(char));

    // letter backgrounds

    reg [9:0] result [5:0];
//    wire [9:0] res0;

    reg [51:0] actual_freq;
    integer m;
    initial begin
        actual_freq = 0;
        words_in[0] = word1;
        words_in[1] = word2;
        words_in[2] = word3;
        words_in[3] = word4;
        words_in[4] = word5;
        words_in[5] = word6;
        // words_in[0] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
        // words_in[1] = {1'd1, 5'd1, 5'd14, 5'd0, 5'd17, 5'd3, 6'd0};
        // words_in[2] = {1'd1, 5'd19, 5'd14, 5'd17, 5'd2, 5'd7, 6'd0};
        // words_in[3] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
        // words_in[4] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
        // words_in[5] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
        actual = {1'd1, 5'd1, 5'd14, 5'd0, 5'd17, 5'd3, 6'd0}; // word: board
        
        for(i = 0; i < 5; i = i +1)begin
            j = actual[30-5*i -: 5];
            actual_freq[2*j + 1 -: 1] = actual_freq[2*j + 1 -: 1] + 1;
        end
        for(m=0; m < 5; m = m+1)begin
            for (i = 0; i < 5; i = i+1) begin
                if (words_in[m][30-5*i -: 5] == actual[30-5*i -: 5]) begin
                    result[m][9-2*i -: 2] = 2'd2;
                end else if(actual_freq[words_in[m][30-5*i -: 5]*2+1 -: 1] > 0) begin
                    result[m][9-2*i -: 2] = 2'd1;
                end
                else begin
                    result[m][9-2*i -: 2] = 2'd0;
                end 
            end
        end
    end  
    
    wire [31:0] word_in_test =  {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
    wire [9:0] res_test;
    compare_words compare(.guess(word_in_test), .actual(actual), .result(res_test));


    reg square;
    reg [11:0] square_color;
    always @(sx,sy, row, col) begin
        square = words_in[row][31] && (sx >= 127+ col*79 && sx <= 192+79*col) && (sy >= 11+77*row && sy <= 75+77*row);
        case (result[row][9-col*2 -: 2])
            2'd2: square_color = 12'h6A6; // green
            2'd1: square_color = 12'hDC7; // yellow
            2'd0: square_color = 12'h777; // grey
            default: square_color = 12'hFFF;
        endcase
    end

    // drawing

    reg [3:0] paint_r, paint_g, paint_b;

    wire draw_letter = letter_pix && words_in[row][31]; 

    always @* begin
        paint_r = (draw_letter || board_pix) ? 4'h0 : (square) ? square_color[11:8]: 4'hF;
        paint_g = (draw_letter || board_pix) ? 4'h0 : (square) ? square_color[7:4]: 4'hF;
        paint_b = (draw_letter || board_pix) ? 4'h0 : (square) ? square_color[3:0]: 4'hF;
    end

    // SDL output (8 bits per colour channel)
    always @(posedge clk_pix    ) begin
        vga_hsync <= hsync;
        vga_vsync <= vsync;
        if (de) begin
            vga_r <= paint_r;
            vga_g <= paint_g;
            vga_b <= paint_b;
        end else begin  // VGA colour should be black in blanking interval
            vga_r <= 4'h0;
            vga_g <= 4'h0;
            vga_b <= 4'h0;
        end
    end

endmodule
