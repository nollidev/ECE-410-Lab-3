------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : multi_cycle_riscv_rv32i_tb.vhdl
-- Description : Testbench for ADDI, BLT, JALR, and HALT.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY multi_cycle_riscv_rv32i_tb IS
END ENTITY;

ARCHITECTURE tb OF multi_cycle_riscv_rv32i_tb IS
    SIGNAL clock  : STD_LOGIC := '0';
    SIGNAL reset  : STD_LOGIC := '0';
    SIGNAL result : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
BEGIN
    DUT : ENTITY work.multi_cycle_riscv(structural)
        GENERIC MAP(
            USE_RV32I_TEST_MEMORY => TRUE
        )
        PORT MAP(
            clock  => clock,
            reset  => reset,
            result => result
        );

    clock_process : PROCESS
    BEGIN
        reset <= '1';
        WAIT FOR 1 ns;
        reset <= '0';
        WAIT FOR 1 ns;
        FOR i IN 0 TO 39 LOOP
            clock <= '1';
            WAIT FOR 2 ns;
            clock <= '0';
            WAIT FOR 2 ns;
        END LOOP;
        WAIT;
    END PROCESS;

    assertion_process : PROCESS
        VARIABLE cycle_count : NATURAL := 0;
        VARIABLE halt_result : STD_LOGIC_VECTOR(31 DOWNTO 0);
        VARIABLE halt_seen   : BOOLEAN := FALSE;
    BEGIN
        WAIT UNTIL falling_edge(clock);
        cycle_count := cycle_count + 1;
        WAIT FOR 1 ns;

        -- Cycle 1 is FETCH; ADDI, BLT, and JALR then take 4, 3, and 4 states.
        CASE cycle_count IS
            WHEN 4 =>
                ASSERT result = x"00000003"
                    REPORT "ADDI should calculate 3 for x1"
                    SEVERITY ERROR;
            WHEN 8 =>
                ASSERT result = x"00000007"
                    REPORT "ADDI should calculate 7 for x2"
                    SEVERITY ERROR;
            WHEN 11 =>
                ASSERT result = x"00000010"
                    REPORT "BLT should target address 16 after comparing x1=3 against x2=7"
                    SEVERITY ERROR;
            WHEN 15 =>
                ASSERT result = x"00000028"
                    REPORT "the taken BLT should skip the instruction at address 12"
                    SEVERITY ERROR;
            WHEN 18 =>
                ASSERT result = x"00000018"
                    REPORT "JALR should write the return address 24 to x5"
                    SEVERITY ERROR;
            WHEN 19 =>
                ASSERT result = x"00000028"
                    REPORT "JALR should jump to address 40"
                    SEVERITY ERROR;
            WHEN 23 =>
                ASSERT result = x"0000002A"
                    REPORT "execution should resume at address 40 and calculate 42"
                    SEVERITY ERROR;
            WHEN 25 =>
                halt_result := result;
                halt_seen := TRUE;
                ASSERT result = x"00000034"
                    REPORT "the processor should reach the HALT instruction at address 44"
                    SEVERITY ERROR;
            WHEN OTHERS =>
                IF halt_seen THEN
                    ASSERT result = halt_result
                        REPORT "the processor should remain halted with a stable result"
                        SEVERITY ERROR;
                END IF;
        END CASE;
    END PROCESS;
END ARCHITECTURE;
