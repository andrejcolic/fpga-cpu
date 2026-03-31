module vga (
   input clk,
   input rst_n,
   input [23:0] code,
   output hsync,
   output vsync,
   output reg [3:0] red,
   output reg [3:0] green,
   output reg [3:0] blue
);

   reg [10:0] h_cnt;
   reg [9:0] v_cnt;

   always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			h_cnt <= 10'd0;
         v_cnt <= 10'd0;
      end 
		else begin
			if (h_cnt == 1039) begin
				h_cnt <= 10'd0;
				if (v_cnt == 665)
					v_cnt <= 10'd0;
            else
					v_cnt <= v_cnt + 1'b1;
         end 
			else
				h_cnt <= h_cnt + 1'b1;
		end
	end

	assign hsync = (h_cnt > 855) && (h_cnt < 975);
	assign vsync = (v_cnt > 636) && (v_cnt < 642);

   wire display = (h_cnt < 800) && (v_cnt < 600);

   wire left = (h_cnt < 400);

   always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			red <= 4'b0;
         green <= 4'b0;
         blue <= 4'b0;
      end 
		else begin
			if (display) begin
				if (left) begin
					red <= code[23:20];
					green <= code[19:16];
					blue <= code[15:12];
				end
				else begin
					red <= code[11:8];
					green <= code[7:4];
					blue <= code[3:0];
				end
			end 
			else begin
				red <= 4'b0;
				green <= 4'b0;
				blue  <= 4'b0;
			end
		end
	end

endmodule