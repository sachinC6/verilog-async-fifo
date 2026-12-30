`timescale 1ns/1ps
module async_fifo #(parameter DATA_W = 8, parameter ADDR_W = 4)(
    input  wire              wclk, wrst_n, wr_en,
    input  wire [DATA_W-1:0] wr_data,
    output reg               full,
    input  wire              rclk, rrst_n, rd_en,
    output reg  [DATA_W-1:0] rd_data,
    output reg               empty
);
    reg [DATA_W-1:0] mem [0:(1<<ADDR_W)-1];
    reg [ADDR_W:0] wbin, wgray, rbin, rgray;
    reg [ADDR_W:0] rgray_w1, rgray_w2;   // read pointer in write clock
    reg [ADDR_W:0] wgray_r1, wgray_r2;   // write pointer in read clock

    wire do_wr = wr_en && !full;
    wire do_rd = rd_en && !empty;
    wire [ADDR_W:0] wbin_next  = wbin + do_wr;
    wire [ADDR_W:0] rbin_next  = rbin + do_rd;
    wire [ADDR_W:0] wgray_next = (wbin_next >> 1) ^ wbin_next;
    wire [ADDR_W:0] rgray_next = (rbin_next >> 1) ^ rbin_next;

    // Write clock domain
    always @(posedge wclk or negedge wrst_n)
        if (!wrst_n) begin
            wbin <= 0; wgray <= 0; full <= 0; rgray_w1 <= 0; rgray_w2 <= 0;
        end else begin
            wbin <= wbin_next; wgray <= wgray_next;
            rgray_w1 <= rgray;  rgray_w2 <= rgray_w1;
            // full: top two Gray bits differ, the rest match
            full <= (wgray_next == {~rgray_w2[ADDR_W:ADDR_W-1], rgray_w2[ADDR_W-2:0]});
        end

    always @(posedge wclk)
        if (do_wr) mem[wbin[ADDR_W-1:0]] <= wr_data;

    // Read clock domain
    always @(posedge rclk or negedge rrst_n)
        if (!rrst_n) begin
            rbin <= 0; rgray <= 0; empty <= 1; rd_data <= 0; wgray_r1 <= 0; wgray_r2 <= 0;
        end else begin
            rbin <= rbin_next; rgray <= rgray_next;
            wgray_r1 <= wgray;  wgray_r2 <= wgray_r1;
            empty <= (rgray_next == wgray_r2);
            if (do_rd) rd_data <= mem[rbin[ADDR_W-1:0]];
        end
endmodule
