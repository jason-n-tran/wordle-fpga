module artix_wordle #(parameter CORDW=10) (  // coordinate width
    input       clk,             // pixel clock
    input       reset,             // sim reset
    output      reg vga_hsync,
    output      reg vga_vsync,
    output      reg [3:0] vga_r,         // 4-bit red
    output      reg [3:0] vga_g,         // 4-bit green
    output      reg [3:0] vga_b          // 4-bit blue
    );

    localparam FILES_PATH = "../../memfiles/";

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

        wire board_pix, word_out1, word_out2, word_out3, word_out4, word_out5, word_out6;
    wire [31:0] words_in [5:0];
    assign words_in[0] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
    assign words_in[1] = {1'd1, 5'd1, 5'd14, 5'd0, 5'd17, 5'd3, 6'd0};
    assign words_in[2] = {1'd1, 5'd19, 5'd14, 5'd17, 5'd2, 5'd7, 6'd0};
    assign words_in[3] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
    assign words_in[4] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
    assign words_in[5] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};

    wire letter_pix;

    board  #(.FILES_PATH(FILES_PATH)) board(.clk(clk_pix), .sx(sx), .sy(sy), .pix(board_pix));

    reg[2:0] col;
    always @* begin
        if (sx < 10'd220)
            col = 0;
        else if (sx < 10'd300)
            col = 1; 
        else if (sx < 10'd380)
            col = 2; 
        else if (sx < 10'd460)
            col = 3; 
        else if (sx < 10'd540)
            col = 4; 
    end

    reg[2:0] row;
    always @* begin
        if (sy < 10'd94)
            row = 0;
        else if (sy < 10'd172)
            row = 1; 
        else if (sy < 10'd250)
            row = 2; 
        else if (sy < 10'd328)
            row = 3; 
        else if (sy < 10'd406)
            row = 4; 
        else
            row = 5; 
    end

    reg [4:0] char;
    reg [9:0] spr_x;
    reg [9:0] spr_y;

    localparam [49:0] x_coords = {10'd460, 10'd380, 10'd300, 10'd220, 10'd140};
    localparam [59:0] y_coords = {10'd406, 10'd328, 10'd250, 10'd172, 10'd94, 10'd16};
    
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

    reg [3:0] paint_r, paint_g, paint_b;

    always @* begin
        paint_r = (letter_pix || board_pix) ? 4'h0 : 4'hF;
        paint_g = (letter_pix || board_pix) ? 4'h0 : 4'hF;
        paint_b = (letter_pix || board_pix) ? 4'h0 : 4'hF;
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
