------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : data_memory.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : 1 KB data memory with 32-bit read/write interface.
--                Supports synchronous writes and asynchronous reads.
--                Little-endian byte order.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY data_mem IS
    PORT (
        address    : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        write_data : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        data       : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        write_en   : IN STD_LOGIC;
        clock      : IN STD_LOGIC
    );
END ENTITY;

ARCHITECTURE rtl OF data_mem IS

    TYPE memory_data IS ARRAY (0 TO 1023) OF STD_LOGIC_VECTOR(7 DOWNTO 0);
    SIGNAL RAM : memory_data := (
        -- Test values (little-endian)
        4 => x"78", 5 => x"56", 6 => x"34", 7 => x"12",     -- Address 4: 0x12345678
        8 => x"EF", 9 => x"BE", 10 => x"AD", 11 => x"DE",   -- Address 8: 0xDEADBEEF
        12 => x"11", 13 => x"11", 14 => x"11", 15 => x"11", -- Address 12: 0x11111111
        OTHERS => (OTHERS => '0')
    );

    -- Word-aligned byte address (0, 4, ..., 1020). Dropping address(1 DOWNTO 0)
    -- also guarantees that addr_int + 3 never runs past the end of the array
    -- (an ALU result such as an ADD can be any 32-bit value and is also
    -- presented to this memory in the single-cycle CPU).
    SIGNAL addr_int : INTEGER RANGE 0 TO 1020 := 0;

BEGIN

    -- Convert 32-bit address to a word-aligned integer byte address
    addr_int <= to_integer(unsigned(address(9 DOWNTO 2))) * 4;

    -- Synchronous write (little-endian: least significant byte at lowest address)
    PROCESS (clock)
    BEGIN
        IF rising_edge(clock) THEN
            IF write_en = '1' THEN
                RAM(addr_int)     <= write_data(7 DOWNTO 0);
                RAM(addr_int + 1) <= write_data(15 DOWNTO 8);
                RAM(addr_int + 2) <= write_data(23 DOWNTO 16);
                RAM(addr_int + 3) <= write_data(31 DOWNTO 24);
            END IF;
        END IF;
    END PROCESS;

    -- Combinational read: four bytes form one little-endian 32-bit word
    data <= RAM(addr_int + 3) &
            RAM(addr_int + 2) &
            RAM(addr_int + 1) &
            RAM(addr_int);

END ARCHITECTURE rtl;
