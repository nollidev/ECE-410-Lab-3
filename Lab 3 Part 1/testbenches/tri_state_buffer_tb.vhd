LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY tri_state_buffer_tb IS
END ENTITY;

ARCHITECTURE tb OF tri_state_buffer_tb IS
    SIGNAL output_en     : STD_LOGIC := '0';
    SIGNAL buffer_input  : STD_LOGIC_VECTOR(31 DOWNTO 0) := x"A5A5A5A5";
    SIGNAL buffer_output : STD_LOGIC_VECTOR(31 DOWNTO 0);
BEGIN
    DUT : ENTITY work.tri_state_buffer(behavioral)
        PORT MAP(output_en => output_en, buffer_input => buffer_input,
                 buffer_output => buffer_output);

    stim : PROCESS
    BEGIN
        output_en <= '0'; WAIT FOR 10 ns;
        ASSERT buffer_output = "ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ"
            REPORT "output should be high-impedance when disabled" SEVERITY error;

        output_en <= '1'; WAIT FOR 10 ns;
        ASSERT buffer_output = x"A5A5A5A5" REPORT "enabled pass-through FAILED" SEVERITY error;

        buffer_input <= x"0000FFFF"; WAIT FOR 10 ns;
        ASSERT buffer_output = x"0000FFFF" REPORT "input change FAILED" SEVERITY error;

        output_en <= '0'; WAIT FOR 10 ns;
        ASSERT buffer_output = "ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ"
            REPORT "re-disable FAILED" SEVERITY error;

        REPORT "tri_state_buffer_tb finished" SEVERITY note;
        WAIT;
    END PROCESS;
END ARCHITECTURE;
