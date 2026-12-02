LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY data_memory_tb IS
END ENTITY;

ARCHITECTURE tb OF data_memory_tb IS
    SIGNAL clock      : STD_LOGIC := '0';
    SIGNAL address    : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL write_data : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL data       : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL write_en   : STD_LOGIC := '0';
    SIGNAL done       : STD_LOGIC := '0';
BEGIN
    DUT : ENTITY work.data_mem(rtl)
        PORT MAP(address => address, write_data => write_data, data => data,
                 write_en => write_en, clock => clock);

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
        -- initial contents (little-endian words)
        address <= x"00000004"; WAIT FOR 1 ns;
        ASSERT data = x"12345678" REPORT "read @4 FAILED"  SEVERITY error;
        address <= x"00000008"; WAIT FOR 1 ns;
        ASSERT data = x"DEADBEEF" REPORT "read @8 FAILED"  SEVERITY error;
        address <= x"0000000C"; WAIT FOR 1 ns;
        ASSERT data = x"11111111" REPORT "read @12 FAILED" SEVERITY error;

        -- write disabled: memory must not change
        address <= x"00000010"; write_data <= x"CAFEBABE"; write_en <= '0';
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        ASSERT data = x"00000000" REPORT "write with write_en=0 FAILED" SEVERITY error;

        -- write enabled: value appears only after the clock edge
        write_en <= '1';
        WAIT FOR 1 ns;
        ASSERT data = x"00000000" REPORT "write happened before clock edge" SEVERITY error;
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        ASSERT data = x"CAFEBABE" REPORT "synchronous write FAILED" SEVERITY error;
        write_en <= '0';

        -- neighbouring words untouched
        address <= x"0000000C"; WAIT FOR 1 ns;
        ASSERT data = x"11111111" REPORT "neighbour word corrupted" SEVERITY error;

        -- store word at 0x14 (what SW does) and read back
        address <= x"00000014"; write_data <= x"12345678"; write_en <= '1';
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        write_en <= '0';
        ASSERT data = x"12345678" REPORT "SW/LW round trip FAILED" SEVERITY error;

        -- an arbitrary ALU result must never run off the end of the array
        address <= x"3456789A"; WAIT FOR 1 ns;
        address <= x"FFFFFFFF"; WAIT FOR 1 ns;

        REPORT "data_memory_tb finished" SEVERITY note;
        done <= '1';
        WAIT;
    END PROCESS;
END ARCHITECTURE;
