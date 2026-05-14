module wishbone_adapter(

    input clk,
    input reset,

    //
    // Wishbone
    //

    input         wb_cyc,
    input         wb_stb,

    output reg    wb_ack,

    input         wb_we,

    input  [29:0] wb_adr,

    input  [31:0] wb_dat_mosi,

    output reg [31:0] wb_dat_miso,

    //
    // Simple bus
    //

    output reg [31:0] bus_addr,
    output reg [31:0] bus_wdata,
    output reg        bus_we,

    input      [31:0] bus_rdata
);

reg [1:0] state;

localparam IDLE = 2'd0;
localparam WAIT = 2'd1;
localparam RESP = 2'd2;

always @(posedge clk or posedge reset) begin

    if(reset) begin

        state <= IDLE;

        wb_ack      <= 0;
        wb_dat_miso <= 0;

        bus_addr  <= 0;
        bus_wdata <= 0;
        bus_we    <= 0;
    end
    else begin

        wb_ack <= 0;

        case(state)

        IDLE:
        begin
            bus_we <= 0;

            if(wb_cyc && wb_stb) begin
                bus_addr  <= {wb_adr,2'b00};
                bus_wdata <= wb_dat_mosi;
                bus_we    <= wb_we;
                state     <= WAIT;
            end
        end

        WAIT:
        begin
            state <= RESP;
        end

        RESP:
        begin
            wb_dat_miso <= bus_rdata;
            wb_ack      <= 1'b1;
            bus_we      <= 0;
            state       <= IDLE;
        end

        default:
            state <= IDLE;

        endcase
    end
end

endmodule
