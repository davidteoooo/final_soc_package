module uart_peripheral(

    input clk,
    input reset,

    input we,
    input [31:0] wdata,

    output [31:0] rdata,

    output tx
);

wire busy;

uart_tx uart0(

    .clk(clk),
    .reset(reset),
    .start(we),
    .data(wdata[7:0]),
    .tx(tx),
    .busy(busy)
);

assign rdata = 32'h0;

endmodule
