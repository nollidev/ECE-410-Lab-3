------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : combined_memory_rv32i_test.vhdl
-- Description : Test program for ADDI, BLT, JALR, and HALT.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY combined_mem_rv32i IS
    PORT (
        clock      : IN STD_LOGIC;
        write_en   : IN STD_LOGIC;
        address    : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        write_data : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        data       : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
END ENTITY;

ARCHITECTURE rtl OF combined_mem_rv32i IS
    TYPE memory_data IS ARRAY (0 TO 1023) OF STD_LOGIC_VECTOR(7 DOWNTO 0);

    SIGNAL RAM : memory_data := (
        -- Program
        0  => x"93", 1  => x"00", 2  => x"30", 3  => x"00", -- addi x1, x0, 3
        4  => x"13", 5  => x"01", 6  => x"70", 7  => x"00", -- addi x2, x0, 7
        8  => x"63", 9  => x"C4", 10 => x"20", 11 => x"00", -- blt x1, x2, 8
        12 => x"93", 13 => x"01", 14 => x"30", 15 => x"06", -- addi x3, x0, 99 (skipped)
        16 => x"13", 17 => x"02", 18 => x"80", 19 => x"02", -- addi x4, x0, 40
        20 => x"E7", 21 => x"02", 22 => x"02", 23 => x"00", -- jalr x5, 0(x4)
        24 => x"13", 25 => x"03", 26 => x"30", 27 => x"06", -- addi x6, x0, 99 (skipped)
        28 => x"13", 29 => x"03", 30 => x"20", 31 => x"06", -- addi x6, x0, 98 (skipped)
        32 => x"93", 33 => x"03", 34 => x"30", 35 => x"06", -- addi x7, x0, 99 (skipped)
        36 => x"93", 37 => x"03", 38 => x"20", 39 => x"06", -- addi x7, x0, 98 (skipped)
        40 => x"93", 41 => x"03", 42 => x"A0", 43 => x"02", -- addi x7, x0, 42
        44 => x"00", 45 => x"00", 46 => x"00", 47 => x"00", -- halt
        OTHERS => (OTHERS => '0')
    );
    SIGNAL addr_int : INTEGER := 0;
BEGIN
    addr_int <= to_integer(unsigned(address(9 DOWNTO 0)));

    PROCESS (clock)
    BEGIN
        IF rising_edge(clock) AND write_en = '1' THEN
            RAM(addr_int)     <= write_data(7 DOWNTO 0);
            RAM(addr_int + 1) <= write_data(15 DOWNTO 8);
            RAM(addr_int + 2) <= write_data(23 DOWNTO 16);
            RAM(addr_int + 3) <= write_data(31 DOWNTO 24);
        END IF;
    END PROCESS;

    data <= RAM(addr_int + 3) &
            RAM(addr_int + 2) &
            RAM(addr_int + 1) &
            RAM(addr_int);
END ARCHITECTURE rtl;
