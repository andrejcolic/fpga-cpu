module ps2 (
	input clk,
	input rst_n,
	input ps2_clk,
	input ps2_data,
	output reg [15:0] code
);

	reg [9:0] frame;
	reg [3:0] cnt;
	
	reg ps2_clk_s0, ps2_clk_s1;
	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			ps2_clk_s0 <= 1'b1;
			ps2_clk_s1 <= 1'b1;
		end else begin
			ps2_clk_s0 <= ps2_clk;
			ps2_clk_s1 <= ps2_clk_s0;
		end
	end
	wire kbd_clk = ps2_clk_s1;
	
	wire kbd_clk_re;
	red RED(
		.clk(clk),
		.rst_n(rst_n),
		.in(~kbd_clk),
		.out(kbd_clk_re)
	);
	
	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			frame <= 10'b0;
         cnt   <= 4'd0;
         code  <= 16'h0000;
		end 
		else if (kbd_clk_re) begin
			if (cnt == 4'd0 && ps2_data == 1'b0)
				cnt <= 4'd1;
			else if (cnt <= 4'd9) begin
				frame <= {ps2_data, frame[9:1]};
            cnt   <= cnt + 1'b1;
            end 
			else begin
				if (ps2_data == 1'b1) begin
					code <= {code[7:0], frame[8:1]};
               end
               cnt <= 4'd0;
            end
			end
		end

endmodule