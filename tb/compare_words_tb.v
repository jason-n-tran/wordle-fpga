`timescale 1 ns / 100 ps
module compare_words_tb;
    wire [31:0] guess, actual;
    wire [9:0] result;

    assign guess = {1'd1, 5'd0, 5'd1, 5'd2, 5'd3, 5'd0, 6'd0};
    assign actual = {1'd1, 5'd1, 5'd14, 5'd0, 5'd17, 5'd3, 6'd0};
    compare_words compare(.guess, .actual, .result);

    initial begin
        $dumpfile("compare_words.vcd");
        $dumpvars(0, compare_words_tb);
    end

endmodule