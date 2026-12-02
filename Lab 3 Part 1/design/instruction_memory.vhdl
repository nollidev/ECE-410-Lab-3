------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : instruction_memory.vhdl
-- Authors     : Antonio Alejandro Andara Lara
-- Date        : 23-Oct-2025
------------------------------------------------------------------------
-- Description  : 1 KB instruction memory (ROM) storing a simple RISC-V program.
--                Provides 32-bit instruction fetch based on byte address.
--
--  Test program (exercises LW, SW, ADD and BEQ taken / not taken / backward)
--  Initial data RAM: [4]=0x12345678  [8]=0xDEADBEEF  [12]=0x11111111, x10 = 0
--
--  addr  machine code   assembly              result
--  0x00  0x00452583     lw  x11, 4(x10)       x11 = 0x12345678
--  0x04  0x00B52423     sw  x11, 8(x10)       mem[8] = 0x12345678
--  0x08  0x00C02603     lw  x12, 12(x0)       x12 = 0x11111111
--  0x0C  0x00B606B3     add x13, x12, x11     x13 = 0x23456789
--  0x10  0x00802703     lw  x14, 8(x0)        x14 = 0x12345678 (reads back the SW)
--  0x14  0x00B70463     beq x14, x11, +8      equal      -> TAKEN, PC = 0x1C
--  0x18  0x00C607B3     add x15, x12, x12     (skipped, x15 must stay 0)
--  0x1C  0x00B60463     beq x12, x11, +8      not equal  -> NOT taken, PC = 0x20
--  0x20  0x00C68833     add x16, x13, x12     x16 = 0x3456789A
--  0x24  0xFE000EE3     beq x0, x0, -4        always taken, backward -> PC = 0x20
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.NUMERIC_STD.ALL;

ENTITY instr_mem IS
    PORT (
        address : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
        data    : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
END ENTITY;

ARCHITECTURE rtl OF instr_mem IS

    -- Byte-addressable ROM
    TYPE memory_data IS ARRAY (0 TO 1023) OF STD_LOGIC_VECTOR(7 DOWNTO 0);
    CONSTANT ROM : memory_data := (
        -- Program (little-endian)
        0  => x"83", 1  => x"25", 2  => x"45", 3  => x"00",  -- lw  x11, 4(x10)
        4  => x"23", 5  => x"24", 6  => x"B5", 7  => x"00",  -- sw  x11, 8(x10)
        8  => x"03", 9  => x"26", 10 => x"C0", 11 => x"00",  -- lw  x12, 12(x0)
        12 => x"B3", 13 => x"06", 14 => x"B6", 15 => x"00",  -- add x13, x12, x11
        16 => x"03", 17 => x"27", 18 => x"80", 19 => x"00",  -- lw  x14, 8(x0)
        20 => x"63", 21 => x"04", 22 => x"B7", 23 => x"00",  -- beq x14, x11, +8  (taken)
        24 => x"B3", 25 => x"07", 26 => x"C6", 27 => x"00",  -- add x15, x12, x12 (skipped)
        28 => x"63", 29 => x"04", 30 => x"B6", 31 => x"00",  -- beq x12, x11, +8  (not taken)
        32 => x"33", 33 => x"88", 34 => x"C6", 35 => x"00",  -- add x16, x13, x12
        36 => x"E3", 37 => x"0E", 38 => x"00", 39 => x"FE",  -- beq x0, x0, -4    (backward)

        OTHERS => (OTHERS => '0')
    );

    SIGNAL addr_int : INTEGER RANGE 0 TO 1020 := 0;

BEGIN
    -- word-aligned byte address; fits 1 KB of ROM and keeps addr_int + 3 in range
    addr_int <= to_integer(unsigned(address(9 DOWNTO 2))) * 4;

    -- read 4 consecutive bytes to form one 32-bit word
    data <= ROM(addr_int + 3) &
            ROM(addr_int + 2) &
            ROM(addr_int + 1) &
            ROM(addr_int);

END ARCHITECTURE rtl;
