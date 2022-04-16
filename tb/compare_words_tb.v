`timescale 1 ns / 100 ps
module compare_words_tb;
    wire [31:0] guess, actual;

    assign actual = {1'd1, 5'd1, 5'd14, 5'd0, 5'd17, 5'd3, 6'd0};

    wire [31:0] words_in [5:0];
    assign words_in[0] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
    assign words_in[1] = {1'd1, 5'd1, 5'd14, 5'd0, 5'd17, 5'd3, 6'd0};
    assign words_in[2] = {1'd1, 5'd19, 5'd14, 5'd17, 5'd2, 5'd7, 6'd0};
    assign words_in[3] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
    assign words_in[4] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};
    assign words_in[5] = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd4, 6'd0};

    wire [9:0] result [5:0];

    genvar compare_i;
    generate
        for(compare_i = 0; compare_i < 6; compare_i = compare_i + 1) begin: loop_compare
            compare_words compare(.guess(words_in[compare_i]), .actual(actual), .result(result[compare_i]));
        end
    endgenerate

    initial begin
        $dumpfile("compare_words.vcd");
        $dumpvars(0, compare_words_tb);
    end

endmodule