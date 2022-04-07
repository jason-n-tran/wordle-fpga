module lfsr_tb;
    // inputs to the module (wire)
    wire x, y;
    // outputs of the module (wire)
    wire [11:0] z;
    // Instantiate the module to testbench
    lfsr rand(.clk(x), .rst(y), .randNum(z));
    integer i; // Use a 32-Bit integer as the For Loop Variable
    // Use the concatenation operator to quickly assign module inputs
    assign x = i[0]; // Cin = i[4], A= i[3:2], B = i[1:0]
    assign y = i == 1;
    initial begin
        //assign a = $urandom() %100;
        for(i = 0; i < 256; i = i + 1) begin
            // Allow time for the outputs to stabilize
            #20;
            // Display the outputs for the current inputs
            $display("clk:%b random:%d", x, z);
        end
        // End the testbench
        $finish;
    end

    // Define output waveform properties
    initial begin
        // Output file name
        $dumpfile("lfsr.vcd");
        // Module to capture and what level, 0 means all wires
        $dumpvars(0, lfsr_tb);
    end
endmodule
    