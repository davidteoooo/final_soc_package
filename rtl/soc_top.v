module soc_top(

    input clk,
    input reset,

    output uart_tx
);

//
// CPU Wishbone
//

wire        iBusWishbone_CYC;
wire        iBusWishbone_STB;
wire        iBusWishbone_ACK;
wire        iBusWishbone_WE;
wire [29:0] iBusWishbone_ADR;
wire [31:0] iBusWishbone_DAT_MOSI;
wire [31:0] iBusWishbone_DAT_MISO;
wire [3:0]  iBusWishbone_SEL;
wire        iBusWishbone_ERR;
wire [1:0]  iBusWishbone_BTE;
wire [2:0]  iBusWishbone_CTI;

wire        dBusWishbone_CYC;
wire        dBusWishbone_STB;
wire        dBusWishbone_ACK;
wire        dBusWishbone_WE;
wire [29:0] dBusWishbone_ADR;
wire [31:0] dBusWishbone_DAT_MOSI;
wire [31:0] dBusWishbone_DAT_MISO;
wire [3:0]  dBusWishbone_SEL;
wire        dBusWishbone_ERR;
wire [1:0]  dBusWishbone_BTE;
wire [2:0]  dBusWishbone_CTI;

//
// Simple bus
//

wire [31:0] bus_addr;
wire [31:0] bus_wdata;
wire        bus_we;
wire [31:0] bus_rdata;

//
// RAM
//

wire        ram_we;
wire [31:0] ram_addr;
wire [31:0] ram_wdata;
wire [31:0] ram_rdata;

//
// UART
//

wire        uart_we;
wire [31:0] uart_addr;
wire [31:0] uart_wdata;
wire [31:0] uart_rdata;

//
// ACC MMIO
//

wire        acc_we;
wire [31:0] acc_addr;
wire [31:0] acc_wdata;
wire [31:0] acc_rdata;

//
// ACC RAM PORT
//

wire [31:0] acc_ram_addr;
wire [31:0] acc_ram_wdata;
wire        acc_ram_we;
wire [31:0] acc_ram_rdata;

wire        acc_done;
wire        acc_busy;

//
// ACC debug signals
//

wire [7:0]  new_pixel;
wire [7:0]  w00,w01,w02;
wire [7:0]  w10,w11,w12;
wire [7:0]  w20,w21,w22;
wire [31:0] sum;
wire [31:0] result;
wire [31:0] x;
wire [31:0] y;
wire [4:0]  state;

//
// RAM mux
//

wire [31:0] final_ram_addr;
wire [31:0] final_ram_wdata;
wire        final_ram_we;

assign final_ram_addr  = acc_busy ? acc_ram_addr  : ram_addr;
assign final_ram_wdata = acc_busy ? acc_ram_wdata : ram_wdata;
assign final_ram_we    = acc_busy ? acc_ram_we    : ram_we;

assign acc_ram_rdata = ram_rdata;

//
// CPU
//

VexRiscv cpu(

    .clk(clk),
    .reset(reset),

    .externalResetVector(32'h00000000),

    .timerInterrupt(1'b0),
    .softwareInterrupt(1'b0),
    .externalInterruptArray(32'b0),

    //
    // instruction wishbone
    //

    .iBusWishbone_CYC(iBusWishbone_CYC),
    .iBusWishbone_STB(iBusWishbone_STB),
    .iBusWishbone_ACK(iBusWishbone_ACK),
    .iBusWishbone_WE(iBusWishbone_WE),
    .iBusWishbone_ADR(iBusWishbone_ADR),
    .iBusWishbone_DAT_MOSI(iBusWishbone_DAT_MOSI),
    .iBusWishbone_DAT_MISO(iBusWishbone_DAT_MISO),
    .iBusWishbone_SEL(iBusWishbone_SEL),
    .iBusWishbone_ERR(iBusWishbone_ERR),
    .iBusWishbone_BTE(iBusWishbone_BTE),
    .iBusWishbone_CTI(iBusWishbone_CTI),

    //
    // data wishbone
    //

    .dBusWishbone_CYC(dBusWishbone_CYC),
    .dBusWishbone_STB(dBusWishbone_STB),
    .dBusWishbone_ACK(dBusWishbone_ACK),
    .dBusWishbone_WE(dBusWishbone_WE),
    .dBusWishbone_ADR(dBusWishbone_ADR),
    .dBusWishbone_DAT_MOSI(dBusWishbone_DAT_MOSI),
    .dBusWishbone_DAT_MISO(dBusWishbone_DAT_MISO),
    .dBusWishbone_SEL(dBusWishbone_SEL),
    .dBusWishbone_ERR(dBusWishbone_ERR),
    .dBusWishbone_BTE(dBusWishbone_BTE),
    .dBusWishbone_CTI(dBusWishbone_CTI)
);

//
// ROM
//

instruction_rom rom(

    .clk(clk),
    .addr({iBusWishbone_ADR,2'b00}),
    .rdata(iBusWishbone_DAT_MISO)
);

assign iBusWishbone_ACK = iBusWishbone_CYC & iBusWishbone_STB;
assign iBusWishbone_ERR = 1'b0;

//
// Wishbone adapter
//

wishbone_adapter wb_adapter(

    .clk(clk),
    .reset(reset),

    .wb_cyc(dBusWishbone_CYC),
    .wb_stb(dBusWishbone_STB),
    .wb_ack(dBusWishbone_ACK),
    .wb_we(dBusWishbone_WE),
    .wb_adr(dBusWishbone_ADR),
    .wb_dat_mosi(dBusWishbone_DAT_MOSI),
    .wb_dat_miso(dBusWishbone_DAT_MISO),

    .bus_addr(bus_addr),
    .bus_wdata(bus_wdata),
    .bus_we(bus_we),
    .bus_rdata(bus_rdata)
);

assign dBusWishbone_ERR = 1'b0;

//
// Simple bus
//

simple_bus bus(

    .addr(bus_addr),
    .wdata(bus_wdata),
    .we(bus_we),

    .rdata(bus_rdata),

    .ram_we(ram_we),
    .ram_addr(ram_addr),
    .ram_wdata(ram_wdata),
    .ram_rdata(ram_rdata),

    .uart_we(uart_we),
    .uart_addr(uart_addr),
    .uart_wdata(uart_wdata),
    .uart_rdata(uart_rdata),

    .acc_we(acc_we),
    .acc_addr(acc_addr),
    .acc_wdata(acc_wdata),
    .acc_rdata(acc_rdata)
);

//
// RAM
//

data_ram ram(

    .clk(clk),
    .addr(final_ram_addr),
    .wdata(final_ram_wdata),
    .we(final_ram_we),
    .rdata(ram_rdata)
);

//
// UART
//

uart_peripheral uart(

    .clk(clk),
    .reset(reset),

    .we(uart_we),
    .wdata(uart_wdata),
    .rdata(uart_rdata),
    .tx(uart_tx)
);

//
// Accelerator
//

accelerator acc(

    .clk(clk),
    .reset(reset),

    .we(acc_we),
    .addr(acc_addr),
    .wdata(acc_wdata),
    .rdata(acc_rdata),

    .acc_ram_addr(acc_ram_addr),
    .acc_ram_wdata(acc_ram_wdata),
    .acc_ram_we(acc_ram_we),
    .acc_ram_rdata(acc_ram_rdata),

    .done(acc_done),
    .busy(acc_busy),

    .new_pixel(new_pixel),

    .w00(w00), .w01(w01), .w02(w02),
    .w10(w10), .w11(w11), .w12(w12),
    .w20(w20), .w21(w21), .w22(w22),

    .sum(sum),
    .result(result),
    .x(x),
    .y(y),
    .state(state)
);

endmodule
