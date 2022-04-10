module compare_words (
    input [31:0] guess,
    input [31:0] actual,
    output reg [9:0] result
);

    reg [51:0] actual_freq;

    integer i;
    integer j;

    initial begin
        actual_freq = 0;
        for(i = 0; i < 5; i = i +1)begin
            j = actual[30-5*i -: 5];
            actual_freq[2*j + 1 -: 1] = actual_freq[2*j + 1 -: 1] + 1;
        end
    end
    
    initial begin
        for(i=0; i < 5; i = i+1)begin
            if (guess[30-5*i -: 5] == actual[30-5*i -: 5]) begin
                result[9-2*i -: 2] = 2'd2;
            end else if(actual_freq[guess[30-5*i -: 5]*2+1 -: 1] > 0) begin
                result[9-2*i -: 2] = 2'd1;
            end
            else begin
                result[9-2*i -: 2] = 2'd0;
            end
        end
    end

    
endmodule