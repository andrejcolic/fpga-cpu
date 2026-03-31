module DE0_TOP (
    input        CLOCK_50,
    input  [2:0] BUTTON,
    input  [9:0] SW,
    output [9:0] LEDG,
    output [6:0] HEX0_D,
    output       HEX0_DP,
    output [6:0] HEX1_D,
    output       HEX1_DP,
    output [6:0] HEX2_D,
    output       HEX2_DP,
    output [6:0] HEX3_D,
    output       HEX3_DP,
    inout        PS2_KBCLK,
    inout        PS2_KBDAT,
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
        .rst_n(BUTTON[0]),
        .kbd  ({PS2_KBDAT, PS2_KBCLK}),
        .btn  (BUTTON),
        .sw   (SW),
        .mnt  (mnt),
        .led  (LEDG),
        .hex  (hex)
    );

    assign VGA_HS = mnt[13];
    assign VGA_VS = mnt[12];
    assign VGA_R  = mnt[11:8];
    assign VGA_G  = mnt[7:4];
    assign VGA_B  = mnt[3:0];

    assign HEX0_D = hex[6:0];
    assign HEX1_D = hex[13:7];
    assign HEX2_D = hex[20:14];
    assign HEX3_D = hex[27:21];

    assign HEX0_DP = 1'b1;
    assign HEX1_DP = 1'b1;
    assign HEX2_DP = 1'b1;
    assign HEX3_DP = 1'b1;

endmodule