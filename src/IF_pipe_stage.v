`timescale 1ns / 1ps


module IF_pipe_stage(
    input clk, reset,
    input en,
    input [9:0] branch_address,
    input [9:0] jump_address,
    input branch_taken,
    input jump,
    output [9:0] pc_plus4,
    output [31:0] instr
    );
    
// write your code here
    //program counter
    reg[9:0] pc;
    //inter. wires
    
    wire [9:0] next_pc;
    wire [9:0] branch_mux_address;
    wire [31:0] inst_mem_to_IF;
    
    //assigning instructions to instrc wires
    always @(posedge clk or posedge reset)  
    begin   
        if(reset)   
           pc <= 10'b0000000000;
         
         else if(en)  
           pc <= next_pc;  
    end  
    assign pc_plus4 = pc + 10'b0000000100;
    
    
     //inst. mem access
    instruction_mem inst_mem (
        .read_addr(pc),
        .data(inst_mem_to_IF));
   
    
    //branch_taken_mux
     mux2 #(.mux_width(10)) pc_mux_beq 
    (   .a(pc_plus4),
        .b(branch_address),
        .sel(branch_taken),
        .y(branch_mux_address));
           
    //jump mux
     mux2 #(.mux_width(10)) jump_mux_beq 
    (   .a(branch_mux_address),
        .b(jump_address),
        .sel(jump),
        .y(next_pc));
        
    //output assignments
    
    assign instr =  inst_mem_to_IF;             
endmodule
