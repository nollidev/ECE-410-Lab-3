------------------------------------------------------------------------
-- Self-checking testbench for the single-cycle RISC-V CPU (LW, SW, ADD, BEQ)
--
-- Clock: period 10 ns, rising edges at 5, 15, 25 ... ns.
-- Each instruction executes in one clock cycle. The checks are made at
-- t = 4 + 10*k ns, just BEFORE the rising edge that completes instruction k,
-- when the PC, the instruction and all control signals are settled.
--
-- What is observed for each instruction:
--   pc_out   : address of the instruction being executed
--   out_data : result_mux output (load data / ALU result / SUB result of a BEQ)
-- The decoded control signals (alu_src, reg_write, mem_write, ... pc_src)
-- are not top-level ports, so add them to the waveform from
-- /single_cycle_riscv_tb/DUT/ (see the lab guide).
------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY single_cycle_riscv_tb IS
END ENTITY;

ARCHITECTURE tb OF single_cycle_riscv_tb IS

    CONSTANT N_CYCLES : INTEGER := 12;

    -- DUT port signals
    SIGNAL clock    : STD_LOGIC                     := '0';
    SIGNAL out_data : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL pc_out   : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL done     : STD_LOGIC                     := '0';

    TYPE word_array IS ARRAY (0 TO N_CYCLES - 1) OF STD_LOGIC_VECTOR(31 DOWNTO 0);

    -- PC of the instruction executing in each cycle
    CONSTANT exp_pc : word_array := (
        x"00000000",  -- 0  lw  x11, 4(x10)
        x"00000004",  -- 1  sw  x11, 8(x10)
        x"00000008",  -- 2  lw  x12, 12(x0)
        x"0000000C",  -- 3  add x13, x12, x11
        x"00000010",  -- 4  lw  x14, 8(x0)
        x"00000014",  -- 5  beq x14, x11, +8   (taken)
        x"0000001C",  -- 6  beq x12, x11, +8   (0x18 skipped, not taken)
        x"00000020",  -- 7  add x16, x13, x12
        x"00000024",  -- 8  beq x0, x0, -4     (taken, backward)
        x"00000020",  -- 9  add x16, x13, x12
        x"00000024",  -- 10 beq x0, x0, -4
        x"00000020"   -- 11 add x16, x13, x12
    );

    -- out_data (write-back mux output) in each cycle
    CONSTANT exp_out : word_array := (
        x"12345678",  -- 0  loaded word
        x"00000008",  -- 1  SW: ALU result = address 0 + 8
        x"11111111",  -- 2  loaded word
        x"23456789",  -- 3  0x11111111 + 0x12345678
        x"12345678",  -- 4  word read back from address 8 (written by SW)
        x"00000000",  -- 5  BEQ: rs1 - rs2 = 0  -> zero_flag = 1 -> branch taken
        x"FEDCBA99",  -- 6  BEQ: 0x11111111 - 0x12345678 (non-zero -> not taken)
        x"3456789A",  -- 7  0x23456789 + 0x11111111
        x"00000000",  -- 8  BEQ x0,x0 -> taken
        x"3456789A",  -- 9
        x"00000000",  -- 10
        x"3456789A"   -- 11
    );

    -- 32-bit value to hex text for readable reports
    FUNCTION hex(v : STD_LOGIC_VECTOR(31 DOWNTO 0)) RETURN STRING IS
        CONSTANT digits : STRING(1 TO 16) := "0123456789ABCDEF";
        VARIABLE r      : STRING(1 TO 8);
        VARIABLE n      : INTEGER;
    BEGIN
        FOR i IN 0 TO 7 LOOP
            n      := to_integer(unsigned(v(31 - 4 * i DOWNTO 28 - 4 * i)));
            r(i + 1) := digits(n + 1);
        END LOOP;
        RETURN r;
    END FUNCTION;

BEGIN

    -- DUT instance
    DUT : ENTITY work.single_cycle_riscv(structural)
        PORT MAP(
            clock    => clock,
            out_data => out_data,
            pc_out   => pc_out
        );

    clk_process : PROCESS
    BEGIN
        WHILE done = '0' LOOP
            clock <= '0'; WAIT FOR 5 ns;
            clock <= '1'; WAIT FOR 5 ns;
        END LOOP;
        WAIT;
    END PROCESS;

    check_process : PROCESS
    BEGIN
        WAIT FOR 4 ns;                                   -- just before the first rising edge
        FOR k IN 0 TO N_CYCLES - 1 LOOP
            ASSERT pc_out = exp_pc(k)
                REPORT "cycle " & INTEGER'IMAGE(k) & ": PC = " & hex(pc_out) &
                       ", expected " & hex(exp_pc(k))
                SEVERITY error;
            ASSERT out_data = exp_out(k)
                REPORT "cycle " & INTEGER'IMAGE(k) & ": out_data = " & hex(out_data) &
                       ", expected " & hex(exp_out(k))
                SEVERITY error;
            REPORT "cycle " & INTEGER'IMAGE(k) & " OK: PC = " & hex(pc_out) &
                   "  out_data = " & hex(out_data) SEVERITY note;
            WAIT FOR 10 ns;
        END LOOP;

        REPORT "single_cycle_riscv_tb finished" SEVERITY note;
        done <= '1';
        WAIT;
    END PROCESS;

END ARCHITECTURE;
