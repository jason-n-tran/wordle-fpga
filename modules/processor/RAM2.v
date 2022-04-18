`timescale 1ns / 1ps
module RAM2 #( parameter DATA_WIDTH = 32, ADDRESS_WIDTH = 12, DEPTH = 12956, MEMFILE = "", READ_HEX = 1) (
    input wire                     clk,
    input wire                     wEn,
    input wire [ADDRESS_WIDTH-1:0] addr,
    input wire [DATA_WIDTH-1:0]    dataIn,
    output reg [DATA_WIDTH-1:0]    dataOut = 0,
    output reg [DATA_WIDTH-1:0]    word1 = 0);
    
    reg[DATA_WIDTH-1:0] MemoryArray[0:DEPTH-1];
    
    integer i;
    initial begin
        if(MEMFILE > 0) begin
            if(READ_HEX == 1) begin
                $readmemh(MEMFILE, MemoryArray);
            end else begin
                $readmemb(MEMFILE, MemoryArray);
            end
        end else begin
            for (i = 0; i < DEPTH; i = i + 1) begin
                MemoryArray[i] = 0;
            end
        end
    end
    
    always @(posedge clk) begin
        if(wEn) begin
            MemoryArray[addr] <= dataIn;
        end else begin
            dataOut <= MemoryArray[addr];
            word1 <= MemoryArray[12947];
        end
    end
endmodule
