module simple_bus(

    input  [31:0] addr,
    input  [31:0] wdata,
    input         we,

    output reg [31:0] rdata,

    //
    // RAM
    //

    output        ram_we,
    output [31:0] ram_addr,
    output [31:0] ram_wdata,
    input  [31:0] ram_rdata,

    //
    // UART
    //

    output        uart_we,
    output [31:0] uart_addr,
    output [31:0] uart_wdata,
    input  [31:0] uart_rdata,

    //
    // ACC
    //

    output        acc_we,
    output [31:0] acc_addr,
    output [31:0] acc_wdata,
    input  [31:0] acc_rdata
);

wire ram_sel;
wire uart_sel;
wire acc_sel;

assign ram_sel  = (addr[31:28] == 4'h0);
assign uart_sel = (addr[31:28] == 4'h1);
assign acc_sel  = (addr[31:28] == 4'h2);

assign ram_we  = we && ram_sel;
assign uart_we = we && uart_sel;
assign acc_we  = we && acc_sel;

assign ram_addr  = addr;
assign uart_addr = addr;
assign acc_addr  = addr;

assign ram_wdata  = wdata;
assign uart_wdata = wdata;
assign acc_wdata  = wdata;

always @(*) begin
    case(addr[31:28])

        4'h0:
            rdata = ram_rdata;

        4'h1:
            rdata = uart_rdata;

        4'h2:
            rdata = acc_rdata;

        default:
            rdata = 32'h0;

    endcase
end

endmodule
