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

    board  #(.FILES_PATH(FILES_PATH)) board(.clk(clk_pix), .sx(sx), .sy(sy), .pix(board_pix));

    word  #(.FILES_PATH(FILES_PATH)) word1 (.clk(clk_pix), .sx(sx), .sy(sy), .word_in( {5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 7'd0} ), .guess(3'd0), .pix(word_out1) );
    word  #(.FILES_PATH(FILES_PATH)) word2(.clk(clk_pix), .sx(sx), .sy(sy), .word_in( {5'd1, 5'd14, 5'd0, 5'd17, 5'd3, 7'd0} ), .guess(3'd1), .pix(word_out2) );
    word  #(.FILES_PATH(FILES_PATH)) word3(.clk(clk_pix), .sx(sx), .sy(sy), .word_in( {5'd19, 5'd14, 5'd17, 5'd2, 5'd7, 7'd0} ), .guess(3'd2), .pix(word_out3) );
    word  #(.FILES_PATH(FILES_PATH)) word4(.clk(clk_pix), .sx(sx), .sy(sy), .word_in( {5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 7'd0} ), .guess(3'd3), .pix(word_out4) );
    word  #(.FILES_PATH(FILES_PATH)) word5(.clk(clk_pix), .sx(sx), .sy(sy), .word_in( {5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 7'd0} ), .guess(3'd4), .pix(word_out5) );
    word  #(.FILES_PATH(FILES_PATH)) word6(.clk(clk_pix), .sx(sx), .sy(sy), .word_in( {5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 7'd0} ), .guess(3'd5), .pix(word_out6) );

    wire words = word_out1 || word_out2 || word_out3 || word_out4 || word_out5 || word_out6;

 
    reg [3:0] paint_r, paint_g, paint_b;

    always @* begin
        paint_r = (words || board_pix) ? 4'h0 : 4'hF;
        paint_g = (words || board_pix) ? 4'h0 : 4'hF;
        paint_b = (words || board_pix) ? 4'h0 : 4'hF;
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
