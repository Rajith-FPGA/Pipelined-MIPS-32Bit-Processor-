`timescale 1ns / 1ps


module EX_Forwarding_unit(
    input ex_mem_reg_write,
    input [4:0] ex_mem_write_reg_addr,
    input [4:0] id_ex_instr_rs,
    input [4:0] id_ex_instr_rt,
    input mem_wb_reg_write,
    input [4:0] mem_wb_write_reg_addr,
    output reg [1:0] Forward_A,
    output reg [1:0] Forward_B
    );
    
    always @(*)  
    begin
	// Write your code here that calculates the values of Forward_A and Forward_B
	 // Default values for Forward_A and Forward_B
        Forward_A = 2'b00;
        Forward_B = 2'b00;
        
        // Forwarding for Forward_A from EX/MEM stage
        if (ex_mem_reg_write && (ex_mem_write_reg_addr != 0) && (ex_mem_write_reg_addr == id_ex_instr_rs)) begin
            Forward_A = 2'b10; // Forward from EX/MEM stage
        end
        
        // Forwarding for Forward_B from EX/MEM stage
        if (ex_mem_reg_write && (ex_mem_write_reg_addr != 0) && (ex_mem_write_reg_addr == id_ex_instr_rt)) begin
            Forward_B = 2'b10; // Forward from EX/MEM stage
        end
        
        // Forwarding for Forward_A from MEM/WB stage
        if (mem_wb_reg_write && (mem_wb_write_reg_addr != 0) &&
            !(ex_mem_reg_write && (ex_mem_write_reg_addr != 0) && (ex_mem_write_reg_addr == id_ex_instr_rs)) &&
            (mem_wb_write_reg_addr == id_ex_instr_rs)) begin
            Forward_A = 2'b01; // Forward from MEM/WB stage
        end
        
        // Forwarding for Forward_B from MEM/WB stage
        if (mem_wb_reg_write && (mem_wb_write_reg_addr != 0) &&
            !(ex_mem_reg_write && (ex_mem_write_reg_addr != 0) && (ex_mem_write_reg_addr == id_ex_instr_rt)) &&
            (mem_wb_write_reg_addr == id_ex_instr_rt)) begin
            Forward_B = 2'b01; // Forward from MEM/WB stage
        end
    end 

endmodule
