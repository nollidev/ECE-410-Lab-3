------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : single_cycle_datapath.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : Structural implementation of a single-cycle RISC-V datapath.
--                Includes PC, instruction fetch, decode, ALU, memory, write-back
--                and the branch (BEQ) target / next-PC selection logic.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY lw_sw_datapath IS
    PORT (
        clock      : IN STD_LOGIC;
        -- control inputs (from the controller)
        mem_write  : IN STD_LOGIC;                      -- dp_13
        reg_write  : IN STD_LOGIC;                      -- dp_10
        alu_src    : IN STD_LOGIC;                      -- dp_11
        result_src : IN STD_LOGIC;                      -- dp_14
        output_en  : IN STD_LOGIC;                      -- dp_15
        pc_src     : IN STD_LOGIC;                      -- NEW: 1 = take branch
        imm_sel    : IN STD_LOGIC_VECTOR(2 DOWNTO 0);   -- dp_8
        alu_ctrl   : IN STD_LOGIC_VECTOR(2 DOWNTO 0);   -- dp_12
        -- status outputs (to the controller)
        op_code    : OUT STD_LOGIC_VECTOR(6 DOWNTO 0);  -- dp_1
        funct3     : OUT STD_LOGIC_VECTOR(2 DOWNTO 0);  -- dp_2
        funct7_5   : OUT STD_LOGIC;                     -- dp_3
        zero_flag  : OUT STD_LOGIC;
        -- CPU output
        out_data   : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        -- debug output (observe the program counter in the testbench)
        pc_out     : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
END ENTITY;

ARCHITECTURE structural OF lw_sw_datapath IS

    SIGNAL pc, pc_next                      : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL pc_plus4, pc_target              : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL instruction, imm_ext, alu_result : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL rs1_data, rs2_data, rd_data      : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL result_mux_o                     : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL alu_mux_o                        : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');

BEGIN
    op_code  <= instruction(6 DOWNTO 0);     -- dp_1
    funct3   <= instruction(14 DOWNTO 12);   -- dp_2
    funct7_5 <= instruction(30);             -- dp_3
    pc_out   <= pc;

------------------------------------------------------------------------
-- FETCH BLOCK
------------------------------------------------------------------------
    -- PC + 4
    dp_pc_adder : ENTITY work.adder_32(behavioral)
        PORT MAP(
            op_a => pc,
            op_b => x"00000004",
            sum  => pc_plus4
        );

    -- Branch target = PC + immediate (B-type offset)
    dp_branch_adder : ENTITY work.adder_32(behavioral)
        PORT MAP(
            op_a => pc,
            op_b => imm_ext,
            sum  => pc_target
        );

    -- Next-PC select: 0 = PC + 4, 1 = branch target
    dp_pc_src : ENTITY work.mux_2to1(behavioral)
        PORT MAP(
            in0   => pc_plus4,
            in1   => pc_target,
            out_y => pc_next,
            sel   => pc_src
        );

    dp_pc : ENTITY work.program_counter(behavioral)
        PORT MAP(
            clock   => clock,
            pc_out  => pc,
            pc_next => pc_next
        );

    dp_instr_mem : ENTITY work.instr_mem(rtl)
        PORT MAP(
            address => pc,
            data    => instruction
        );

------------------------------------------------------------------------
-- DECODE BLOCK
------------------------------------------------------------------------
    dp_regfile : ENTITY work.register_file(behavioral)
        PORT MAP(
            clock    => clock,
            rs1_addr => instruction(19 DOWNTO 15),   -- dp_4
            rs2_addr => instruction(24 DOWNTO 20),   -- dp_5
            rd_addr  => instruction(11 DOWNTO 7),    -- dp_6
            rd_data  => result_mux_o,
            rs1_data => rs1_data,
            rs2_data => rs2_data,
            rd_we    => reg_write                    -- dp_10
        );

    dp_extend : ENTITY work.extension_unit(behavioral)
        PORT MAP(
            din  => instruction(31 DOWNTO 7),        -- dp_7
            ctrl => imm_sel,                         -- dp_8
            dout => imm_ext                          -- dp_9
        );

------------------------------------------------------------------------
-- EXECUTE & MEMORY BLOCK
------------------------------------------------------------------------
    dp_alu_src : ENTITY work.mux_2to1(behavioral)
        PORT MAP(
            in0   => rs2_data,
            in1   => imm_ext,
            out_y => alu_mux_o,
            sel   => alu_src                         -- dp_11
        );

    dp_alu : ENTITY work.alu(behavioral)
        PORT MAP(
            src_a     => rs1_data,
            src_b     => alu_mux_o,
            alu_ctrl  => alu_ctrl,                   -- dp_12
            result    => alu_result,
            zero_flag => zero_flag
        );

    dp_data_mem : ENTITY work.data_mem(rtl)
        PORT MAP(
            clock      => clock,
            address    => alu_result,
            write_data => rs2_data,
            data       => rd_data,
            write_en   => mem_write                  -- dp_13
        );

------------------------------------------------------------------------
-- WRITE-BACK BLOCK
------------------------------------------------------------------------
    dp_result_src : ENTITY work.mux_2to1(behavioral)
        PORT MAP(
            in0   => alu_result,
            in1   => rd_data,
            out_y => result_mux_o,
            sel   => result_src                      -- dp_14
        );

    dp_tri_state_buffer : ENTITY work.tri_state_buffer(Behavioral)
        PORT MAP(
            output_en     => output_en,              -- dp_15
            buffer_input  => result_mux_o,
            buffer_output => out_data
        );

END structural;
