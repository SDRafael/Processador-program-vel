
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity program_counter is
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        enable   : in  std_logic;
        pc_next  : in  std_logic_vector(15 downto 0);
        pc_value : out std_logic_vector(15 downto 0)
    );
end entity program_counter;


architecture rtl of program_counter is

    signal pc_reg : unsigned(15 downto 0);

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                pc_reg <= (others => '0');

            elsif enable = '1' then
                pc_reg <= unsigned(pc_next);

            end if;

        end if;
    end process;

    pc_value <= std_logic_vector(pc_reg);

end architecture rtl;
