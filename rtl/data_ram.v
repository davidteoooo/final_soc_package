module data_ram(

    input clk,

    input [31:0] addr,
    input [31:0] wdata,

    input we,

    output reg [31:0] rdata
);

(* ramstyle = "M4K" *)
reg [31:0] mem [0:255];

integer i;

initial begin

    for(i=0;i<256;i=i+1)
        mem[i] = 0;

    //
    // Input image loaded from MATLAB-generated file
    //

    $readmemh("image_in.mem", mem);
end

always @(posedge clk) begin

    if(we)
        mem[addr[9:2]] <= wdata;

    rdata <= mem[addr[9:2]];
end

endmodule
