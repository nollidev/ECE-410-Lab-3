------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : combined_memory.vhdl
-- Description : Combined instruction/data memory preloaded with fibonacci.asm.
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY combined_mem IS
    PORT (
        clock      : IN STD_LOGIC;
        write_en   : IN STD_LOGIC;
        address    : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        write_data : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        data       : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
END ENTITY;

ARCHITECTURE rtl OF combined_mem IS
    TYPE memory_data IS ARRAY (0 TO 1023) OF STD_LOGIC_VECTOR(7 DOWNTO 0);

    SIGNAL RAM : memory_data := (
        -- start 
        0  => x"13", 1  => x"01", 2  => x"00", 3  => x"40", -- addi sp, x0, 1024
        4  => x"13", 5  => x"05", 6  => x"A0", 7  => x"00", -- addi a0, x0, 10
        8  => x"E7", 9  => x"00", 10 => x"00", 11 => x"01", -- jalr ra, 16(x0)
        -- halt at address 12
        12 => x"00", 13 => x"00", 14 => x"00", 15 => x"00", -- halt 

        -- fib at address 16
        16 => x"93", 17 => x"02", 18 => x"20", 19 => x"00", -- addi t0, x0, 2
        20 => x"63", 21 => x"4E", 22 => x"55", 23 => x"02", -- blt a0, t0, 80(x0) 

        24 => x"13", 25 => x"01", 26 => x"01", 27 => x"FF", -- addi sp, sp, -16
        28 => x"23", 29 => x"26", 30 => x"11", 31 => x"00", -- sw ra, 12(sp)
        32 => x"23", 33 => x"24", 34 => x"81", 35 => x"00", -- sw s0, 8(sp)
        36 => x"13", 37 => x"04", 38 => x"05", 39 => x"00", -- addi s0, a0, 0       -- s0 = n

        40 => x"13", 41 => x"05", 42 => x"F4", 43 => x"FF", -- addi a0, s0, -1
        44 => x"E7", 45 => x"00", 46 => x"00", 47 => x"01", -- jalr ra, 16(x0)      -- fib(n-1)
        48 => x"23", 49 => x"22", 50 => x"A1", 51 => x"00", -- sw a0, 4(sp)

        52 => x"13", 53 => x"05", 54 => x"E4", 55 => x"FF", -- addi a0, s0, -2
        56 => x"E7", 57 => x"00", 58 => x"00", 59 => x"01", -- jalr ra, 16(x0)      -- fib(n-2)
        60 => x"83", 61 => x"22", 62 => x"41", 63 => x"00", -- lw t0, 4(sp)
        64 => x"33", 65 => x"05", 66 => x"55", 67 => x"00", -- add a0, a0, t0

        68 => x"03", 69 => x"24", 70 => x"81", 71 => x"00", -- lw s0, 8(sp)
        72 => x"83", 73 => x"20", 74 => x"C1", 75 => x"00", -- lw ra, 12(sp)
        76 => x"13", 77 => x"01", 78 => x"01", 79 => x"01", -- addi sp, sp, 16

        -- done at address 80
        80 => x"67", 81 => x"80", 82 => x"00", 83 => x"00", -- done: jalr x0, 0(ra)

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
