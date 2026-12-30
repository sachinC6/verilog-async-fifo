`timescale 1ns/1ps
module tb_async_fifo;
    reg wclk = 0, rclk = 0, wrst_n = 0, rrst_n = 0, wr_en = 0, rd_en = 0;
    reg [7:0] wr_data = 0;
    wire [7:0] rd_data;
    wire full, empty;

    async_fifo dut (.*);

    always #5 wclk = ~wclk;   // 100 MHz
    always #7 rclk = ~rclk;   // about 71 MHz

    reg [7:0] model [0:4095];
    integer wcnt = 0, rcnt = 0, errors = 0;
    reg stop_wr = 0;

    // Record accepted writes
    always @(posedge wclk)
        if (wrst_n && wr_en && !full) begin model[wcnt] = wr_data; wcnt = wcnt + 1; end

    // Check accepted reads
    reg pending = 0;
    always @(posedge rclk) begin
        pending = rrst_n && rd_en && !empty;
        #1;
        if (pending) begin
            if (rd_data !== model[rcnt]) begin
                errors = errors + 1;
                $display("FAIL read %0d data=%h exp=%h", rcnt, rd_data, model[rcnt]);
            end
            rcnt = rcnt + 1;
        end
    end

    always @(negedge wclk) begin wr_en = !stop_wr && ($random & 1); wr_data = $random; end
    always @(negedge rclk) rd_en = stop_wr || (($random & 3) == 0) || ($time > 10000 && ($random & 1));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_async_fifo);
        #30 wrst_n = 1; rrst_n = 1;
        #20000 stop_wr = 1;
        #2000;
        $display("writes=%0d reads=%0d", wcnt, rcnt);
        if (errors == 0 && wcnt == rcnt && rcnt > 100 && empty)
            $display("TEST PASSED errors=0");
        else
            $display("TEST FAILED errors=%0d", errors);
        $finish;
    end
    initial #1000 $dumpoff;
endmodule
