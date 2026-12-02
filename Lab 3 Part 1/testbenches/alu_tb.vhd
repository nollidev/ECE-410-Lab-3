LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY alu_tb IS
END ENTITY;

ARCHITECTURE tb OF alu_tb IS
    SIGNAL src_a, src_b : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL alu_ctrl     : STD_LOGIC_VECTOR(2 DOWNTO 0)  := (OTHERS => '0');
    SIGNAL result       : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL zero_flag    : STD_LOGIC;
BEGIN
    DUT : ENTITY work.alu(behavioral)
        PORT MAP(src_a => src_a, src_b => src_b, alu_ctrl => alu_ctrl,
                 result => result, zero_flag => zero_flag);

    stim : PROCESS
    BEGIN
        src_a <= x"F0F0F0F0"; src_b <= x"FF00FF00";

        alu_ctrl <= "001"; WAIT FOR 10 ns;   -- AND
        ASSERT result = x"F000F000" REPORT "AND FAILED" SEVERITY error;
        ASSERT zero_flag = '0' REPORT "AND zero flag FAILED" SEVERITY error;

        alu_ctrl <= "010"; WAIT FOR 10 ns;   -- OR
        ASSERT result = x"FFF0FFF0" REPORT "OR FAILED" SEVERITY error;

        alu_ctrl <= "011"; WAIT FOR 10 ns;   -- XOR
        ASSERT result = x"0FF00FF0" REPORT "XOR FAILED" SEVERITY error;

        src_a <= x"00000005"; src_b <= x"00000003";
        alu_ctrl <= "100"; WAIT FOR 10 ns;   -- ADD
        ASSERT result = x"00000008" REPORT "ADD FAILED" SEVERITY error;

        alu_ctrl <= "101"; WAIT FOR 10 ns;   -- SUB
        ASSERT result = x"00000002" REPORT "SUB FAILED" SEVERITY error;

        src_a <= x"00000003"; src_b <= x"00000005";
        WAIT FOR 10 ns;                      -- negative result
        ASSERT result = x"FFFFFFFE" REPORT "SUB negative FAILED" SEVERITY error;

        src_a <= x"12345678"; src_b <= x"12345678";
        WAIT FOR 10 ns;                      -- equal operands -> zero flag (used by BEQ)
        ASSERT result = x"00000000" REPORT "SUB equal FAILED" SEVERITY error;
        ASSERT zero_flag = '1' REPORT "zero flag for equal operands FAILED" SEVERITY error;

        alu_ctrl <= "000"; WAIT FOR 10 ns;   -- unused code
        ASSERT result = x"00000000" REPORT "default code FAILED" SEVERITY error;
        ASSERT zero_flag = '1' REPORT "zero flag for result 0 FAILED" SEVERITY error;

        REPORT "alu_tb finished" SEVERITY note;
        WAIT;
    END PROCESS;
END ARCHITECTURE;
