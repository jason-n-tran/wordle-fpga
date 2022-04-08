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

    wire board_pix, word_out1, word_out2, word_out3, word_out4, word_out5, word_out6;

    board  #(.FILES_PATH(FILES_PATH)) board(.clk(clk_pix), .sx(sx), .sy(sy), .pix(board_pix));
    // letter letter1(.clk(clk_pix), .sx(sx), .sy(sy), .pix(letter_pix), .spr_x(10'd140), .spr_y(10'd16), .char(5'd0));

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
    always @(posedge clk_pix) begin
        sdl_sx <= sx;
        sdl_sy <= sy;
        sdl_de <= de;
        sdl_r <= {2{paint_r}};  // double signal width from 4 to 8 bits
        sdl_g <= {2{paint_g}};
        sdl_b <= {2{paint_b}};
    end

endmodule
