------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : adder_32_tb.vhdl
-- Authors     : Antonio Alejandro Andara Lara, Nathaniel Edillon
-- Date        : 24-Nov-2026 
------------------------------------------------------------------------
-- Description : 32-bit adder (basic version, no carry or overflow)
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY adder_32_tb IS
END ENTITY;

ARCHITECTURE Structural OF adder_32_tb IS
    SIGNAL clk                  : STD_LOGIC := '0';
    SIGNAL op_a, op_b, sum      : STD_LOGIC_VECTOR(31 downto 0);
BEGIN

    ADD : ENTITY work.adder_32(Behavioral)
        PORT MAP(
            op_a => op_a,
            op_b => op_b,
            sum  => sum
        );

    mem : PROCESS IS BEGIN

        clk <= '1';
        wait for 1 ns;
        clk <= '0';
        wait for 1 ns;

    END PROCESS mem;

    comb : PROCESS IS BEGIN

        op_a <= sum when rising_edge(clk) else op_a; 
        op_b <= x"00000004"; 

    END PROCESS comb;

END Structural;
