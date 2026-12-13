
library ieee;
use ieee.std_logic_1164.all;

entity tb_instruction_memory is
end entity;

architecture sim of tb_instruction_memory is

    signal address     : std_logic_vector(7 downto 0);
    signal instruction : std_logic_vector(15 downto 0);

begin

    uut: entity work.instruction_memory
        port map (
            address     => address,
            instruction => instruction
        );

    process
    begin
        address <= x"00";
        wait for 20 ns;

        address <= x"01";
        wait for 20 ns;

        address <= x"02";
        wait for 20 ns;

        address <= x"03";
        wait for 20 ns;

        address <= x"04";
        wait for 20 ns;

        address <= x"05";
        wait for 20 ns;

        address <= x"06";
        wait for 20 ns;

        wait;
    end process;

end architecture;
