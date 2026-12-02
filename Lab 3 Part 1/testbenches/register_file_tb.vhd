LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY register_file_tb IS
END ENTITY;

ARCHITECTURE tb OF register_file_tb IS
    SIGNAL clock    : STD_LOGIC := '0';
    SIGNAL rs1_addr, rs2_addr, rd_addr : STD_LOGIC_VECTOR(4 DOWNTO 0) := (OTHERS => '0');
    SIGNAL rd_data, rs1_data, rs2_data : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL rd_we    : STD_LOGIC := '0';
    SIGNAL done     : STD_LOGIC := '0';
BEGIN
    DUT : ENTITY work.register_file(behavioral)
        PORT MAP(clock => clock, rs1_addr => rs1_addr, rs2_addr => rs2_addr,
                 rd_addr => rd_addr, rd_data => rd_data,
                 rs1_data => rs1_data, rs2_data => rs2_data, rd_we => rd_we);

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
        -- write x5 and x6
        rd_we <= '1';
        rd_addr <= "00101"; rd_data <= x"AAAA5555";
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        rd_addr <= "00110"; rd_data <= x"12345678";
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        rd_we <= '0';

        -- two simultaneous reads
        rs1_addr <= "00101"; rs2_addr <= "00110"; WAIT FOR 1 ns;
        ASSERT rs1_data = x"AAAA5555" REPORT "read port 1 FAILED" SEVERITY error;
        ASSERT rs2_data = x"12345678" REPORT "read port 2 FAILED" SEVERITY error;

        -- write enable low: no write
        rd_addr <= "00101"; rd_data <= x"FFFFFFFF";
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        ASSERT rs1_data = x"AAAA5555" REPORT "write with rd_we=0 FAILED" SEVERITY error;

        -- x0 must stay zero
        rd_we <= '1'; rd_addr <= "00000"; rd_data <= x"DEADBEEF";
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        rs1_addr <= "00000"; WAIT FOR 1 ns;
        ASSERT rs1_data = x"00000000" REPORT "x0 write protection FAILED" SEVERITY error;

        -- write is synchronous (not visible before the clock edge)
        rd_addr <= "00111"; rd_data <= x"CAFEF00D"; rs2_addr <= "00111";
        WAIT FOR 1 ns;
        ASSERT rs2_data = x"00000000" REPORT "register written before clock edge" SEVERITY error;
        WAIT UNTIL rising_edge(clock); WAIT FOR 1 ns;
        ASSERT rs2_data = x"CAFEF00D" REPORT "synchronous write FAILED" SEVERITY error;

        REPORT "register_file_tb finished" SEVERITY note;
        done <= '1';
        WAIT;
    END PROCESS;
END ARCHITECTURE;
