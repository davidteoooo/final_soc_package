`timescale 1ns/1ps

module tb_soc;

reg clk;
reg reset;
wire uart_tx;

soc_top dut (
    .clk(clk),
    .reset(reset),
    .uart_tx(uart_tx)
);

initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

reg [31:0] golden [0:24];
integer i;
integer err;
integer cycle;
reg matched;

function frame_ok;
    integer j;
    begin
        frame_ok = 1'b1;
        for (j = 0; j < 25; j = j + 1) begin
            if (dut.ram.mem[64 + j] !== golden[j]) begin
                frame_ok = 1'b0;
            end
        end
    end
endfunction

initial begin
    $timeformat(-9, 0, " ns", 10);
    $dumpfile("soc.vcd");
    $dumpvars(0, tb_soc);

    $readmemh("image_golden.mem", golden);

    err = 0;
    matched = 0;

    reset = 1'b1;
    repeat(20) @(posedge clk);
    reset = 1'b0;

    // Let the firmware run long enough for both modes.
    for (cycle = 0; cycle < 500000; cycle = cycle + 1) begin
        @(posedge clk);
        if (!matched && frame_ok()) begin
            matched = 1'b1;
            $display("[%0t] Output frame first matched golden.", $time);
        end
    end

    $display("========================================");
    if (matched)
        $display("PASS: output frame matched golden.");
    else
        $display("FAIL: output frame never matched golden.");

    for (i = 0; i < 25; i = i + 1) begin
        $display("OUT[%0d] = %0d | GOLD[%0d] = %0d",
                 i, dut.ram.mem[64 + i], i, golden[i]);
        if (dut.ram.mem[64 + i] !== golden[i]) begin
            err = err + 1;
        end
    end

    if (err == 0)
        $display("PASS: RAM output exactly matches golden.");
    else
        $display("FAIL: %0d mismatches detected.", err);

    $display("========================================");
    #100;
    $finish;
end

endmodule
