module uart_tx(

    input clk,
    input reset,

    input start,

    input [7:0] data,

    output reg tx,

    output reg busy
);

parameter CLK_FREQ = 50000000;
parameter BAUD     = 115200;

localparam DIV =
    CLK_FREQ / BAUD;

reg [15:0] baud_cnt;
reg baud_tick;
reg [3:0] bit_cnt;
reg [9:0] shift_reg;

initial begin

    tx   = 1'b1;
    busy = 1'b0;

    baud_cnt = 0;
    baud_tick = 0;

    bit_cnt = 0;
    shift_reg = 10'h3FF;
end

always @(posedge clk or posedge reset) begin

    if(reset) begin

        baud_cnt  <= 0;
        baud_tick <= 0;
    end
    else begin

        if(baud_cnt == DIV-1) begin

            baud_cnt  <= 0;
            baud_tick <= 1'b1;
        end
        else begin

            baud_cnt  <= baud_cnt + 1'b1;
            baud_tick <= 1'b0;
        end
    end
end

always @(posedge clk or posedge reset) begin

    if(reset) begin

        tx   <= 1'b1;
        busy <= 1'b0;

        bit_cnt   <= 0;
        shift_reg <= 10'h3FF;
    end
    else begin

        if(start && !busy) begin

            shift_reg <= {
                1'b1,
                data,
                1'b0
            };

            busy    <= 1'b1;
            bit_cnt <= 0;
        end
        else if(busy && baud_tick) begin

            tx <= shift_reg[0];

            shift_reg <= {
                1'b1,
                shift_reg[9:1]
            };

            bit_cnt <= bit_cnt + 1'b1;

            if(bit_cnt == 9) begin
                busy <= 1'b0;
                tx   <= 1'b1;
            end
        end
    end
end

endmodule
