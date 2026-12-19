module instruction_memory(
input [31:0] address,
output reg [31:0] instruction,
output reg address_valid
);

reg [31:0] memory [0:1023];

integer i;


initial begin
    for(i = 0; i<1024;i = i+1)
        memory[i]= 32'd0;
    $readmemh("program.mem", memory);
end



always @(*) begin
    instruction = memory[address[11:2]];

    if((address[31:12] ==20'd0)&&(address[1:0] == 2'd0))
        address_valid = 1;
    else
        address_valid = 0;
    end
endmodule