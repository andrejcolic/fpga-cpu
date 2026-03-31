module scan_codes (
   input clk,
   input rst_n,
   input [15:0] code,
   input status,
	output reg control,
	output reg [3:0] num
);

	wire released = (code[15:8] == 8'hF0);

	reg valid;
	reg [3:0] number;
	
   always @(*) begin
		valid = 1'b1;
		case (code[7:0])
			8'h45: number = 4'd0;
         8'h16: number = 4'd1;
         8'h1E: number = 4'd2;
         8'h26: number = 4'd3;
         8'h25: number = 4'd4;
         8'h2E: number = 4'd5;
         8'h36: number = 4'd6;
         8'h3D: number = 4'd7;
         8'h3E: number = 4'd8;
         8'h46: number = 4'd9;
			default: begin
				number   = 4'd0;
            valid = 1'b0;
         end
		endcase
	end

	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			control <= 1'b0;
			num <= 4'd0;
		end 
		else begin
			if (!status) begin
				control <= 1'b0;
			end 
			else if (released && valid) begin
				num     <= number;
            control <= 1'b1;
         end
		end
	end

endmodule