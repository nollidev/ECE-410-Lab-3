LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY instruction_memory_tb IS
END ENTITY;

ARCHITECTURE tb OF instruction_memory_tb IS
    SIGNAL address : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    SIGNAL data    : STD_LOGIC_VECTOR(31 DOWNTO 0);

    TYPE word_array IS ARRAY (0 TO 9) OF STD_LOGIC_VECTOR(31 DOWNTO 0);
    CONSTANT program : word_array := (
        x"00452583",  -- 0x00 lw  x11, 4(x10)
        x"00B52423",  -- 0x04 sw  x11, 8(x10)
        x"00C02603",  -- 0x08 lw  x12, 12(x0)
        x"00B606B3",  -- 0x0C add x13, x12, x11
        x"00802703",  -- 0x10 lw  x14, 8(x0)
        x"00B70463",  -- 0x14 beq x14, x11, +8
        x"00C607B3",  -- 0x18 add x15, x12, x12
        x"00B60463",  -- 0x1C beq x12, x11, +8
        x"00C68833",  -- 0x20 add x16, x13, x12
        x"FE000EE3"   -- 0x24 beq x0, x0, -4
    );
BEGIN
    DUT : ENTITY work.instr_mem(rtl)
        PORT MAP(address => address, data => data);

    stim : PROCESS
    BEGIN
        FOR i IN program'RANGE LOOP
            address <= STD_LOGIC_VECTOR(to_unsigned(i * 4, 32));
            WAIT FOR 5 ns;
            ASSERT data = program(i)
                REPORT "instruction " & INTEGER'IMAGE(i) & " FAILED" SEVERITY error;
        END LOOP;

        address <= x"00000028"; WAIT FOR 5 ns;     -- unused location reads as 0
        ASSERT data = x"00000000" REPORT "unused ROM location FAILED" SEVERITY error;

        REPORT "instruction_memory_tb finished" SEVERITY note;
        WAIT;
    END PROCESS;
END ARCHITECTURE;
