module artix_wordle #(parameter CORDW=10) (
    input clk,
    input reset,
    input [31:0] word1, word2, word3, word4, word5, word6,
    input [31:0] actual,
    output reg vga_hsync, vga_vsync,
    output reg [3:0] vga_r, vga_g, vga_b
);

    wire clk_pix;
    reg [1:0] pixCounter = 0;
    assign clk_pix = pixCounter[1];
    always @(posedge clk) pixCounter <= pixCounter + 1;

    wire [CORDW-1:0] sx, sy;
    wire hsync, vsync, de;
    simple_480p display_inst (.clk_pix, .rst_pix(reset), .sx, .sy, .hsync, .vsync, .de);

    wire [31:0] words_in [5:0];
    assign words_in[0] = word1;
    assign words_in[1] = word2;
    assign words_in[2] = word3;
    assign words_in[3] = word4;
    assign words_in[4] = word5;
    assign words_in[5] = word6;

    reg [2:0] col, row;
    always @* begin
        col = (sx < 208) ? 0 : (sx < 287) ? 1 : (sx < 366) ? 2 : (sx < 445) ? 3 : 4;
        row = (sy < 88) ? 0 : (sy < 165) ? 1 : (sy < 242) ? 2 : (sy < 319) ? 3 : (sy < 396) ? 4 : 5;
    end

    reg [4:0] char;
    reg [9:0] spr_x, spr_y;
    localparam [49:0] x_coords = {10'd456, 10'd377, 10'd298, 10'd219, 10'd140};
    localparam [59:0] y_coords = {10'd401, 10'd324, 10'd247, 10'd170, 10'd93, 10'd16};

    always @* begin
        spr_x = x_coords[10*col +: 10];
        spr_y = y_coords[10*row +: 10];
        char = words_in[row][30-5*col -: 5];
    end

    wire letter_pix, board_pix;
    board board_inst (.clk(clk_pix), .sx(sx), .sy(sy), .pix(board_pix));
    letter letter_inst (.clk(clk_pix), .sx(sx), .sy(sy), .pix(letter_pix), .spr_x(spr_x), .spr_y(spr_y), .char(char));

    // Dynamic Color Calculation
    reg [1:0] letter_results [5:0][4:0];
    integer r, c, i;
    always @* begin
        for (r = 0; r < 6; r = r + 1) begin
            for (c = 0; c < 5; c = c + 1) begin
                if (words_in[r][30-5*c -: 5] == actual[30-5*c -: 5])
                    letter_results[r][c] = 2'd2; // Green
                else begin
                    letter_results[r][c] = 2'd0; // Default Grey
                    for (i = 0; i < 5; i = i + 1) begin
                        if (words_in[r][30-5*c -: 5] == actual[30-5*i -: 5])
                            letter_results[r][c] = 2'd1; // Yellow
                    end
                end
            end
        end
    end

    reg [11:0] square_color;
    always @* begin
        // Only show guess colors IF bit 0 (Submitted/Locked bit) is set
        if (words_in[row][31] && words_in[row][0]) begin
            case (letter_results[row][col])
                2'd2: square_color = 12'h6A6; // Green
                2'd1: square_color = 12'hDC7; // Yellow
                default: square_color = 12'h777; // Grey
            endcase
        end else if (words_in[row][31]) begin
            square_color = 12'hAAA; // Light grey (typing)
        end else begin
            square_color = 12'hFFF; // Empty
        end
    end

    wire square = (sx >= 127+ col*79 && sx <= 192+79*col) && (sy >= 11+77*row && sy <= 75+77*row);
    wire draw_letter = letter_pix && words_in[row][31];

    always @(posedge clk_pix) begin
        vga_hsync <= hsync;
        vga_vsync <= vsync;
        if (de) begin
            vga_r <= (draw_letter || board_pix) ? 4'h0 : (square) ? square_color[11:8] : 4'hF;
            vga_g <= (draw_letter || board_pix) ? 4'h0 : (square) ? square_color[7:4]  : 4'hF;
            vga_b <= (draw_letter || board_pix) ? 4'h0 : (square) ? square_color[3:0]  : 4'hF;
        end else begin
            vga_r <= 4'h0; vga_g <= 4'h0; vga_b <= 4'h0;
        end
    end
endmodule
