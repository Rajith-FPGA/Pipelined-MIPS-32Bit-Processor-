# ⚙️ 32-bit Pipelined MIPS Processor (Academic Project)

Author: Rajith Senaratna  
Platform: Xilinx Vivado   
Language: Verilog HDL  
Date: November 2024  



## 📘 Overview
This project implements a **5-stage pipelined MIPS-32 processor** in Verilog HDL.  
The design executes arithmetic, logic, memory, and control instructions using an instruction-level pipeline.

The goal was to understand **CPU pipelining**, **data hazards**, and **control hazards**, and to verify functional correctness through waveform analysis.

 🧠 **Note:**  
1. This project was completed as part of a university Digital Design Lab.  
2. The processor modules were fully implemented by me, but the official testbench and memory initialization scripts were provided by the instructor.  
 Therefore, only the architectural design and pipeline logic are included here.


## 🧩 Architecture Overview

| Stage | Description |
|:------|:-------------|
| **IF – Instruction Fetch** | Fetches instruction and calculates the next program counter (PC). |
| **ID – Instruction Decode** | Decodes instruction and reads register operands. |
| **EX – Execute** | Performs arithmetic/logic operations and computes memory addresses. |
| **MEM – Memory Access** | Reads/writes to memory. |
| **WB – Write Back** | Writes the result back to the register file. |

### ⚙️ Supporting Units
 **Forwarding Unit:** Resolves data hazards by forwarding values from EX/MEM or MEM/WB.  
 **Hazard Detection Unit:** Inserts stalls on load-use or branch hazards.  
 **Branch Control Logic:** Updates PC on branch/jump instructions.



## 🔬 Simulation Results (Instructor Testbench)

Testing verified:
- Correct register/memory updates for load/store instructions  
- Proper forwarding and stalling behavior for dependent operations  
- Correct branch and jump execution without pipeline corruption  

**All pipeline stages and hazard units operated as expected.**

# Example TCL simulation output excerpt:

CONTROL HAZARD BRANCH success!
CONTROL HAZARD JUMP success!
DATA HAZARD RS DEPENDENCY success!
DATA HAZARD RT DEPENDENCY success!
Simulation completed at 2500 ns
