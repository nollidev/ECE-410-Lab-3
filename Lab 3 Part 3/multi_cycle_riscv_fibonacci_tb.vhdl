------------------------------------------------------------------------
-- University  : University of Alberta
-- Course     : ECE 410
-- Project    : Lab 3
-- File       : multi_cycle_riscv_fibonacci_tb.vhdl
-- Description: Testbench for the recursive Fibonacci program.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY multi_cycle_riscv_fibonacci_tb IS
END ENTITY;

ARCHITECTURE tb OF multi_cycle_riscv_fibonacci_tb IS
    SIGNAL clock  : STD_LOGIC := '0';
    SIGNAL reset  : STD_LOGIC := '0';
    SIGNAL result : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
BEGIN
    DUT : ENTITY work.multi_cycle_riscv(structural)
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
        FOR i IN 0 TO 8000 LOOP
            clock <= '1';
            WAIT FOR 2 ns;
            clock <= '0';
            WAIT FOR 2 ns;
        END LOOP;
        WAIT;
    END PROCESS;

    assertion_process : PROCESS
        VARIABLE cycle_count : NATURAL := 0;
    BEGIN
        WAIT UNTIL falling_edge(clock);
        cycle_count := cycle_count + 1;
        WAIT FOR 1 ns;

        CASE cycle_count IS
            WHEN 16 =>
                ASSERT result = x"00000002"
                    REPORT "fib(10): addi t0, x0, 2 should produce 2"
                    SEVERITY ERROR;
            WHEN 19 =>
                ASSERT result = x"00000050"
                    REPORT "fib(10): blt should calculate the done target address"
                    SEVERITY ERROR;
            WHEN 20 =>
                ASSERT result = x"0000001C"
                    REPORT "fib(10): blt should not branch when a0=10 and t0=2"
                    SEVERITY ERROR;
            WHEN 23 =>
                ASSERT result = x"000003F0"
                    REPORT "fib(10): stack allocation should set sp to 1008"
                    SEVERITY ERROR;
            WHEN 27 =>
                ASSERT result = x"000003FC"
                    REPORT "fib(10): sw ra, 12(sp) should address byte 1020"
                    SEVERITY ERROR;
            WHEN 31 =>
                ASSERT result = x"000003F8"
                    REPORT "fib(10): sw s0, 8(sp) should address byte 1016"
                    SEVERITY ERROR;
            WHEN 35 =>
                ASSERT result = x"0000000A"
                    REPORT "fib(10): saving n in s0 should produce 10"
                    SEVERITY ERROR;
            WHEN 39 =>
                ASSERT result = x"00000009"
                    REPORT "fib(10): setting a0 to s0-1 should produce 9"
                    SEVERITY ERROR;
            WHEN 42 =>
                ASSERT result = x"00000030"
                    REPORT "fib(10): jalr should write return address 48 to ra"
                    SEVERITY ERROR;
            WHEN 43 =>
                ASSERT result = x"00000010"
                    REPORT "fib(10): jalr should jump to fib at address 16"
                    SEVERITY ERROR;

            WHEN 47 =>
                ASSERT result = x"00000002"
                    REPORT "fib(9): addi t0, x0, 2 should produce 2"
                    SEVERITY ERROR;
            WHEN 50 =>
                ASSERT result = x"00000050"
                    REPORT "fib(9): blt should calculate the done target address"
                    SEVERITY ERROR;
            WHEN 54 =>
                ASSERT result = x"000003E0"
                    REPORT "fib(9): stack allocation should set sp to 992"
                    SEVERITY ERROR;
            WHEN 58 =>
                ASSERT result = x"000003EC"
                    REPORT "fib(9): sw ra, 12(sp) should address byte 1004"
                    SEVERITY ERROR;
            WHEN 62 =>
                ASSERT result = x"000003E8"
                    REPORT "fib(9): sw s0, 8(sp) should address byte 1000"
                    SEVERITY ERROR;
            WHEN 66 =>
                ASSERT result = x"00000009"
                    REPORT "fib(9): saving n in s0 should produce 9"
                    SEVERITY ERROR;
            WHEN 70 =>
                ASSERT result = x"00000008"
                    REPORT "fib(9): setting a0 to s0-1 should produce 8"
                    SEVERITY ERROR;
            WHEN 73 =>
                ASSERT result = x"00000030"
                    REPORT "fib(9): jalr should write return address 48 to ra"
                    SEVERITY ERROR;
            WHEN 74 =>
                ASSERT result = x"00000010"
                    REPORT "fib(9): jalr should jump to fib at address 16"
                    SEVERITY ERROR;

            WHEN 78 =>
                ASSERT result = x"00000002"
                    REPORT "fib(8): addi t0, x0, 2 should produce 2"
                    SEVERITY ERROR;
            WHEN 81 =>
                ASSERT result = x"00000050"
                    REPORT "fib(8): blt should calculate the done target address"
                    SEVERITY ERROR;
            WHEN 85 =>
                ASSERT result = x"000003D0"
                    REPORT "fib(8): stack allocation should set sp to 976"
                    SEVERITY ERROR;
            WHEN 89 =>
                ASSERT result = x"000003DC"
                    REPORT "fib(8): sw ra, 12(sp) should address byte 988"
                    SEVERITY ERROR;
            WHEN 93 =>
                ASSERT result = x"000003D8"
                    REPORT "fib(8): sw s0, 8(sp) should address byte 984"
                    SEVERITY ERROR;
            WHEN 97 =>
                ASSERT result = x"00000008"
                    REPORT "fib(8): saving n in s0 should produce 8"
                    SEVERITY ERROR;
            WHEN 101 =>
                ASSERT result = x"00000007"
                    REPORT "fib(8): setting a0 to s0-1 should produce 7"
                    SEVERITY ERROR;
            WHEN 104 =>
                ASSERT result = x"00000030"
                    REPORT "fib(8): jalr should write return address 48 to ra"
                    SEVERITY ERROR;
            WHEN 105 =>
                ASSERT result = x"00000010"
                    REPORT "fib(8): jalr should jump to fib at address 16"
                    SEVERITY ERROR;
            WHEN 7133 =>
                ASSERT result = x"00000037"
                    REPORT "fibonacci(10) should produce 55 in a0"
                    SEVERITY ERROR;
            WHEN 7154 | 7157 =>
                ASSERT result = x"00000014"
                    REPORT "execution should remain stopped after the HALT instruction"
                    SEVERITY ERROR;
            WHEN OTHERS =>
                NULL;
        END CASE;
    END PROCESS;
END ARCHITECTURE;
