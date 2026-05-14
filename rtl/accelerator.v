module accelerator(

    input clk,
    input reset,

    //
    // MMIO
    //

    input         we,
    input  [31:0] addr,
    input  [31:0] wdata,

    output reg [31:0] rdata,

    //
    // RAM PORT
    //

    output reg [31:0] acc_ram_addr,
    output reg [31:0] acc_ram_wdata,
    output reg        acc_ram_we,

    input      [31:0] acc_ram_rdata,

    //
    // STATUS
    //

    output reg done,
    output reg busy,

    //
    // DEBUG
    //

    output reg [7:0] new_pixel,

    output reg [7:0] w00,w01,w02,
    output reg [7:0] w10,w11,w12,
    output reg [7:0] w20,w21,w22,

    output reg [31:0] sum,
    output reg [31:0] result,

    output reg [31:0] x,
    output reg [31:0] y,

    output reg [4:0] state
);

parameter WIDTH  = 5;
parameter HEIGHT = 5;

//
// CONTROL
//

reg start;
reg [31:0] base_addr;
reg [31:0] out_addr;

//
// LINE BUFFERS
//

reg [7:0] line0 [0:WIDTH-1];
reg [7:0] line1 [0:WIDTH-1];

integer i;

reg signed [31:0] gx;
reg signed [31:0] gy;

//
// ABS helper
//

function [31:0] abs32;
    input signed [31:0] v;
    begin
        if(v < 0)
            abs32 = -v;
        else
            abs32 = v;
    end
endfunction

//
// FSM
//

localparam IDLE        = 0;
localparam READ_PIXEL  = 1;
localparam WAIT_PIXEL  = 2;
localparam CAPTURE     = 3;
localparam SHIFT_WIN   = 4;
localparam INSERT_COL  = 5;
localparam COMPUTE     = 6;
localparam WRITE       = 7;
localparam UPDATE_BUF  = 8;
localparam NEXT_PIXEL  = 9;

always @(posedge clk or posedge reset) begin

    if(reset) begin

        start <= 0;

        base_addr <= 0;
        out_addr  <= 0;

        acc_ram_addr  <= 0;
        acc_ram_wdata <= 0;
        acc_ram_we    <= 0;

        done <= 0;
        busy <= 0;

        new_pixel <= 0;

        w00<=0; w01<=0; w02<=0;
        w10<=0; w11<=0; w12<=0;
        w20<=0; w21<=0; w22<=0;

        sum    <= 0;
        result <= 0;

        gx <= 0;
        gy <= 0;

        x <= 0;
        y <= 0;

        rdata <= 0;

        state <= IDLE;

        for(i=0;i<WIDTH;i=i+1) begin
            line0[i] <= 0;
            line1[i] <= 0;
        end
    end
    else begin

        //
        // defaults
        //

        done <= 0;
        acc_ram_we <= 0;

        //
        // MMIO WRITE
        //

        if(we) begin
            case(addr)

                32'h20000000:
                    start <= wdata[0];

                32'h20000004:
                    base_addr <= wdata;

                32'h20000008:
                    out_addr <= wdata;

                default:
                    ;
            endcase
        end

        //
        // MMIO READ
        //

        case(addr)

            32'h2000000C:
                rdata <= {30'b0,busy,done};

            default:
                rdata <= 0;

        endcase

        //
        // FSM
        //

        case(state)

        IDLE:
        begin
            if(start) begin
                busy  <= 1'b1;
                x     <= 0;
                y     <= 0;
                state <= READ_PIXEL;
            end
        end

        READ_PIXEL:
        begin
            acc_ram_addr <=
                base_addr +
                (((y * WIDTH) + x) << 2);

            state <= WAIT_PIXEL;
        end

        WAIT_PIXEL:
        begin
            state <= CAPTURE;
        end

        CAPTURE:
        begin
            new_pixel <= acc_ram_rdata[7:0];
            state <= SHIFT_WIN;
        end

        SHIFT_WIN:
        begin
            w00 <= w01;
            w01 <= w02;

            w10 <= w11;
            w11 <= w12;

            w20 <= w21;
            w21 <= w22;

            state <= INSERT_COL;
        end

        INSERT_COL:
        begin
            w02 <= line1[x];
            w12 <= line0[x];
            w22 <= new_pixel;

            state <= COMPUTE;
        end

        COMPUTE:
        begin
            if(x >= 2 && y >= 2) begin
                sum <=
                    w00 + w01 + w02 +
                    w10 + w11 + w12 +
                    w20 + w21 + w22;

                gx <= $signed({24'd0, w02}) + ($signed({24'd0, w12}) <<< 1) + $signed({24'd0, w22})
                    - $signed({24'd0, w00}) - ($signed({24'd0, w10}) <<< 1) - $signed({24'd0, w20});

                gy <= $signed({24'd0, w20}) + ($signed({24'd0, w21}) <<< 1) + $signed({24'd0, w22})
                    - $signed({24'd0, w00}) - ($signed({24'd0, w01}) <<< 1) - $signed({24'd0, w02});

                result <= abs32(gx) + abs32(gy);
            end

            state <= WRITE;
        end

        WRITE:
        begin
            if(x >= 2 && y >= 2) begin
                acc_ram_we <= 1'b1;
                acc_ram_addr <=
                    out_addr +
                    ((((y-2) * WIDTH) + (x-2)) << 2);

                acc_ram_wdata <= result;
            end

            state <= UPDATE_BUF;
        end

        UPDATE_BUF:
        begin
            line1[x] <= line0[x];
            line0[x] <= new_pixel;

            state <= NEXT_PIXEL;
        end

        NEXT_PIXEL:
        begin
            if(x == WIDTH-1) begin
                x <= 0;

                if(y == HEIGHT-1) begin
                    busy  <= 0;
                    done  <= 1'b1;
                    start <= 0;
                    state <= IDLE;
                end
                else begin
                    y <= y + 1;
                    state <= READ_PIXEL;
                end
            end
            else begin
                x <= x + 1;
                state <= READ_PIXEL;
            end
        end

        default:
            state <= IDLE;

        endcase
    end
end

endmodule
