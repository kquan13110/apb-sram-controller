module apb_master(
    input pclk, 
    input rst,
    input [7:0] host_addr,
    input [15:0] host_wdata,
    input host_rw,
    input xfer_start,
    input pready,
    output [7:0] paddr,
    output [15:0] pwdata,
    output pwrite,
    output reg psel,
    output reg penable,
    output reg xfer_done
);
    reg [2:0] c_st, nx_st;

    parameter IDLE   = 3'b001;
    parameter SETUP  = 3'b010;
    parameter ACCESS = 3'b100;

    assign paddr = host_addr;
    assign pwdata = host_wdata;
    assign pwrite = host_rw;

    always @(posedge pclk, posedge rst) begin
        if (rst) 
            c_st <= IDLE;
        else 
            c_st <= nx_st;
    end

    always @* begin
        psel = 0;
        penable = 0;
        xfer_done = 0;
        nx_st = c_st;
        case (c_st)
            IDLE: begin
               if (xfer_start) begin
                    psel = 1;
                    penable = 0;
                    xfer_done = 0;
                    nx_st = SETUP;
               end
            end
            SETUP: begin
                psel = 1;
                penable = 1;
                xfer_done = 0;
                nx_st = ACCESS;
            end
            ACCESS: begin
                if (pready) begin
                    xfer_done = 1;
                    if (xfer_start) begin
                        nx_st = SETUP;
                        psel = 1;
                        penable = 0;
                    end else begin
                        nx_st = IDLE;
                        psel = 0;
                        penable = 0;
                    end 
                end
            end
        endcase
    end
endmodule