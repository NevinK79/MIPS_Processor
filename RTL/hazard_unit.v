module hazard_unit(
input if_id_valid,
input illegal,
input [4:0] rs,
input [4:0] rt,
input uses_rs,
input uses_rt,

//execute
input id_ex_valid,
input id_ex_illegal,
input [4:0] id_ex_rs,
input [4:0] id_ex_rt,
input id_ex_uses_rs,
input id_ex_uses_rt,
input [4:0] id_ex_dest_reg,
input id_ex_mem_read,
input id_ex_reg_write,

//memory
input ex_mem_valid,
input ex_mem_illegal,
input [4:0] ex_mem_dest_reg,
input ex_mem_reg_write,
input ex_mem_mem_read,

//writeback
input mem_wb_valid,
input [4:0] mem_wb_dest_reg,
input mem_wb_reg_write,

output reg[1:0] forward_a,
output reg[1:0] forward_b,
output reg stall
);


always @(*) begin
forward_a = 2'd0;
forward_b = 2'd0;
stall = 1'd0;
    if((ex_mem_dest_reg != 5'd0)&&ex_mem_reg_write&&id_ex_valid&&(!id_ex_illegal)
    &&ex_mem_valid&&(!ex_mem_illegal)&&id_ex_uses_rs&&(id_ex_rs == ex_mem_dest_reg)) begin
        if(!ex_mem_mem_read)
            forward_a = 2'b10;
    end
    else if((mem_wb_dest_reg != 5'd0)&&mem_wb_reg_write&&id_ex_valid&&(!id_ex_illegal)
    &&mem_wb_valid&&id_ex_uses_rs&&(id_ex_rs ==mem_wb_dest_reg)) begin
        forward_a = 2'b01;
    end
    if((ex_mem_dest_reg != 5'd0)&&ex_mem_reg_write&&id_ex_valid&&(!id_ex_illegal)
    &&ex_mem_valid&&(!ex_mem_illegal)&&id_ex_uses_rt&&(id_ex_rt == ex_mem_dest_reg)) begin
        if(!ex_mem_mem_read)
            forward_b = 2'b10;
    end
    else if((mem_wb_dest_reg != 5'd0)&&mem_wb_reg_write&&id_ex_valid&&(!id_ex_illegal)
    &&mem_wb_valid&&id_ex_uses_rt&&(id_ex_rt==mem_wb_dest_reg)) begin
        forward_b = 2'b01;
    end
    if(if_id_valid&&!illegal&&id_ex_reg_write&&(id_ex_dest_reg != 5'd0)&&id_ex_mem_read&&
    id_ex_valid&&(!id_ex_illegal)&&((uses_rs&&(rs==id_ex_dest_reg))||(uses_rt&&(rt==id_ex_dest_reg))))
        stall = 1;
end

endmodule