module apb_slave #(parameter NWAIT = 0) (
	input pclk,
	input rst,
	input psel,
	input penable,
	input pwrite,
	input [7:0] paddr,
	input [15:0] pwdata,
	output reg [15:0] prdata,
	output reg pready
);
	parameter IDLE = 3'b001;
	parameter SETUP = 3'b010;
	parameter ACCESS = 3'b100;

	reg [2:0] cst, nxt;
	//assign pready = 1;
	//reg [15:0] mem [0:255];
	//logic [15:0] mem [0:255];
	reg acc_ena;
	reg [1:0] cnt, nxcnt; //count

	always @(posedge pclk or posedge rst) begin
		if (rst) begin
			cnt <= 0;
			cst <= IDLE;
		end else begin
			cst <= nxt;
			cnt <= nxcnt;
		end
	end

	sky130_sram_256x4_1r1w mem_i0 (.clk0(pclk), .csb0(~acc_ena | ~pwrite), .addr0(paddr), .din0(pwdata[3:0]),
					 .clk1(pclk), .csb1(~acc_ena | pwrite), .addr1(paddr), .dout1(prdata[3:0]));
	sky130_sram_256x4_1r1w mem_i1 (.clk0(pclk), .csb0(~acc_ena | ~pwrite), .addr0(paddr), .din0(pwdata[7:4]),
					 .clk1(pclk), .csb1(~acc_ena | pwrite), .addr1(paddr), .dout1(prdata[7:4]));
	sky130_sram_256x4_1r1w mem_i2 (.clk0(pclk), .csb0(~acc_ena | ~pwrite), .addr0(paddr), .din0(pwdata[11:8]),
					 .clk1(pclk), .csb1(~acc_ena | pwrite), .addr1(paddr), .dout1(prdata[11:8]));
	sky130_sram_256x4_1r1w mem_i3 (.clk0(pclk), .csb0(~acc_ena | ~pwrite), .addr0(paddr), .din0(pwdata[15:12]),
					 .clk1(pclk), .csb1(~acc_ena | pwrite), .addr1(paddr), .dout1(prdata[15:12]));
/*
	always @(posedge pclk) begin
		if (acc_ena) begin
			if (pwrite)
				mem[paddr] = pwdata;
			else
				prdata = mem[paddr];
		end
	end
*/

	always @* begin
		acc_ena = 0;
		nxcnt = cnt;
		pready = 1;
		nxt = cst;
		case (cst)
			IDLE: 
				begin
					if (psel)
						nxt = SETUP;
				end
			SETUP: 
				begin
					nxcnt = 0;
					if (penable) begin
						nxt = ACCESS;
					end
				end
			ACCESS:
				begin
					acc_ena = 1;
					if (cnt < NWAIT) begin
						pready = 0;
						nxcnt = cnt + 1;
					end else begin
						pready = 1;
						if (psel)
							nxt = SETUP;
						else
							nxt = IDLE;
					end
				end
		endcase
	end
endmodule
