module register_file(
input clk,
input reset,
input [4:0] readaddr_a,
input [4:0] readaddr_b,
input write_enable,
input [4:0] write_addr,
input [31:0] write_data,
output [31:0] readdata_a,
output [31:0] readdata_b
);

reg [31:0] file [0:31];
integer i;

assign readdata_a = (readaddr_a==0)? 32'd0 : file[readaddr_a];
assign readdata_b = (readaddr_b == 0)? 32'd0: file[readaddr_b];

always @(posedge clk) begin   
    if(reset)begin
        for(i = 0;i<32; i = i+1)
            file[i] <= 0;
    end
    else if(write_enable && (write_addr != 5'd0))
        file[write_addr] <= write_data;
    
end

endmodule