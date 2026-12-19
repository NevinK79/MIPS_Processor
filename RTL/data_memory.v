`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 
// Design Name: 
// Module Name: data_memory
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module data_memory(
input clk,
input [31:0] address,
input read_enable,
input write_enable,
input [31:0] write_data,
output reg [31:0] read_data,
output reg address_valid
    );
    
reg [31:0] memory [0:1023];

integer i;

initial begin
    for(i = 0;i<1024;i = i+1)
        memory[i] = 32'd0;
end


always @(*) begin
    address_valid = ((address[31:12]==20'd0)&&(address[1:0] == 2'd0)) ? 1:0 ;
    read_data = 32'd0;

    if((read_enable == 1)&&(address_valid  == 1))
        read_data = memory[address[11:2]];
end


always @(posedge clk) begin
    if((write_enable == 1) &&( address_valid == 1))
        memory[address[11:2]]<= write_data;
end


endmodule
