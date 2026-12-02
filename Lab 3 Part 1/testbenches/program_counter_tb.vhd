LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY program_counter_tb IS
END ENTITY;

ARCHITECTURE tb OF program_counter_tb IS
    SIGNAL clock   : STD_LOGIC := '0';
    SIGNAL pc_next : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL pc_out  : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL done    : STD_LOGIC := '0';
BEGIN
    DUT : ENTITY work.program_counter(behavioral)
        PORT MAP(clock => clock, pc_next => pc_next, pc_out => pc_out);

    clk : PROCESS
    BEGIN
        WHILE done = '0' LOOP
            clock <= '0'; WAIT FOR 5 ns;
            clock <= '1'; WAIT FOR 5 ns;
        END LOOP;
        WAIT;
    END PROCESS;

    stim : PROCESS
    BEGIN
        WAIT FOR 1 ns;
        ASSERT pc_out = x"00000000" REPORT "initial PC FAILED" SEVERITY error;

        pc_next <= x"00000004";
        WAIT FOR 1 ns;                       -- before the first rising edge (t = 5 ns)
        ASSERT pc_out = x"00000000" REPORT "PC must not change before the clock edge" SEVERITY error;
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        ASSERT pc_out = x"00000004" REPORT "PC update 1 FAILED" SEVERITY error;

        pc_next <= x"00000020";
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        ASSERT pc_out = x"00000020" REPORT "PC update 2 FAILED" SEVERITY error;

        pc_next <= x"00000010";
        WAIT FOR 2 ns;                       -- mid-cycle change must not propagate
        ASSERT pc_out = x"00000020" REPORT "PC changed without a clock edge" SEVERITY error;
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        ASSERT pc_out = x"00000010" REPORT "PC update 3 FAILED" SEVERITY error;

        REPORT "program_counter_tb finished" SEVERITY note;
        done <= '1';
        WAIT;
    END PROCESS;
END ARCHITECTURE;
