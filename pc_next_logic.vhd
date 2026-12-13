
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pc_next_logic is
    port (
        pc_value       : in  std_logic_vector(15 downto 0);
        branch_offset  : in  std_logic_vector(7 downto 0);

        pc_inc_enable  : in  std_logic;
        branch_enable  : in  std_logic;

        pc_next        : out std_logic_vector(15 downto 0);
        pc_enable      : out std_logic
    );
end entity pc_next_logic;

architecture rtl of pc_next_logic is
begin

    process(pc_value, branch_offset,
            pc_inc_enable, branch_enable)
    begin

        -- Valores padrão
        pc_next   <= pc_value;
        pc_enable <= '0';

        -- Desvio tem prioridade sobre incremento normal
        if branch_enable = '1' then

            pc_next <= std_logic_vector(
                signed(pc_value) +
                resize(signed(branch_offset), 16)
            );

            pc_enable <= '1';

        elsif pc_inc_enable = '1' then

            pc_next <= std_logic_vector(
                unsigned(pc_value) + 1
            );

            pc_enable <= '1';

        end if;

    end process;

end architecture rtl;
