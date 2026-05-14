module instruction_rom(

    input clk,
    input [31:0] addr,
    output reg [31:0] rdata
);

(* ramstyle = "M4K" *)
reg [31:0] mem [0:255];

initial begin
    $readmemh("firmware.mem", mem);
end

always @(*) begin
    rdata = mem[addr[9:2]];
end

endmodule
