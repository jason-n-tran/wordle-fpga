module counter(q, clk, reset, en);
    input clk, reset, en;
    output [4:0] q;
	
reg en_old, enable;
initial begin
	en_old <= 1'b0;
	enable <= 1'b0;
end
always @(posedge clk) begin
	enable <= 1'b0;
	if(en && en_old != en) begin
		enable <= 1'b1;
	end
	en_old <= en;
end

    tff tff0(.q(q[0]), .T(1'b1), .clk(clk), .en(enable), .clr(reset));

    tff tff1(.q(q[1]), .T(q[0]), .clk(clk), .en(enable), .clr(reset));

    wire q01;
    and q01(q01, q[0], q[1]);

    tff tff2(.q(q[2]), .T(q01), .clk(clk), .en(enable), .clr(reset));

    wire q012;
    and q012(q012, q01, q[2]);

    tff tff3(.q(q[3]), .T(q012), .clk(clk), .en(enable), .clr(reset));

    wire q0123;
    and q0123(q0123, q012, q[3]);
    tff tff4(.q(q[4]), .T(q0123), .clk(clk), .en(enable), .clr(reset));

endmodule
