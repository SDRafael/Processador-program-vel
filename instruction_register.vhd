
library ieee;
use ieee.std_logic_1164.all;

entity instruction_register is
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        enable      : in  std_logic;
        instruction_in  : in  std_logic_vector(15 downto 0);
        instruction_out : out std_logic_vector(15 downto 0)
    );
end entity instruction_register;

architecture rtl of instruction_register is

    signal instruction_reg : std_logic_vector(15 downto 0);

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                instruction_reg <= (others => '0');

            elsif enable = '1' then
                instruction_reg <= instruction_in;

            end if;

        end if;
    end process;

    instruction_out <= instruction_reg;

end architecture rtl;
