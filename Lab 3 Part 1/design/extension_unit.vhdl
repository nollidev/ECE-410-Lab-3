------------------------------------------------------------------------
-- University  : University of Alberta
-- Course      : ECE 410
-- Project     : Lab 3
-- File        : extension_unit.vhdl
-- Description : Immediate extender. Builds the 32-bit immediate from
--               instruction bits [31:7] according to the format selected
--               by 'ctrl' (imm_sel).
--
--   ctrl  format   immediate
--   010   I-type   instr[31:20]                         (sign-extended)
--   011   U-type   instr[31:12] & 12 zeros
--   100   S-type   instr[31:25] & instr[11:7]           (sign-extended)
--   101   B-type   instr[31],instr[7],instr[30:25],instr[11:8],0
--   110   J-type   instr[31],instr[19:12],instr[20],instr[30:21],0
--   other         all zeros
------------------------------------------------------------------------

LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;

ENTITY extension_unit IS
    PORT (
        din  : IN  STD_LOGIC_VECTOR(31 DOWNTO 7);
        ctrl : IN  STD_LOGIC_VECTOR(2 DOWNTO 0);
        dout : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
    );
END ENTITY;

ARCHITECTURE behavioral OF extension_unit IS
    -- runs of the sign bit (instr[31]) of different lengths
    SIGNAL sext20 : STD_LOGIC_VECTOR(19 DOWNTO 0);
    SIGNAL sext19 : STD_LOGIC_VECTOR(18 DOWNTO 0);
    SIGNAL sext11 : STD_LOGIC_VECTOR(10 DOWNTO 0);
BEGIN
    sext20 <= (OTHERS => din(31));
    sext19 <= (OTHERS => din(31));
    sext11 <= (OTHERS => din(31));

    WITH ctrl SELECT
        dout <=
        -- I-type: 20 + 12 = 32 bits
        sext20 & din(31 DOWNTO 20)                                   WHEN "010",
        -- U-type: 20 + 12 = 32 bits
        din(31 DOWNTO 12) & x"000"                                   WHEN "011",
        -- S-type: 20 + 7 + 5 = 32 bits
        sext20 & din(31 DOWNTO 25) & din(11 DOWNTO 7)                WHEN "100",
        -- B-type: 19 + 1 + 1 + 6 + 4 + 1 = 32 bits
        sext19 & din(31) & din(7) & din(30 DOWNTO 25) &
            din(11 DOWNTO 8) & '0'                                   WHEN "101",
        -- J-type: 11 + 1 + 8 + 1 + 10 + 1 = 32 bits
        sext11 & din(31) & din(19 DOWNTO 12) & din(20) &
            din(30 DOWNTO 21) & '0'                                  WHEN "110",
        (OTHERS => '0')                                              WHEN OTHERS;

END behavioral;
