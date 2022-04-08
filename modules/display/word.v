module word #(parameter CORDW=10, parameter FILES_PATH = "") (
    input clk,
    input [31:0] word_in,
    input [2:0] guess,
    input [CORDW-1:0] sx,
    input [CORDW-1:0] sy,
    output pix
);
    wire [4:0] char1 = word_in[31:27];
    wire [4:0] char2 = word_in[26:22];
    wire [4:0] char3 = word_in[21:17];
    wire [4:0] char4 = word_in[16:12];
    wire [4:0] char5 = word_in[11:7];

    wire letter1_pix, letter2_pix, letter3_pix, letter4_pix, letter5_pix;

    wire [9:0] word_y = guess*78+ 16;

    letter #(.FILES_PATH(FILES_PATH)) letter1(.clk(clk), .sx(sx), .sy(sy), .pix(letter1_pix), .spr_x(10'd140), .spr_y(word_y), .char(char1));
    letter #(.FILES_PATH(FILES_PATH)) letter2(.clk(clk), .sx(sx), .sy(sy), .pix(letter2_pix), .spr_x(10'd220), .spr_y(word_y), .char(char2));
    letter #(.FILES_PATH(FILES_PATH)) letter3(.clk(clk), .sx(sx), .sy(sy), .pix(letter3_pix), .spr_x(10'd300), .spr_y(word_y), .char(char3));
    letter #(.FILES_PATH(FILES_PATH)) letter4(.clk(clk), .sx(sx), .sy(sy), .pix(letter4_pix), .spr_x(10'd380), .spr_y(word_y), .char(char4));
    letter #(.FILES_PATH(FILES_PATH)) letter5(.clk(clk), .sx(sx), .sy(sy), .pix(letter5_pix), .spr_x(10'd460), .spr_y(word_y), .char(char5));

    assign pix = letter1_pix || letter2_pix || letter3_pix || letter4_pix || letter5_pix;

endmodule