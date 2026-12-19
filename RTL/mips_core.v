module mips_core(
input clk,
input reset,
input  [31:0]fetched_instruction,
input fetch_address_valid,
output [31:0] instruction_address,
output [31:0] data_address,
output [31:0] data_write_data,
output data_read_enable,
output data_write_enable,
input [31:0] data_read_data,
input data_address_valid
);

//hazard unit
wire [1:0] forward_a;
wire [1:0] forward_b;
wire stall;
wire [31:0] forwarded_a;
wire [31:0] forwarded_b;
//fetch
reg [31:0] pc; reg [31:0] if_id_pc; reg [31:0] if_id_instruction; reg if_id_valid;
//decoder
wire [2:0] operation; wire [4:0] rs; wire[4:0] rt; wire [4:0] dest_reg; wire [15:0] imm16;
wire use_immediate; wire uses_rs; wire uses_rt; wire reg_write; wire mem_read; wire mem_write;
wire [4:0] shift_amount; wire imm_zero_extend; wire branch_eq; wire branch_ne; wire jump;
wire [25:0] jump_index; wire illegal;
//register file
wire [31:0] readdata_a; wire [31:0] readdata_b;
//execute stage
reg [31:0] id_ex_pc; reg id_ex_valid; reg [31:0] id_ex_operand_a; reg [31:0] id_ex_operand_b; reg [31:0] id_ex_imm;
reg [4:0] id_ex_rs; reg [4:0] id_ex_rt; reg [4:0] id_ex_dest_reg; reg [2:0] id_ex_operation; reg [4:0] id_ex_shift_amount; reg id_ex_use_immediate;
reg id_ex_uses_rs; reg id_ex_uses_rt; reg id_ex_reg_write; reg id_ex_mem_read; reg id_ex_mem_write; reg id_ex_branch_eq; reg id_ex_branch_ne;
reg id_ex_jump; reg id_ex_illegal; reg [25:0] id_ex_jump_index; wire [31:0] extended_imm;
assign extended_imm = (imm_zero_extend) ? {16'd0, imm16} : {{16{imm16[15]}}, imm16};
//ALU
wire [31:0] alu_b;
assign alu_b = (id_ex_use_immediate) ? id_ex_imm: forwarded_b;
wire [31:0] alu_result;
//Memory Access Stage
reg [31:0] ex_mem_alu_result; reg [31:0] ex_mem_store_data; reg [4:0] ex_mem_dest_reg; reg ex_mem_reg_write;
reg ex_mem_mem_read; reg ex_mem_mem_write; reg ex_mem_valid; reg ex_mem_illegal;
//write back stage
reg [31:0] mem_wb_alu_result;
reg [31:0] mem_wb_read_data;
reg [4:0] mem_wb_dest_reg;
reg mem_wb_reg_write;
reg mem_wb_mem_read;
reg mem_wb_valid;
//writeback
wire [31:0] wb_data;
wire wb_write_enable;
//branch and Jump
wire [31:0] ex_pc_plus4;
wire [31:0] redirect_target;
wire redirect;

assign instruction_address = pc;
//IF/ID
always @(posedge clk) begin
    if(reset) begin
        pc <= 0;
        if_id_pc <=0;
        if_id_instruction <=0;
        if_id_valid <=0;
    end
    else if(redirect) begin
        pc <= redirect_target;
        if_id_valid <= 1'd0;
    end
    else if(stall) begin
        pc<=pc;
        if_id_pc<=if_id_pc;
        if_id_instruction <=if_id_instruction;
        if_id_valid <= if_id_valid;
    end
    else if(!stall) begin
        if_id_pc <= pc;
        if_id_instruction <= fetched_instruction;
        if_id_valid <= fetch_address_valid;
        pc<= pc+4;
    end
    
end

//ID/EX
always @(posedge clk) begin
    if(reset) begin
        id_ex_valid <=0;
    end
    else if (stall || redirect)
        id_ex_valid <=0;
    else begin
        id_ex_pc<= if_id_pc;
        id_ex_valid <= if_id_valid;
        id_ex_operand_a <= (wb_write_enable&&(mem_wb_dest_reg != 5'd0)&&(rs == mem_wb_dest_reg)) ? wb_data : readdata_a;
        id_ex_operand_b <= (wb_write_enable&&(mem_wb_dest_reg != 5'd0)&&(rt == mem_wb_dest_reg)) ? wb_data : readdata_b;
        id_ex_imm <= extended_imm;
        id_ex_rs <= rs;
        id_ex_rt <= rt;
        id_ex_dest_reg <=dest_reg;
        id_ex_operation <=operation;
        id_ex_shift_amount <=shift_amount;
        id_ex_use_immediate <=use_immediate;
        id_ex_uses_rs <=uses_rs;
        id_ex_uses_rt <=uses_rt;
        id_ex_reg_write <=reg_write;
        id_ex_mem_read <=mem_read;
        id_ex_mem_write <= mem_write;
        id_ex_branch_eq <=branch_eq;
        id_ex_branch_ne <=branch_ne;
        id_ex_jump <=jump;
        id_ex_illegal <=illegal;
        id_ex_jump_index <=jump_index;
    end
end

//EX/MEM
always @(posedge clk) begin
    if(reset)
        ex_mem_valid <=0;
    else begin
    ex_mem_alu_result <= alu_result;
    ex_mem_store_data <= forwarded_b;
    ex_mem_dest_reg <= id_ex_dest_reg;
    ex_mem_reg_write <= id_ex_reg_write;
    ex_mem_mem_read <= id_ex_mem_read;
    ex_mem_mem_write <= id_ex_mem_write;
    ex_mem_valid <= id_ex_valid;
    ex_mem_illegal <= id_ex_illegal;
    end
end
assign data_address = ex_mem_alu_result;
assign data_write_data = ex_mem_store_data;
assign data_read_enable = !reset&&ex_mem_mem_read&&(!ex_mem_illegal)&&(ex_mem_valid);
assign data_write_enable = !reset&&ex_mem_mem_write&&(!ex_mem_illegal)&&(ex_mem_valid);



//MEM/WB
always @(posedge clk) begin
    if(reset)
        mem_wb_valid <=0;
    else begin
        mem_wb_alu_result <= ex_mem_alu_result;
        mem_wb_read_data <= data_read_data;
        mem_wb_dest_reg <= ex_mem_dest_reg;
        mem_wb_reg_write <= ex_mem_reg_write;
        mem_wb_mem_read <= ex_mem_mem_read;
        mem_wb_valid<= (ex_mem_valid)&&(!ex_mem_illegal)&&(!(ex_mem_mem_read||ex_mem_mem_write)||data_address_valid);
    end
end




//writeback
assign wb_data = mem_wb_mem_read ? mem_wb_read_data : mem_wb_alu_result;




//hazard
assign forwarded_a = (forward_a == 2'b10) ? ex_mem_alu_result : ((forward_a == 2'b01) ? wb_data: id_ex_operand_a);
assign forwarded_b = (forward_b == 2'b10) ? ex_mem_alu_result : ((forward_b == 2'b01) ? wb_data: id_ex_operand_b);
assign wb_write_enable = mem_wb_valid&&mem_wb_reg_write&&!reset;



// Branch and jump
assign ex_pc_plus4 = id_ex_pc + 32'd4;
assign redirect_target = id_ex_jump ? {ex_pc_plus4[31:28],id_ex_jump_index,2'd0} : ex_pc_plus4+(id_ex_imm<<2);
assign redirect = (id_ex_valid) && (!id_ex_illegal) && (( id_ex_jump)||((id_ex_branch_eq&&(forwarded_a == forwarded_b))
||(id_ex_branch_ne&&(forwarded_a != forwarded_b))));

decoder decoder( .instruction(if_id_instruction), .operation(operation), .rs(rs), .rt(rt)
,.dest_reg(dest_reg), .imm16(imm16),.use_immediate(use_immediate), .uses_rs(uses_rs)
, .uses_rt(uses_rt), .reg_write(reg_write), .mem_read(mem_read), .mem_write(mem_write)
, .shift_amount(shift_amount), .imm_zero_extend(imm_zero_extend), .branch_eq(branch_eq), 
.branch_ne(branch_ne), .jump(jump), .jump_index(jump_index), .illegal(illegal));



register_file register(.clk(clk), .reset(reset), .readaddr_a(rs), .readaddr_b(rt), 
.write_enable(mem_wb_valid&&mem_wb_reg_write&&!reset), .write_addr(mem_wb_dest_reg), 
.write_data(wb_data), .readdata_a(readdata_a), .readdata_b(readdata_b));


alu alu(.a(forwarded_a), .b(alu_b), .operation(id_ex_operation), .shift_amount(id_ex_shift_amount), .result(alu_result));



hazard_unit hazard_unit( .if_id_valid(if_id_valid), .illegal(illegal), .rs(rs), .rt(rt), .uses_rs(uses_rs), .uses_rt(uses_rt), 
.id_ex_valid(id_ex_valid), .id_ex_illegal(id_ex_illegal), .id_ex_rs(id_ex_rs), .id_ex_rt(id_ex_rt), 
.id_ex_uses_rs(id_ex_uses_rs), .id_ex_uses_rt(id_ex_uses_rt), .id_ex_dest_reg(id_ex_dest_reg), .id_ex_mem_read(id_ex_mem_read), 
.id_ex_reg_write(id_ex_reg_write), .ex_mem_valid(ex_mem_valid), .ex_mem_illegal(ex_mem_illegal), .ex_mem_dest_reg(ex_mem_dest_reg),
.ex_mem_reg_write(ex_mem_reg_write), .ex_mem_mem_read(ex_mem_mem_read), .mem_wb_valid(mem_wb_valid), .mem_wb_dest_reg(mem_wb_dest_reg),
 .mem_wb_reg_write(mem_wb_reg_write), .forward_a(forward_a), .forward_b(forward_b), .stall(stall));

endmodule