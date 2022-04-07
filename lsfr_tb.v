module lsfr_tb;
    // inputs to the module (wire)
    wire x, y;
    // outputs of the module (wire)
    wire [4:0] z;
    wire [31:0] a;
    // Instantiate the module to testbench
    fibonacci_lfsr_5bit lsfr(.clk(x), .rst_n(y), .data(z));
    integer i; // Use a 32-Bit integer as the For Loop Variable
    integer fd_r;
    // Use the concatenation operator to quickly assign module inputs
    assign x = i[0]; // Cin = i[4], A= i[3:2], B = i[1:0]

    initial begin
        //assign a = $urandom() %100;
        for(i = 0; i < 256; i = i + 1) begin
            // Allow time for the outputs to stabilize
            #20;
            // Display the outputs for the current inputs
            $display("clk:%b data:%b random:%b", x, z, a);
        end
        
        assign fd_r = $fopen("words.txt", "r");

        // End the testbench
        $finish;
    end

    // Define output waveform properties
    initial begin
        // Output file name
        $dumpfile("lsfr.vcd");
        // Module to capture and what level, 0 means all wires
        $dumpvars(0, lsfr_tb);
    end
endmodule
    