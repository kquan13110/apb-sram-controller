`define PERIOD 10
`timescale 1ns/10ps
module tb;
    reg pclk, rst, psel, penable, pwrite;
    reg [7:0] paddr, disp_addr;
    reg [15:0] pwdata;
    wire [15:0] prdata;
    wire pready;
    event rd_data;
    integer i;

    reg xfer_start, xfer_done;
    reg [2:0] c_st, nx_st;
    reg  host_rw;
    reg [15:0] host_wdata;
    reg [7:0] host_addr;

    initial begin
        pclk = 1;
        forever
            #(`PERIOD/2) pclk = ~pclk;
    end

    apb_master MASTER (pclk, rst,host_addr, host_wdata, host_rw, xfer_start, pready, paddr, pwdata, pwrite, psel, penable, xfer_done);
    apb_slave #(2) DUT (pclk, rst, psel, penable, pwrite, paddr, pwdata, prdata, pready);

    initial begin
        $dumpfile("apb.vcd");
        $dumpvars(0, tb);
    end
    
    task apb_xfer(input [7:0] addr, input[15:0] wdata, input rw);
        begin
            host_addr = addr;
            host_wdata = wdata;
            host_rw = rw;
            xfer_start =1;
            #(`PERIOD);
            while (!xfer_done)
                #(`PERIOD);
            if (!rw) begin
                -> rd_data;
                disp_addr = paddr;
            end
        end 
    endtask

    reg [15:0] plot_data, sin_data;

    initial begin
        forever 
            // @(rd_data) #(2*`PERIOD) $display("addr=%0d; rdata=%h", disp_addr, prdata);
            @(rd_data) #(2*`PERIOD) plot_data = prdata;
    end

    reg [15:0] sinc_data;

    initial begin
        rst = 1;
        xfer_start = 0;
        host_addr = 0;
        host_wdata = 0;
        host_rw = 0;
        #0.1;
		#(`PERIOD * 2); 
        rst = 0;
        #(`PERIOD * 2);

        // apb_xfer(0, 100, 1);
        // apb_xfer(1, 200, 1);
        // #(`PERIOD * 2);
        // apb_xfer(0,0,0);
        // apb_xfer(1,0,0);

        for (i=0; i<256; i=i+1) begin
            if (i==128)
				sin_data = $pow(2,15)-1;
			else
				sin_data = $sin((i-128)*2.0*$acos(-1)/64.0)*($pow(2,15)-1)/((i-128)*2.0*$acos(-1)/64.0);
			apb_xfer(i, sin_data, 1);
        end
        xfer_start = 0;
        #(`PERIOD * 2);
        for (i=0; i<256; i=i+1)
            apb_xfer(i,0,0);
        for (i=0; i<256; i=i+1)
            apb_xfer(i,0,0);
        for (i=0; i<256; i=i+1)
            apb_xfer(i,0,0);

        xfer_start = 0;
        #(`PERIOD * 2);
        $finish;
    end
endmodule
