
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity instruction_memory_test is
    port (
        address     : in  std_logic_vector(7 downto 0);
        instruction : out std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of instruction_memory_test is
    type rom_type is array (0 to 255) of
        std_logic_vector(15 downto 0);

    constant ROM : rom_type := (
        0 => x"300C",
        1 => x"3104",
        2 => x"2201",
        3 => x"330A",
        4 => x"4421",
        5 => x"5405",
        others => x"0000"
    );
begin
    instruction <= ROM(to_integer(unsigned(address)));
end architecture;
