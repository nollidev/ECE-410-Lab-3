# ECE410 Lab 3 - Part 1 (single-cycle RISC-V CPU)

## Pre-lab signal table (numbers from single_cycle_datapath.png)
| # | Name         | Width | Function |
|---|--------------|-------|----------|
| 1 | op_code      | 7     | instruction[6:0], opcode to controller |
| 2 | funct3       | 3     | instruction[14:12] to controller |
| 3 | funct7_5     | 1     | instruction[30] (ADD vs SUB) to controller |
| 4 | rs1_addr     | 5     | instruction[19:15], register file A1 |
| 5 | rs2_addr     | 5     | instruction[24:20], register file A2 |
| 6 | rd_addr      | 5     | instruction[11:7], register file A3 |
| 7 | instr_imm    | 25    | instruction[31:7] into the extender |
| 8 | imm_sel      | 3     | immediate format select (010 I, 011 U, 100 S, 101 B, 110 J) |
| 9 | imm_ext      | 32    | sign-extended immediate |
| 10| reg_write    | 1     | register file write enable |
| 11| alu_src      | 1     | ALU B operand: 0 = rs2, 1 = immediate |
| 12| alu_ctrl     | 3     | ALU op (001 AND, 010 OR, 011 XOR, 100 ADD, 101 SUB) |
| 13| mem_write    | 1     | data memory write enable |
| 14| result_src   | 1     | write-back: 0 = ALU result, 1 = memory data |
| 15| output_en    | 1     | tri-state output buffer enable |
| - | pc_src       | 1     | NEW (branch): 0 = PC+4, 1 = PC+imm (= branch AND zero_flag) |

## Files
design/        : all VHDL sources (add as Design Sources)
testbenches/   : all testbenches (add as Simulation Sources)
