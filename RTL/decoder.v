module decoder(
input [31:0] instruction,
output reg [2:0] operation,
output reg [4:0] rs,
output reg [4:0] rt,
output reg [4:0] dest_reg,
output reg [15:0] imm16,
output reg use_immediate,
output reg uses_rs,
output reg uses_rt,
output reg reg_write,
output reg mem_read,
output reg mem_write,
output reg [4:0] shift_amount,
output reg imm_zero_extend,
output reg branch_eq,
output reg branch_ne,
output reg jump,
output reg [25:0] jump_index,
output reg illegal

);

always @(*) begin
    rs = instruction[25:21];
    rt = instruction[20:16];
    imm16 = instruction[15:0];
    jump_index = instruction[25:0];
    imm_zero_extend = 0;
    dest_reg = 5'd0;
    operation = 3'd0;
    shift_amount = 5'd0;
    use_immediate = 0;
    uses_rs = 0;
    uses_rt = 0;
    reg_write = 0;
    mem_read = 0;
    mem_write = 0;
    branch_eq = 0;
    branch_ne = 0;
    jump = 0;
    illegal = 1;
    case(instruction[31:26])
        6'h00 : begin
         //addu
        if((instruction[5:0]==6'h21)&&(instruction[10:6] == 5'd0)) begin
            operation = 3'b000;
            dest_reg = instruction[15:11];
            uses_rs = 1;
            uses_rt = 1;
            reg_write = 1;
            illegal = 0;
        end
        //subu
        if((instruction[5:0] == 6'h23)&&(instruction[10:6] == 5'd0)) begin
            operation = 3'b001;
            dest_reg = instruction[15:11];
            uses_rs = 1;
            uses_rt = 1;
            reg_write = 1;
            illegal = 0;
        end
        //and
        if((instruction[5:0] == 6'h24)&&(instruction[10:6] == 5'd0)) begin
            operation = 3'b010;
            dest_reg = instruction[15:11];
            uses_rs = 1;
            uses_rt = 1;
            reg_write = 1;
            illegal = 0;
        end
        //or
        if((instruction[5:0] == 6'h25)&&(instruction[10:6] == 5'd0)) begin
            operation = 3'b011;
            dest_reg = instruction[15:11];
            uses_rs = 1;
            uses_rt = 1;
            reg_write = 1;
            illegal = 0;
        end
        //xor
        if((instruction[5:0] == 6'h26)&&(instruction[10:6] == 5'd0)) begin
            operation = 3'b100;
            dest_reg = instruction[15:11];
            uses_rs = 1;
            uses_rt = 1;
            reg_write = 1;
            illegal = 0;
        end
        //slt
        if((instruction[5:0] == 6'h2A)&&(instruction[10:6] == 5'd0)) begin
            operation = 3'b101;
            dest_reg = instruction[15:11];
            uses_rs = 1;
            uses_rt = 1;
            reg_write = 1;
            illegal = 0;
        end
        //sll
        if((instruction[5:0] == 6'h00)&&(instruction[25:21] == 5'd0)) begin
            operation = 3'b110;
            dest_reg = instruction[15:11];
            uses_rt = 1;
            reg_write = 1;
            shift_amount = instruction[10:6];
            illegal = 0;
        end
        //srl
        if((instruction[5:0] == 6'h02)&&(instruction[25:21] == 5'd0)) begin
            operation = 3'b111;
            dest_reg = instruction[15:11];
            uses_rt = 1;
            reg_write = 1;
            shift_amount = instruction[10:6];
            illegal = 0;
        end
    end
        //addiu
        6'h09 : begin
            operation = 3'b000;
            dest_reg = instruction[20:16];
            uses_rs = 1;
            use_immediate = 1;
            reg_write = 1;
            illegal = 0;
        end
        //andi
        6'h0C: begin
            operation = 3'b010;
            dest_reg = instruction[20:16];
            uses_rs = 1;
            use_immediate = 1;
            imm_zero_extend = 1;
            reg_write = 1;
            illegal = 0;
        end
        //ori
        6'h0D: begin
            operation = 3'b011;
            dest_reg = instruction[20:16];
            uses_rs = 1;
            use_immediate = 1;
            imm_zero_extend = 1;
            reg_write = 1;
            illegal = 0;
        end
        //lui
        6'h0F: begin
            if(instruction[25:21] == 5'd0)begin
                operation = 3'b110;
                dest_reg = instruction[20:16];
                shift_amount = 5'd16;
                use_immediate = 1;
                imm_zero_extend = 1;
                reg_write = 1;
                illegal = 0;
            end
        end
        //lw
        6'h23 : begin
            operation = 3'b000;
            dest_reg = instruction[20:16];
            uses_rs = 1;
            use_immediate = 1;
            mem_read = 1;
            reg_write = 1;
            illegal = 0;
        end
        //sw
        6'h2b : begin
            operation = 3'b000;
            dest_reg = 5'd0;
            uses_rs = 1;
            uses_rt = 1;
            mem_write = 1;
            use_immediate = 1;
            illegal = 0;
        end
        //beq
        6'h04: begin
            uses_rs = 1;
            uses_rt = 1;
            branch_eq = 1;
            illegal = 0;
        end
        //bne
        6'h05 : begin
            uses_rs = 1;
            uses_rt = 1;
            branch_ne = 1;
            illegal = 0;
        end
        //j
        6'h02 : begin
            jump = 1;
            illegal = 0;
        end
    endcase 
end
endmodule