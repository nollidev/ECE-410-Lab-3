------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : single_cycle_riscv.vhd
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : Top-level RISC-V CPU combining single-cycle datapath and control logic.
--                Executes load, store, add and branch-if-equal instructions.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY single_cycle_riscv IS
    PORT (
        clock    : IN STD_LOGIC;
        out_data : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        pc_out   : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)   -- debug: current PC
    );
END ENTITY;

ARCHITECTURE Structural OF single_cycle_riscv IS
    SIGNAL zero_flag  : STD_LOGIC := '0';
    SIGNAL mem_write  : STD_LOGIC;                      -- dp_13
    SIGNAL reg_write  : STD_LOGIC;                      -- dp_10
    SIGNAL funct7_5   : STD_LOGIC;                      -- dp_3
    SIGNAL alu_src    : STD_LOGIC;                      -- dp_11
    SIGNAL result_src : STD_LOGIC;                      -- dp_14
    SIGNAL output_en  : STD_LOGIC;                      -- dp_15
    SIGNAL pc_src     : STD_LOGIC;                      -- branch taken
    SIGNAL funct3     : STD_LOGIC_VECTOR(2 DOWNTO 0);   -- dp_2
    SIGNAL imm_sel    : STD_LOGIC_VECTOR(2 DOWNTO 0);   -- dp_8
    SIGNAL alu_ctrl   : STD_LOGIC_VECTOR(2 DOWNTO 0);   -- dp_12
    SIGNAL op_code    : STD_LOGIC_VECTOR(6 DOWNTO 0);   -- dp_1

BEGIN

    datapath : ENTITY work.lw_sw_datapath(structural)
        PORT MAP(
            clock      => clock,
            mem_write  => mem_write,
            reg_write  => reg_write,
            alu_src    => alu_src,
            result_src => result_src,
            output_en  => output_en,
            pc_src     => pc_src,
            imm_sel    => imm_sel,
            alu_ctrl   => alu_ctrl,
            op_code    => op_code,
            funct3     => funct3,
            funct7_5   => funct7_5,
            zero_flag  => zero_flag,
            out_data   => out_data,
            pc_out     => pc_out
        );

    control_unit : ENTITY work.controller(behavioral)
        PORT MAP(
            op_code    => op_code,
            funct3     => funct3,
            funct7_5   => funct7_5,
            zero_flag  => zero_flag,
            alu_src    => alu_src,
            result_src => result_src,
            reg_write  => reg_write,
            mem_write  => mem_write,
            output_en  => output_en,
            pc_src     => pc_src,
            imm_sel    => imm_sel,
            alu_ctrl   => alu_ctrl
        );
END Structural;
