LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY adder_32_tb IS
END ENTITY;

ARCHITECTURE tb OF adder_32_tb IS
    SIGNAL op_a, op_b, sum : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
BEGIN
    DUT : ENTITY work.adder_32(behavioral)
        PORT MAP(op_a => op_a, op_b => op_b, sum => sum);

    stim : PROCESS
    BEGIN
        op_a <= x"00000000"; op_b <= x"00000004"; WAIT FOR 10 ns;
        ASSERT sum = x"00000004" REPORT "0 + 4 FAILED" SEVERITY error;

        op_a <= x"00000010"; op_b <= x"00000004"; WAIT FOR 10 ns;
        ASSERT sum = x"00000014" REPORT "0x10 + 4 FAILED" SEVERITY error;

        op_a <= x"00000014"; op_b <= x"FFFFFFFC"; WAIT FOR 10 ns;   -- 0x14 + (-4) (backward branch)
        ASSERT sum = x"00000010" REPORT "0x14 + (-4) FAILED" SEVERITY error;

        op_a <= x"FFFFFFFF"; op_b <= x"00000001"; WAIT FOR 10 ns;   -- wrap-around
        ASSERT sum = x"00000000" REPORT "overflow wrap FAILED" SEVERITY error;

        op_a <= x"12345678"; op_b <= x"11111111"; WAIT FOR 10 ns;
        ASSERT sum = x"23456789" REPORT "large add FAILED" SEVERITY error;

        REPORT "adder_32_tb finished" SEVERITY note;
        WAIT;
    END PROCESS;
END ARCHITECTURE;
