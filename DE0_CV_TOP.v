module DE0_CV_TOP (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0,
    output [6:0] HEX1,
    output [6:0] HEX2,
    output [6:0] HEX3,
    inout        PS2_CLK,
    inout        PS2_DAT,
    output [3:0] VGA_R,
    output [3:0] VGA_G,
    output [3:0] VGA_B,
    output       VGA_HS,
    output       VGA_VS
);
 
    wire [13:0] mnt;
    wire [27:0] hex;
 
    top_full #(
        .DIVISOR  (5_000_000),
        .FILE_NAME("./tooling/mem_init.mif"),
        .ADDR_WIDTH(6),
        .DATA_WIDTH(16)
    ) top_inst (
        .clk  (CLOCK_50),
        .rst_n(KEY[0]),
        .kbd  ({PS2_DAT, PS2_CLK}),
        .btn  (KEY[3:1]),
        .sw   (SW),
        .mnt  (mnt),
        .led  (LEDR),
        .hex  (hex)
    );
 
    assign VGA_HS = mnt[13];
    assign VGA_VS = mnt[12];
    assign VGA_R  = mnt[11:8];
    assign VGA_G  = mnt[7:4];
    assign VGA_B  = mnt[3:0];
 
    assign HEX0 = hex[6:0];
    assign HEX1 = hex[13:7];
    assign HEX2 = hex[20:14];
    assign HEX3 = hex[27:21];
 
endmodule