library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity instruction_memory is
    port (
        address     : in  std_logic_vector(7 downto 0);
        instruction : out std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of instruction_memory is

    type rom_type is array (0 to 255) of
        std_logic_vector(15 downto 0);

    constant ROM : rom_type := (
    0  => x"300C", -- MOV R0, #12
    1  => x"3104", -- MOV R1, #4
    2  => x"2201", -- ADD R2, R0, R1
    3  => x"330A", -- MOV R3, #10
    4  => x"4421", -- SUB R4, R2, R1
    5  => x"1200", -- STORE M[0], R2
    6  => x"0500", -- LOAD R5, M[0]
    7  => x"4652", -- SUB R6, R5, R2
    8  => x"5602", -- JMPZ R6, +2
    9  => x"3701", -- MOV R7, #1
    10 => x"3702", -- MOV R7, #2
    11 => x"3703", -- MOV R7, #3
    others => x"F000"
);

begin

    instruction <= ROM(to_integer(unsigned(address)));

end architecture;