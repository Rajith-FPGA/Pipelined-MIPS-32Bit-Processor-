`timescale 1ns / 1ps


module ID_pipe_stage(
    input  clk, reset,
    input  [9:0] pc_plus4,
    input  [31:0] instr,
    input  mem_wb_reg_write,
    input  [4:0] mem_wb_write_reg_addr,
    input  [31:0] mem_wb_write_back_data,
    input  Data_Hazard,
    input  Control_Hazard,
    output [31:0] reg1, reg2,
    output [31:0] imm_value,
    output [9:0] branch_address,
    output [9:0] jump_address,
    output branch_taken,
    output [4:0] destination_reg, 
    output mem_to_reg,
    output [1:0] alu_op,
    output mem_read,  
    output mem_write,
    output alu_src,
    output reg_write,
    output jump
    );
    
    // write your code here 
    // Remember that we test IF the branch is taken or not in the decode stage.
    
    
    //wires to break down instructions
    wire[5:0] instr_31_26; 
    wire[4:0] instr_25_21, instr_20_16, instr_15_11;
    wire[15:0] instr_15_0;
    
    
    //wires from control output
    wire reg_dst_from_control, mem_to_reg_from_control; 
    wire [1:0] alu_op_from_control;  
    wire mem_read_from_control, mem_write_from_control, alu_src_from_control, reg_write_from_control, branch_from_control, jump_from_control;   
    
    //wre for control output
    wire [6:0] control_output;
    
    //wire to control mux
    wire [6:0] control_mux_output;
    
    //wire from shift left
    wire [25:0] shifted_instr_25_0;
    
    //wires to get branch address
    wire [31:0] sign_extended;
    wire [31:0] extended_pc_plus4;
    wire [31:0] branch;
    
    //wires form registers
    wire [31:0] reg1_data, reg2_data;
    
    //wire from eq test
    wire eq_test_results;
    
    //wire to branch taken
    wire branch_AND_eq_test_results;
    
    //wre from dest.reg mux
    wire [4:0] dest_reg_mux_out;
    
    //assigning instruction breakdown wires
    assign instr_31_26 = instr[31:26];
    assign instr_25_21 = instr[25:21];
    assign instr_20_16 = instr[20:16];
    assign instr_15_11 = instr[15:11];
    assign instr_15_0 = instr[15:0]; 
    
    assign shifted_instr_25_0 = {instr[23:0], 2'b00};  
    
    //declaring the controler
    
    control id_control(
    .reset(reset),
    .opcode(instr_31_26),  
    //outputs
    .reg_dst(reg_dst_from_control),
    .mem_to_reg(mem_to_reg_from_control), 
    .alu_op(alu_op_from_control),  
    .mem_read(mem_read_from_control),
    .mem_write(mem_write_from_control),
    .alu_src(alu_src_from_control),
    .reg_write(reg_write_from_control),
    .branch(branch_from_control),
    .jump(jump_from_control) 
    );
    
     //creating the control_haz_mux input a
    assign control_output = {mem_to_reg_from_control, alu_op_from_control, mem_read_from_control,
                         mem_write_from_control, alu_src_from_control, reg_write_from_control};
    // OR gate for combining hazards
                      
                         
    //control_haz_mux
    mux2 #(.mux_width(7)) control_haz_mux 
    (   .a(control_output),
        .b(7'b0000000),
        .sel(Data_Hazard |Control_Hazard),
        .y(control_mux_output)
    );                     

    //sign extending
    sign_extend sign_extened_instr(
        .sign_ex_in(instr_15_0),
        .sign_ex_out(sign_extended)
    ); 
    //calculating branch address 
    assign extended_pc_plus4 = {22'b0, pc_plus4}; // Extend pc_plus4 to 32 bits
    assign branch = extended_pc_plus4 + {sign_extended[29:0], 2'b00};
    
    //setting up register files
    register_file reg_file_one(
    .clk(clk),
    .reset(reset),  
    .reg_write_en(mem_wb_reg_write),  
    .reg_write_dest(mem_wb_write_reg_addr),  
    .reg_write_data(mem_wb_write_back_data),
    .reg_read_addr_1(instr_25_21), 
    .reg_read_addr_2(instr_20_16), 
    //outputs
    .reg_read_data_1(reg1_data),  
    .reg_read_data_2(reg2_data) 
    );                        
                             	
    assign eq_test_results = ((reg1 ^ reg2) == 32'd0) ? 1'b1: 1'b0;
    
    assign branch_AND_eq_test_results = branch_from_control & eq_test_results;
    
    //register destination mux
     mux2 #(.mux_width(5)) register_dest_mux 
    (   .a(instr_20_16),
        .b(instr_15_11),
        .sel(reg_dst_from_control),
        .y(dest_reg_mux_out));   
    
    
    //connecting all the signals to output ports
    assign reg1 = reg1_data;
    assign reg2 = reg2_data;
    assign imm_value = sign_extended;
    assign branch_address = branch[9:0];
    assign jump_address = shifted_instr_25_0[9:0];
    assign branch_taken = branch_AND_eq_test_results;
    assign destination_reg = dest_reg_mux_out; 
    assign mem_to_reg = control_mux_output[6];
    assign alu_op = control_mux_output[5:4];
    assign mem_read = control_mux_output[3];  
    assign mem_write = control_mux_output[2];
    assign alu_src = control_mux_output[1];
    assign reg_write = control_mux_output[0];
    assign jump = jump_from_control;
       
endmodule
