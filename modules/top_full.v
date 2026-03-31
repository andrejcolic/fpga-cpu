module top_full #(
   parameter DIVISOR = 50_000_000,
   parameter FILE_NAME  = "mem_init.mif",
   parameter ADDR_WIDTH = 6,
   parameter DATA_WIDTH = 16
)(
	input clk,
   input rst_n,
	input [1:0] kbd,
   input [2:0] btn,
   input [9:0] sw,
	output [13:0] mnt,
   output [9:0] led,
   output [27:0] hex
);

	wire reset_n = rst_n & ~sw[9];

   wire slow_clk;
   clk_div #(.DIVISOR(DIVISOR)) CLK_DIV (
		.clk (clk),
      .rst_n (reset_n),
      .out (slow_clk)
	);

   wire we;
   wire [ADDR_WIDTH-1:0] addr;
   wire [DATA_WIDTH-1:0] data;
   wire [DATA_WIDTH-1:0] mem_out;

	memory #(
		.FILE_NAME (FILE_NAME),
      .ADDR_WIDTH(ADDR_WIDTH),
      .DATA_WIDTH(DATA_WIDTH)
	) MEMORY (
      .clk (slow_clk),
      .rst_n (reset_n),
		.we (we),
      .addr (addr),
      .data (data),
      .out (mem_out)
	);

	wire [15:0] ps2_code;
	
	ps2 PS2(
		.clk(clk),
		.rst_n(reset_n),
		.ps2_clk(kbd[0]),
		.ps2_data(kbd[1]),
		.code(ps2_code)
	);
	 
	wire status;
	assign led[5] = status;
	wire control;
	wire [3:0] kb_num;
	
	scan_codes SCAN_CODES(
		.clk(clk),
		.rst_n(reset_n),
		.code(ps2_code),
		.status(status),
		.control(control),
		.num(kb_num)
	);

	wire [DATA_WIDTH-1:0]  cpu_out;
   wire [ADDR_WIDTH-1:0]  pc, sp;
	assign led[4:0] = cpu_out[4:0];
   assign led[9:6] = 5'b0;

   cpu #(
		.ADDR_WIDTH(ADDR_WIDTH),
      .DATA_WIDTH(DATA_WIDTH)
	) CPU (
      .clk (slow_clk),
      .rst_n (reset_n),
      .mem (mem_out),
      .in ({{(DATA_WIDTH-4){1'b0}}, kb_num[3:0]}),
		.control(control),
		.status(status),
      .we (we),
      .addr (addr),
      .data (data),
      .out (cpu_out),
      .pc (pc),
      .sp (sp)
	);


   wire [3:0] tens0, ones0;
   bcd BCD0 (
		.in  (pc),
      .tens(tens0),
      .ones(ones0)
   );

   wire [3:0] tens1, ones1;
   bcd BCD1 (
      .in  (sp),
      .tens(tens1),
      .ones(ones1)
   );

   ssd SSD0_L (
      .in (ones0),
      .out(hex[6:0])
   );

   ssd SSD0_U (
      .in (tens0),
      .out(hex[13:7])
   );

   ssd SSD1_L (
      .in (ones1),
      .out(hex[20:14])
   );

   ssd SSD1_U (
      .in (tens1),
      .out(hex[27:21])
   );
	
	wire [23:0] vga_code;
	
	color_codes COLOR_CODES (
		.num({1'b0, cpu_out[4:0]}),
		.code(vga_code)
	);
	
	vga VGA (
		.clk(clk),
		.rst_n(reset_n),
		.code(vga_code),
		.hsync(mnt[13]),
		.vsync(mnt[12]),
		.red(mnt[11:8]),
		.green(mnt[7:4]),
		.blue(mnt[3:0])
	);
	
	assign led[9:6] = 4'b0;

endmodule