------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : single_cycle_controller.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : Single-cycle control unit for a simple RISC-V processor.
--                Decodes opcode, funct3, and funct7 fields to generate
--                ALU, memory, register and branch control signals.
--                Supports: LW, SW, ADD, BEQ
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY controller IS
    PORT (
        op_code    : IN STD_LOGIC_VECTOR(6 DOWNTO 0);   -- dp_1  instruction[6:0]
        funct3     : IN STD_LOGIC_VECTOR(2 DOWNTO 0);   -- dp_2  instruction[14:12]
        funct7_5   : IN STD_LOGIC;                      -- dp_3  instruction[30]
        zero_flag  : IN STD_LOGIC;                      -- from the ALU
        alu_src    : OUT STD_LOGIC;                     -- dp_11
        result_src : OUT STD_LOGIC;                     -- dp_14
        reg_write  : OUT STD_LOGIC;                     -- dp_10
        mem_write  : OUT STD_LOGIC;                     -- dp_13
        output_en  : OUT STD_LOGIC;                     -- dp_15
        pc_src     : OUT STD_LOGIC;                     -- NEW: branch taken
        imm_sel    : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);  -- dp_8
        alu_ctrl   : OUT STD_LOGIC_VECTOR(2 DOWNTO 0)   -- dp_12
    );
END controller;

ARCHITECTURE Behavioral OF controller IS
    -- "controls" is a compact control word encoding all the main control signals.
    -- Bit mapping (from MSB to LSB):
    --   [10]  - Branch instruction (pc_src = branch AND zero_flag)       <-- NEW
    --   [9]   - Selects ALU B operand source (0 = register, 1 = immediate)
    --   [8]   - Selects write-back data source (0 = ALU result, 1 = memory read)
    --   [7]   - Enables register file write
    --   [6]   - Enables data memory write
    --   [5:3] - Selects immediate format (010=I, 011=U, 100=S, 101=B, 110=J)
    --   [2:0] - ALU control operation code (001=AND, 010=OR, 011=XOR, 100=ADD, 101=SUB)
    SIGNAL controls : STD_LOGIC_VECTOR(10 DOWNTO 0);

    -- added for visibility in simulation
    TYPE instruction IS (LW, SW, ADD, BEQ, NOP);
    SIGNAL instr : instruction := NOP;
    SIGNAL aux   : STD_LOGIC_VECTOR(10 DOWNTO 0);

    -- Instruction opcodes
    CONSTANT OPCODE_LW  : STD_LOGIC_VECTOR(6 DOWNTO 0) := "0000011";
    CONSTANT OPCODE_SW  : STD_LOGIC_VECTOR(6 DOWNTO 0) := "0100011";
    CONSTANT OPCODE_ADD : STD_LOGIC_VECTOR(6 DOWNTO 0) := "0110011";
    CONSTANT OPCODE_BEQ : STD_LOGIC_VECTOR(6 DOWNTO 0) := "1100011";

    -- Control words per instruction
    --                                         br src res rw  mw  imm  alu
    CONSTANT CTRL_LW  : STD_LOGIC_VECTOR(10 DOWNTO 0) := "01110010100";   -- 0 1 1 1 0 010 100
    CONSTANT CTRL_SW  : STD_LOGIC_VECTOR(10 DOWNTO 0) := "01001100100";   -- 0 1 0 0 1 100 100
    CONSTANT CTRL_ADD : STD_LOGIC_VECTOR(10 DOWNTO 0) := "00010000100";   -- 0 0 0 1 0 000 100
    CONSTANT CTRL_BEQ : STD_LOGIC_VECTOR(10 DOWNTO 0) := "10000101101";   -- 1 0 0 0 0 101 101
    CONSTANT CTRL_NOP : STD_LOGIC_VECTOR(10 DOWNTO 0) := "00000000000";

BEGIN
    output_en <= '1';
    aux       <= funct7_5 & funct3 & op_code;

    decode : PROCESS (op_code, funct3, funct7_5)
    BEGIN
        controls <= CTRL_NOP; -- default assignment
        instr    <= NOP;

        CASE op_code IS
            WHEN OPCODE_LW =>
                instr    <= LW;
                controls <= CTRL_LW;
            WHEN OPCODE_SW =>
                instr    <= SW;
                controls <= CTRL_SW;
            WHEN OPCODE_ADD =>
                IF funct3 = "000" AND funct7_5 = '0' THEN
                    instr    <= ADD;
                    controls <= CTRL_ADD;
                END IF;
            WHEN OPCODE_BEQ =>
                IF funct3 = "000" THEN
                    instr    <= BEQ;
                    controls <= CTRL_BEQ;
                END IF;
            WHEN OTHERS =>
                instr    <= NOP;
                controls <= CTRL_NOP;
        END CASE;
    END PROCESS;

    -- controller output assignments
    alu_src    <= controls(9);
    result_src <= controls(8);
    reg_write  <= controls(7);
    mem_write  <= controls(6);
    imm_sel    <= controls(5 DOWNTO 3);
    alu_ctrl   <= controls(2 DOWNTO 0);

    -- branch is taken only when it is a BEQ and the ALU (rs1 - rs2) result is zero
    pc_src     <= controls(10) AND zero_flag;

END Behavioral;
