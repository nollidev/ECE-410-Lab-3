------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : multi_cycle_riscv_tb.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : Testbench for the multi cycle RISC-V CPU core
--                Program is preloaded in the combined memory module
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY multi_cycle_riscv_tb IS
END ENTITY;

ARCHITECTURE tb OF multi_cycle_riscv_tb IS

    SIGNAL clock  : STD_LOGIC                     := '0';
    SIGNAL reset  : STD_LOGIC                     := '0';
    SIGNAL result : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');

BEGIN

    DUT : ENTITY work.multi_cycle_riscv(structural)
        PORT MAP(
            clock  => clock,
            reset  => reset,
            result => result
        );

    PROCESS IS BEGIN
        reset <= '1';
        WAIT FOR 1 ns;
        reset <= '0';
        WAIT FOR 1 ns;
        FOR i IN 0 TO 99 LOOP
            clock <= '1';
            WAIT FOR 2 ns;
            clock <= '0';
            WAIT FOR 2 ns;
        END LOOP;
        WAIT;
    END PROCESS;

    PROCESS IS
        VARIABLE cycle_count : NATURAL := 0;
    BEGIN
        WAIT UNTIL falling_edge(clock);
        cycle_count := cycle_count + 1;
        WAIT FOR 1 ns;

        CASE cycle_count IS
            WHEN 5 =>
                ASSERT result = x"00000001"
                    REPORT "lw x7 should read 1 from address 256"
                    SEVERITY ERROR;
            WHEN 10 =>
                ASSERT result = x"00000005"
                    REPORT "lw x8 should read 5 from address 260"
                    SEVERITY ERROR;
            WHEN 14 =>
                ASSERT result = x"00000001"
                    REPORT "the first add should produce 1 in x6"
                    SEVERITY ERROR;
            WHEN 28 =>
                ASSERT result = x"00000002"
                    REPORT "the second add should produce 2 in x6"
                    SEVERITY ERROR;
            WHEN 42 =>
                ASSERT result = x"00000003"
                    REPORT "the third add should produce 3 in x6"
                    SEVERITY ERROR;
            WHEN 56 =>
                ASSERT result = x"00000004"
                    REPORT "the fourth add should produce 4 in x6"
                    SEVERITY ERROR;
            WHEN 70 =>
                ASSERT result = x"00000005"
                    REPORT "the fifth add should produce 5 in x6"
                    SEVERITY ERROR;
            WHEN 82 =>
                ASSERT result = x"00000005"
                    REPORT "lw x10 should read the stored value 5 from address 264"
                    SEVERITY ERROR;
            WHEN OTHERS =>
                NULL;
        END CASE;
    END PROCESS;

END ARCHITECTURE;
