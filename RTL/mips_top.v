module mips_top(
input clk,
input reset
);

wire [31:0] address;
wire [31:0] instruction;
wire valid;
//memory
wire [31:0] data_address;
wire data_read_enable;
wire data_write_enable;
wire [31:0] data_write_data;
wire [31:0] data_read_data;
wire data_address_valid;
//


instruction_memory memory( .address(address), .instruction(instruction), .address_valid(valid));


mips_core core(.clk(clk), .reset(reset), .fetched_instruction(instruction), 
.fetch_address_valid(valid),.instruction_address(address), .data_address(data_address), .data_write_data(data_write_data)
, .data_read_enable(data_read_enable), .data_write_enable(data_write_enable), 
.data_read_data(data_read_data), .data_address_valid(data_address_valid));



data_memory data_memory(.clk(clk), .address(data_address), .read_enable(data_read_enable), 
.write_enable(data_write_enable), .write_data(data_write_data), .read_data(data_read_data), .address_valid(data_address_valid));
endmodule