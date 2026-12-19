module alu(
input [31:0] a,
input [31:0] b,
input [2:0] operation,
input [4:0] shift_amount,
output reg [31:0] result
);

always@(*) begin
    case(operation)
    3'b000 : result = a+b;
    3'b001 : result = a-b;
    3'b010 : result = a&b;
    3'b011 : result = a|b;
    3'b100 : result = a^b;
    3'b101 : result = ($signed(a)<$signed(b))? 1:0;
    3'b110 : result = b<<shift_amount;
    3'b111 : result = b>>shift_amount;
    default: result = 32'd0;
    endcase 
end

endmodule
