module read_words_tb;
    // inputs to the module (wire)
    wire x, y;
    wire[11:0] z, b;
    // outputs of the module (wire)
    wire [31:0] a;
    // Instantiate the module to testbench
    lfsr rand(.clk(x), .rst(y), .randNum(z));
    read_words reading(.clk(x), .randAddress(z), .word(a));
    //read_words reading(.clk(x), .randAddress(b), .word(a));
    integer i; // Use a 32-Bit integer as the For Loop Variable
    // Use the concatenation operator to quickly assign module inputs
    assign b = i[12:1];
    assign x = i[0]; // Cin = i[4], A= i[3:2], B = i[1:0]
    assign y = i == 1;

    initial begin
        //assign a = $urandom() %100;
        for(i = 0; i < 256; i = i + 1) begin
            // Allow time for the outputs to stabilize
            #20;
            // Display the outputs for the current inputs
            $display("clk:%b rst:%b randAddress:%b word:%b", x, y, z, a);
            //$display("clk:%b rst:%b randAddress:%b word:%b", x, y, b, a);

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
    