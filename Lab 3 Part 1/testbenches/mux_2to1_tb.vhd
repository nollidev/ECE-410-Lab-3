LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY mux_2to1_tb IS
END ENTITY;

ARCHITECTURE tb OF mux_2to1_tb IS
    SIGNAL in0, in1, out_y : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL sel             : STD_LOGIC := '0';
BEGIN
    DUT : ENTITY work.mux_2to1(behavioral)
        PORT MAP(in0 => in0, in1 => in1, out_y => out_y, sel => sel);

    stim : PROCESS
    BEGIN
        in0 <= x"AAAAAAAA"; in1 <= x"55555555";
        sel <= '0'; WAIT FOR 10 ns;
        ASSERT out_y = x"AAAAAAAA" REPORT "sel=0 FAILED" SEVERITY error;
        sel <= '1'; WAIT FOR 10 ns;
        ASSERT out_y = x"55555555" REPORT "sel=1 FAILED" SEVERITY error;
        in1 <= x"DEADBEEF"; WAIT FOR 10 ns;
        ASSERT out_y = x"DEADBEEF" REPORT "input change FAILED" SEVERITY error;

        REPORT "mux_2to1_tb finished" SEVERITY note;
        WAIT;
    END PROCESS;
END ARCHITECTURE;
