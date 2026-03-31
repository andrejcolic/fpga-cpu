module cpu #(
	parameter ADDR_WIDTH = 6,
	parameter DATA_WIDTH = 16
)(
	input clk,
	input rst_n,
	input [DATA_WIDTH-1:0] mem,
	input [DATA_WIDTH-1:0] in,
	input control,
	output reg status,
	output reg we,
	output [ADDR_WIDTH-1:0] addr,
	output reg [DATA_WIDTH-1:0] data,
	output reg [DATA_WIDTH-1:0] out,
	output [ADDR_WIDTH-1:0] pc,
	output [ADDR_WIDTH-1:0] sp
);

	reg [ADDR_WIDTH-1:0] pc_in;
   reg pc_ld, pc_inc;
   wire [ADDR_WIDTH-1:0] pc_out;
   register #(.DATA_WIDTH(ADDR_WIDTH)) PC_REG (
      .clk(clk), .rst_n(rst_n), .in(pc_in),
      .cl(1'b0), .ld(pc_ld), .inc(pc_inc), .dec(1'b0),
      .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
      .out(pc_out)
   );
   assign pc = pc_out;
	
	reg [ADDR_WIDTH-1:0] sp_in;
   reg sp_ld, sp_inc, sp_dec;
	wire [ADDR_WIDTH-1:0] sp_out;
   register #(.DATA_WIDTH(ADDR_WIDTH)) SP_REG (
		.clk(clk), .rst_n(rst_n), .in(sp_in),
      .cl(1'b0), .ld(sp_ld), .inc(sp_inc), .dec(sp_dec),
      .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
		.out(sp_out)
   );
   assign sp = sp_out;
	
	reg [31:0] ir_in;
   reg ir_ld;
   wire [31:0] ir_out;
   register #(.DATA_WIDTH(32)) IR_REG (
		.clk(clk), .rst_n(rst_n), .in(ir_in),
      .cl(1'b0), .ld(ir_ld), .inc(1'b0), .dec(1'b0),
      .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
      .out(ir_out)
   );
	
	reg [ADDR_WIDTH-1:0] mar_in;
   reg mar_ld;
   wire [ADDR_WIDTH-1:0] mar_out;
   register #(.DATA_WIDTH(ADDR_WIDTH)) MAR_REG (
      .clk(clk), .rst_n(rst_n), .in(mar_in),
      .cl(1'b0), .ld(mar_ld), .inc(1'b0), .dec(1'b0),
      .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
      .out(mar_out)
   );
	assign addr = mar_out;
	
	reg [DATA_WIDTH-1:0] mdr_in;
   reg mdr_ld;
   wire [DATA_WIDTH-1:0] mdr_out;
   register #(.DATA_WIDTH(DATA_WIDTH)) MDR_REG (
      .clk(clk), .rst_n(rst_n), .in(mdr_in),
      .cl(1'b0), .ld(mdr_ld), .inc(1'b0), .dec(1'b0),
      .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
      .out(mdr_out)
   );
	
	
	reg [DATA_WIDTH-1:0] a_in;
   reg a_ld;
   wire [DATA_WIDTH-1:0] a_out;
   register #(.DATA_WIDTH(DATA_WIDTH)) A_REG (
		.clk(clk), .rst_n(rst_n), .in(a_in),
      .cl(1'b0), .ld(a_ld), .inc(1'b0), .dec(1'b0),
      .sr(1'b0), .ir(1'b0), .sl(1'b0), .il(1'b0),
      .out(a_out)
    );

	
	wire [3:0] opcode = ir_out[15:12];
	wire [3:0] X = ir_out[11:8];
   wire [3:0] Y = ir_out[7:4];
   wire [3:0] Z = ir_out[3:0];

   localparam [5:0]
		INIT = 6'd0,
		FETCH1 = 6'd1, 
      FETCH_W = 6'd2, 
      FETCH2 = 6'd3,   
      DECODE = 6'd4,

      RD_Y_W = 6'd5,  
      RD_Y_I = 6'd6,  
      RD_Y_IW = 6'd7, 
      RD_Y = 6'd8, 

      RD_Z_W = 6'd9, 
      RD_Z_I = 6'd10, 
      RD_Z_IW = 6'd11,
      RD_Z = 6'd12, 

      WR_X_I_W = 6'd13,
      WR_X_I = 6'd14,
      WR_X = 6'd15,

      IN_I_W = 6'd16,
      IN_I = 6'd17,
      IN_W = 6'd18,

      OUT_W = 6'd19,
      OUT_I = 6'd20,
      OUT_IW = 6'd21,
      OUT_R = 6'd22,

      STOP_X = 6'd23,
      STOP_X_W = 6'd24,
      STOP_X_I = 6'd25,
      STOP_X_IW = 6'd26,
      STOP_RX = 6'd27,
      STOP_Y = 6'd28,
      STOP_Y_W = 6'd29,
      STOP_Y_I = 6'd30,
      STOP_Y_IW = 6'd31,
      STOP_RY = 6'd32,
      STOP_Z = 6'd33,
      STOP_Z_W = 6'd34,
      STOP_Z_I = 6'd35,
      STOP_Z_IW = 6'd36,
      STOP_RZ = 6'd37,

      HALT = 6'd38,
		
		BEQ_FETCH_W  = 6'd39,
		BEQ_FETCH    = 6'd40,
		BEQ_RD_X_W  = 6'd41,
		BEQ_RD_X_I  = 6'd42,
		BEQ_RD_X_IW = 6'd43,
		BEQ_RD_X    = 6'd44,
		BEQ_RD_Y_W  = 6'd45,
		BEQ_RD_Y_I  = 6'd46,
		BEQ_RD_Y_IW = 6'd47,
		BEQ_RD_Y    = 6'd48,
		
		PUSH_RD_W  = 6'd49,
		PUSH_RD = 6'd50,
		PUSH_WR = 6'd51,
		
		POP_MAR = 6'd52,
		POP_W = 6'd53,
		POP_RD = 6'd54,
		POP_WR = 6'd55;

	reg [5:0] state_reg, state_next;
   reg [DATA_WIDTH-1:0] out_next;

   always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			state_reg <= INIT;
         out       <= {DATA_WIDTH{1'b0}};
      end 
		else begin
			state_reg <= state_next;
         out       <= out_next;
      end
	end

	always @(*) begin
		pc_ld = 1'b0; pc_inc = 1'b0;
      sp_ld = 1'b0; sp_inc = 1'b0; sp_dec = 1'b0;
      ir_ld = 1'b0;
      mar_ld = 1'b0;
      mdr_ld = 1'b0;
      a_ld = 1'b0;
      out_next = out;
      state_next = state_reg;
		status = 1'b0;
      we = 1'b0;
      data = {DATA_WIDTH{1'b0}};

		case (state_reg)
			INIT: begin
				pc_in  = {{(ADDR_WIDTH-4){1'b0}}, 4'd8};
            pc_ld  = 1'b1;
            state_next = FETCH1;
         end

			FETCH1: begin
				mar_in = pc_out;
            mar_ld = 1'b1;
            state_next = FETCH_W;
         end
	
			FETCH_W: state_next = FETCH2;
				
         FETCH2: begin
				ir_in  = {ir_out[31:16], mem};
            ir_ld  = 1'b1;
            pc_inc = 1'b1;
            state_next = DECODE;
         end
			
         DECODE: begin
            case (opcode)
					4'b0000,
               4'b0001,
               4'b0010,
               4'b0011,
               4'b0100: begin
						mar_in = {3'b0, Y[2:0]};
						mar_ld = 1'b1;
                  state_next = RD_Y_W;
               end
               4'b0111: begin
                  mar_in = {3'b0, X[2:0]};
						mar_ld = 1'b1;
                  state_next = X[3] ? IN_I_W : IN_W;
               end
               4'b1000: begin
						if (X == 4'b0000) begin
							out_next = a_out;
							state_next = FETCH1;
						end
						else begin
							mar_in = {3'b0, X[2:0]};
							mar_ld = 1'b1;
							state_next = OUT_W;
						end
               end
					4'b0101: begin
						mar_in = pc_out;
						mar_ld = 1'b1;
						state_next = BEQ_FETCH_W;
					end
					4'b1001: begin
						mar_in = {3'b0, X[2:0]};
						mar_ld = 1'b1;
						state_next = PUSH_RD_W;
					end
					4'b1010: begin
						sp_dec = 1'b1;
						state_next = POP_MAR;
					end
               4'b1111: begin
						state_next = STOP_X;
               end
               default: state_next = FETCH1;
				endcase
			end

          
			RD_Y_W: state_next = Y[3] ? RD_Y_I : RD_Y;

			RD_Y_I: begin
				mar_in = mem[ADDR_WIDTH-1:0];
				mar_ld = 1'b1;
				state_next = RD_Y_IW;
			end

			RD_Y_IW: state_next = RD_Y;

			RD_Y: begin
				mdr_in = mem;
				mdr_ld = 1'b1;
				mar_in = {3'b0, Z[2:0]};
				mar_ld = 1'b1;
				state_next = RD_Z_W;
			end

			RD_Z_W: state_next = Z[3] ? RD_Z_I : RD_Z;

			RD_Z_I: begin
				mar_in = mem[ADDR_WIDTH-1:0];
				mar_ld = 1'b1;
				state_next = RD_Z_IW;
			end

			RD_Z_IW: state_next = RD_Z;

			RD_Z: begin
				case (opcode)
					4'b0000: a_in = mdr_out;       
					4'b0001: a_in = mdr_out + mem;
					4'b0010: a_in = mdr_out - mem;    
					4'b0011: a_in = mdr_out * mem;  
					default:  a_in = mdr_out;        
				endcase
				a_ld   = 1'b1;
				mar_in = {3'b0, X[2:0]};
				mar_ld = 1'b1;
				state_next = X[3] ? WR_X_I_W : WR_X;
			end
			
			WR_X_I_W: state_next = WR_X_I;

			WR_X_I: begin
				mar_in = mem[ADDR_WIDTH-1:0];
				mar_ld = 1'b1;
				state_next = WR_X;
			end

			WR_X: begin
				we = 1'b1;
				data = a_out;
				state_next = FETCH1;
			end

			IN_I_W: state_next = IN_I;

			IN_I: begin
				mar_in = mem[ADDR_WIDTH-1:0];
				mar_ld = 1'b1;
				state_next = IN_W;
			end

			IN_W: begin
				status = 1'b1;
				if(control) begin
					we = 1'b1;
					data = in;
					state_next = FETCH1;
					status = 1'b0;
				end
			end
			 
			OUT_W: state_next = X[3] ? OUT_I : OUT_R;

			OUT_I: begin
				mar_in = mem[ADDR_WIDTH-1:0];
				mar_ld = 1'b1;
				state_next = OUT_IW;
			end
			
			OUT_IW: state_next = OUT_R;

			OUT_R: begin
				out_next   = mem;
				state_next = FETCH1;
			end

			STOP_X: begin
				if (X != 4'b0000) begin
					mar_in = {3'b0, X[2:0]};
					mar_ld = 1'b1;
					state_next = STOP_X_W;
				end 
				else begin
					state_next = STOP_Y;
				end
			end

			STOP_X_W: state_next = X[3] ? STOP_X_I : STOP_RX;

			STOP_X_I: begin
				mar_in = mem[ADDR_WIDTH-1:0];
				mar_ld = 1'b1;
				state_next = STOP_X_IW;
			end

			STOP_X_IW: state_next = STOP_RX;

			STOP_RX: begin
				out_next = mem;
				state_next = STOP_Y;
			end

			STOP_Y: begin
				if (Y != 4'b0000) begin
					mar_in = {3'b0, Y[2:0]};
					mar_ld = 1'b1;
					state_next = STOP_Y_W;
				end 
				else begin
					state_next = STOP_Z;
				end
			end

			STOP_Y_W: state_next = Y[3] ? STOP_Y_I : STOP_RY;

			STOP_Y_I: begin
				mar_in = mem[ADDR_WIDTH-1:0];
				mar_ld = 1'b1;
				state_next = STOP_Y_IW;
			end

			STOP_Y_IW: state_next = STOP_RY;

			STOP_RY: begin
				out_next = mem;
				state_next = STOP_Z;
			end

			STOP_Z: begin
				if (Z != 4'b0000) begin
					mar_in = {3'b0, Z[2:0]};
					mar_ld = 1'b1;
					state_next = STOP_Z_W;
				end 
				else begin
					state_next = HALT;
				end
			end

			STOP_Z_W: state_next = Z[3] ? STOP_Z_I : STOP_RZ;

			STOP_Z_I: begin
				mar_in = mem[ADDR_WIDTH-1:0];
				mar_ld = 1'b1;
				state_next = STOP_Z_IW;
			end

			STOP_Z_IW: state_next = STOP_RZ;

			STOP_RZ: begin
				out_next   = mem;
				state_next = HALT;
			end

			HALT: state_next = HALT;
			
			BEQ_FETCH_W: state_next = BEQ_FETCH;

			BEQ_FETCH: begin
				ir_in   = {mem, ir_out[15:0]};
				ir_ld   = 1'b1;
				pc_inc  = 1'b1; 
				mar_in  = {3'b0, X[2:0]};
				mar_ld  = 1'b1;
				state_next = BEQ_RD_X_W;
			end

			BEQ_RD_X_W: state_next = X[3] ? BEQ_RD_X_I : BEQ_RD_X;

			BEQ_RD_X_I: begin
				mar_in     = mem[ADDR_WIDTH-1:0];
				mar_ld     = 1'b1;
				state_next = BEQ_RD_X_IW;
			end

			BEQ_RD_X_IW: state_next = BEQ_RD_X;

			BEQ_RD_X: begin
				a_in       = mem;
				a_ld       = 1'b1;
				mar_in     = {3'b0, Y[2:0]};
				mar_ld     = 1'b1;
				state_next = BEQ_RD_Y_W;
			end

			BEQ_RD_Y_W: state_next = Y[3] ? BEQ_RD_Y_I : BEQ_RD_Y;

			BEQ_RD_Y_I: begin
				mar_in     = mem[ADDR_WIDTH-1:0];
				mar_ld     = 1'b1;
				state_next = BEQ_RD_Y_IW;
			end

			BEQ_RD_Y_IW: state_next = BEQ_RD_Y;

			BEQ_RD_Y: begin
				if (a_out == mem) begin
					pc_in = ir_out[ADDR_WIDTH-1+16:16];
					pc_ld = 1'b1;
				end
				state_next = FETCH1;
			end
			
			PUSH_RD_W: state_next = PUSH_RD;
			
			PUSH_RD: begin
				a_in = mem;
				a_ld = 1'b1;
				mar_in = sp_out;
				mar_ld = 1'b1;
				state_next = PUSH_WR;
			end
			
			PUSH_WR: begin
				we = 1'b1;
				data = a_out;
				sp_inc = 1'b1;
				state_next = FETCH1;
			end
			
			POP_MAR: begin
				mar_in = sp_out;
				mar_ld = 1'b1;
				state_next = POP_W;
			end
			
			POP_W: state_next = POP_RD;
			
			POP_RD: begin
				a_in = mem;
				a_ld = 1'b1;
				mar_in = {3'b0, X[2:0]};
				mar_ld = 1'b1;
				state_next = POP_WR;
			end
			
			POP_WR: begin
				we = 1'b1;
				data = a_out;
				state_next = FETCH1;
			end

			default: state_next = FETCH1;

		endcase
	end

endmodule