`timescale 1ns / 1ps


module mips_32(
    input clk, reset,  
    output[31:0] result
    );
    
// define all the wires here. You need to define more wires than the ones you did in Lab2
wire en, flush_from_DHUnit, data_hazard_from_DHUnit, branch_taken_from_ID, jump_from_ID, mem_wb_reg_write, mem_to_reg_id_ex, mem_read_id_ex, mem_write_id_ex,
     alu_src_id_ex, reg_write_id_ex, mem_to_reg_ex, mem_read_ex, mem_write_ex,alu_src_ex, reg_write_ex, reg_write_mem,
     mem_to_reg_mem, mem_read_mem, mem_write_mem, mem_wb_mem_to_reg ;
     
wire [31:0]  inst_IF, inst_ID, reg1_id_ex, reg2_id_ex, imm_value_id_ex, inst_EX
      ,reg1_ex, reg2_ex, imm_value_ex, alu_result_ex_mem, alu_result_mem, write_back_data, alu_in2_out_ex_mem, alu_in2_out_mem, inst_MEM, mem_read_data,
      mem_wb_mem_read_data, mem_wb_alu_result;
      
wire [9:0] branch_address_from_ID, jump_address_from_ID,pc_plus4_IF, pc_plus4_ID, branch_address_ex, jump_address_ex;

wire [4:0] destination_reg_id_ex,destination_reg_ex, destination_reg_mem, mem_wb_destination_reg;

wire [1:0] alu_op_id_ex, alu_op_ex, forward_A, forward_B;
   
   


// Build the pipeline as indicated in the lab manual
assign en = !(data_hazard_from_DHUnit);
///////////////////////////// Instruction Fetch    
    // Complete your code here      
IF_pipe_stage IF_Stage(
    .clk(clk), 
    .reset(reset),
    .en(en),
    .branch_address(branch_address_from_ID),
    .jump_address(jump_address_from_ID),
    .branch_taken(branch_taken_from_ID),
    .jump(jump_from_ID),
    //out
    .pc_plus4(pc_plus4_IF),
    .instr(inst_IF)
    );
        
///////////////////////////// IF/ID registers
    // Complete your code here
pipe_reg_en #(.WIDTH(10)) pc_plus4_reg(
    .clk(clk), 
    .reset(reset),
    .en(en), 
    .flush(flush_from_DHUnit),
    .d(pc_plus4_IF),
    //out
    .q(pc_plus4_ID)
    );
    
pipe_reg_en #(.WIDTH(32)) instr_ID(
    .clk(clk), 
    .reset(reset),
    .en(en), 
    .flush(flush_from_DHUnit),
    .d(inst_IF),
    //out
    .q(inst_ID)
    );    

///////////////////////////// Instruction Decode 
	// Complete your code here
ID_pipe_stage ID_Stage(
    .clk(clk), 
    .reset(reset),
    .pc_plus4(pc_plus4_ID),
    .instr(inst_ID),
    .mem_wb_reg_write(mem_wb_reg_write),
    .mem_wb_write_reg_addr(mem_wb_destination_reg),
    .mem_wb_write_back_data(write_back_data),
    .Data_Hazard(data_hazard_from_DHUnit),
    .Control_Hazard(flush_from_DHUnit),
    //out
    .reg1(reg1_id_ex), 
    .reg2(reg2_id_ex),
    .imm_value(imm_value_id_ex),
    .branch_address(branch_address_from_ID),
    .jump_address(jump_address_from_ID),
    .branch_taken(branch_taken_from_ID),
    .destination_reg(destination_reg_id_ex), 
    .mem_to_reg(mem_to_reg_id_ex),
    .alu_op(alu_op_id_ex),
    .mem_read(mem_read_id_ex),  
    .mem_write(mem_write_id_ex),
    .alu_src(alu_src_id_ex),
    .reg_write(reg_write_id_ex),
    .jump(jump_from_ID)
    );
             
///////////////////////////// ID/EX registers 
	// Complete your code here
	
	//ID_ex_reg for instruction
	pipe_reg #(.WIDTH(32)) ID_EX_reg_for_instr(
    .clk(clk), 
    .reset(reset),
    .d(inst_ID),
    .q(inst_EX)
    );
	
	//ID_ex_reg for reg1
	pipe_reg #(.WIDTH(32)) ID_EX_reg_for_reg1(
    .clk(clk), 
    .reset(reset),
    .d(reg1_id_ex),
    .q(reg1_ex)
    );
	
	//ID_ex_reg for reg2
	pipe_reg #(.WIDTH(32)) ID_EX_reg_for_reg2(
    .clk(clk), 
    .reset(reset),
    .d(reg2_id_ex),
    .q(reg2_ex)
    );
	
	//ID_ex_reg for imm_value
	pipe_reg #(.WIDTH(32)) ID_EX_reg_for_imm_value(
    .clk(clk), 
    .reset(reset),
    .d(imm_value_id_ex),
    .q(imm_value_ex)
    );
	
	//ID_ex_reg for destination_reg
	pipe_reg #(.WIDTH(5)) ID_EX_reg_for_destination_reg(
    .clk(clk), 
    .reset(reset),
    .d(destination_reg_id_ex),
    .q(destination_reg_ex)
    );
	
	//ID_ex_reg for mem to reg
	pipe_reg #(.WIDTH(1)) ID_EX_reg_for_mem_to_reg(
    .clk(clk), 
    .reset(reset),
    .d(mem_to_reg_id_ex),
    .q(mem_to_reg_ex)
    );
	
	//ID_ex_reg for alu_op
	pipe_reg #(.WIDTH(2)) ID_EX_reg_for_alu_op(
    .clk(clk), 
    .reset(reset),
    .d(alu_op_id_ex),
    .q(alu_op_ex)
    );
	
	//ID_ex_reg for mem_read
	pipe_reg #(.WIDTH(1)) ID_EX_reg_for_mem_read(
    .clk(clk), 
    .reset(reset),
    .d(mem_read_id_ex),
    .q(mem_read_ex)
    );
	
	//ID_ex_reg for mem_write
	pipe_reg #(.WIDTH(1)) ID_EX_reg_for_mem_write(
    .clk(clk), 
    .reset(reset),
    .d(mem_write_id_ex),
    .q(mem_write_ex)
    );
	
	//ID_ex_reg for alu_src
	pipe_reg #(.WIDTH(1)) ID_EX_reg_for_alu_src(
    .clk(clk), 
    .reset(reset),
    .d(alu_src_id_ex),
    .q(alu_src_ex)
    );
	
	//ID_ex_reg for reg_write
	pipe_reg #(.WIDTH(1)) ID_EX_reg_for_reg_write(
    .clk(clk), 
    .reset(reset),
    .d(reg_write_id_ex),
    .q(reg_write_ex)
    );

///////////////////////////// Hazard_detection unit
	// Complete your code here    
Hazard_detection hazard_detection_unit(
    .id_ex_mem_read(mem_read_ex),
    .id_ex_destination_reg(destination_reg_ex),
    .if_id_rs(inst_ID[25:21]), 
    .if_id_rt(inst_ID[20:16]),
    .branch_taken(branch_taken_from_ID), 
    .jump(jump_from_ID),
    //outputs
    .Data_Hazard(data_hazard_from_DHUnit),
    .IF_Flush(flush_from_DHUnit)
    );
           
///////////////////////////// Execution    
	// Complete your code here
EX_pipe_stage EX_Stage(
    .id_ex_instr(inst_EX),
    .reg1(reg1_ex), 
    .reg2(reg2_ex),
    .id_ex_imm_value(imm_value_ex),
    .ex_mem_alu_result(alu_result_mem),
    .mem_wb_write_back_result(write_back_data),
    .id_ex_alu_src(alu_src_ex),
    .id_ex_alu_op(alu_op_ex),
    .Forward_A(forward_A), 
    .Forward_B(forward_B),
    //output
    .alu_in2_out(alu_in2_out_ex_mem),
    .alu_result(alu_result_ex_mem)
    );	
        
///////////////////////////// Forwarding unit
	// Complete your code here 
EX_Forwarding_unit forwarding_unit(
    .ex_mem_reg_write(reg_write_mem),
    .ex_mem_write_reg_addr(destination_reg_mem),
    .id_ex_instr_rs(inst_EX[25:21]),
    .id_ex_instr_rt(inst_EX[20:16]),
    .mem_wb_reg_write(mem_wb_reg_write),
    .mem_wb_write_reg_addr(mem_wb_destination_reg),
    .Forward_A(forward_A),
    .Forward_B(forward_B)
    );
     
///////////////////////////// EX/MEM registers
	// Complete your code here 
//ex_inst to inst_mem reg
pipe_reg #(.WIDTH(32)) inst_mem(
    .clk(clk), 
    .reset(reset),
    .d(inst_EX),
    .q(inst_MEM)
    );
//dest_ex to sedt_mem reg
pipe_reg #(.WIDTH(5)) dest_mem(
    .clk(clk), 
    .reset(reset),
    .d(destination_reg_ex),
    .q(destination_reg_mem)
    );
//alu_ex to alu_mem reg
pipe_reg #(.WIDTH(32))alu_mem (
    .clk(clk), 
    .reset(reset),
    .d(alu_result_ex_mem),
    .q(alu_result_mem)
    );
//alu_2_ex to alu2_mem reg
pipe_reg #(.WIDTH(32)) alu2_mem(
    .clk(clk), 
    .reset(reset),
    .d(alu_in2_out_ex_mem),
    .q(alu_in2_out_mem)
    );
//mem_reg_ex to mem_reg_mem
pipe_reg #(.WIDTH(1))mem_reg_mem (
    .clk(clk), 
    .reset(reset),
    .d(mem_to_reg_ex),
    .q(mem_to_reg_mem)
    );
//mem_read_ex to mem_read_mem
pipe_reg #(.WIDTH(1)) mem_rd_mem(
    .clk(clk), 
    .reset(reset),
    .d(mem_read_ex),
    .q(mem_read_mem)
    );
//mem_wr_ex to mem_wr_mem
pipe_reg #(.WIDTH(1)) mem_wrt_mem(
    .clk(clk), 
    .reset(reset),
    .d(mem_write_ex),
    .q(mem_write_mem)
    );
//reg_wrt_ex to reg_wrt_mem
 pipe_reg #(.WIDTH(1)) reg_wrt_mem (
    .clk(clk), 
    .reset(reset),
    .d(reg_write_ex),
    .q(reg_write_mem)
    );
    
///////////////////////////// memory    
	// Complete your code here
 data_memory mem(
    .clk(clk),
    .mem_access_addr(alu_result_mem),
    .mem_write_data(alu_in2_out_mem),
    .mem_write_en(mem_write_mem),
    .mem_read_en(mem_read_mem),
    .mem_read_data(mem_read_data)
    );    

///////////////////////////// MEM/WB registers  
	// Complete your code here
 //alu_result_mem t0 alu_wb
  pipe_reg #(.WIDTH(32)) alu_wb (
    .clk(clk), 
    .reset(reset),
    .d(alu_result_mem),
    .q(mem_wb_alu_result)
    );
 
 //mem_read_data to mem_wb_mem_read_data 
  pipe_reg #(.WIDTH(32)) wb_mem_read_data (
    .clk(clk), 
    .reset(reset),
    .d(mem_read_data),
    .q(mem_wb_mem_read_data)
    );
    
 //mem_to_reg_mem to mem_wb_mem_to_reg
  pipe_reg #(.WIDTH(1)) wb_mem_to_reg (
    .clk(clk), 
    .reset(reset),
    .d(mem_to_reg_mem),
    .q(mem_wb_mem_to_reg)
    );
    
 //reg_write_mem to mem_wb_reg_write
  pipe_reg #(.WIDTH(1)) wb_reg_write (
    .clk(clk), 
    .reset(reset),
    .d(reg_write_mem),
    .q(mem_wb_reg_write)
    );
    
 //dest_reg_mem to mem_wb_dest_reg  
 pipe_reg #(.WIDTH(5)) mem_wb_dest_reg  (
    .clk(clk), 
    .reset(reset),
    .d(destination_reg_mem),
    .q(mem_wb_destination_reg)
    );
///////////////////////////// writeback    
	// Complete your code here
    
 mux2 #(.mux_width(32)) mem_mux(
    .a(mem_wb_alu_result),
    .b(mem_wb_mem_read_data),
    .sel(mem_wb_mem_to_reg),
    .y(write_back_data)
    );   

assign result = write_back_data;    
endmodule
