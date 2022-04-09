module read_words_tb;
    // inputs to the module (wire)
    wire x;
    wire[11:0] y;
    // outputs of the module (wire)
    wire [19:0] z;
    // Instantiate the module to testbench
    read_words reading(.clk(x), .randAddress(y), .word(z));
    integer i; // Use a 32-Bit integer as the For Loop Variable
    // Use the concatenation operator to quickly assign module inputs
    assign {y, x} = i[12:0]; // Cin = i[4], A= i[3:2], B = i[1:0]

    initial begin
        //assign a = $urandom() %100;
        for(i = 0; i < 10; i = i + 1) begin
            // Allow time for the outputs to stabilize
            #20;
            // Display the outputs for the current inputs
            $display("clk:%b randAddress:%b word:%b %h", x, y, z, z);

        end

        // End the testbench
        $finish;
    end

    // Define output waveform properties
    initial begin
        // Output file name
        $dumpfile("read_words.vcd");
        // Module to capture and what level, 0 means all wires
        $dumpvars(0, read_words_tb);
    end
endmodule
    