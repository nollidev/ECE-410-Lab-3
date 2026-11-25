------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : alu_tb.vhdl
-- Authors     : Antonio Alejandro Andara Lara, Nathaniel Edillon
-- Date        : 24-Nov-2026
------------------------------------------------------------------------
-- Description  : 32-bit ALU performing AND, OR, XOR, ADD, and SUB
--                3-bit control signal (alu_ctrl).
--                'zero_flag' = '1' when result = 0.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY alu_tb IS
END ENTITY;

ARCHITECTURE Structural OF alu_tb IS
    SIGNAL src_a, src_b : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL alu_ctrl     : STD_LOGIC_VECTOR(2 DOWNTO 0); 
    SIGNAL result       : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL zero_flag    : STD_LOGIC;
BEGIN

    ALU : ENTITY work.alu(Behavioral)
        PORT MAP(
            src_a       => src_a,
            src_b       => src_b,
            alu_ctrl    => alu_ctrl,
            result      => result,
            zero_flag   => zero_flag
        );
    
    ctrl : PROCESS IS BEGIN

        alu_ctrl <= "001"; -- AND
        wait for 1 ns;
        alu_ctrl <= "010"; -- OR 
        wait for 1 ns;
        alu_ctrl <= "011"; -- XOR 
        wait for 1 ns;
        alu_ctrl <= "100"; -- ADD
        wait for 1 ns;
        alu_ctrl <= "101"; -- SUB
        wait for 1 ns;

    END PROCESS ctrl;

    src : PROCESS IS BEGIN

        -- test for AND, OR, XOR
        src_a <= "0000_1010_1100_1111_0000_0000_0000_0000";
        src_b <= "0000_0101_0011_1111_0000_0000_0000_0000";
        wait for 3 ns;

        -- test for ADD, SUB
        src_a <= x"0000_0010";
        src_b <= x"0000_0010";
        wait for 2 ns;

    END PROCESS src;

END Structural;
