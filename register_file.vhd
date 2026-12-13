
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity register_file is
    port (
        clk     : in  std_logic;
        reset   : in  std_logic;

        -- Primeira porta de leitura
        rp_addr : in  std_logic_vector(3 downto 0);
        rp_data : out std_logic_vector(15 downto 0);

        -- Segunda porta de leitura
        rq_addr : in  std_logic_vector(3 downto 0);
        rq_data : out std_logic_vector(15 downto 0);

        -- Porta de escrita
        w_addr  : in  std_logic_vector(3 downto 0);
        w_data  : in  std_logic_vector(15 downto 0);
        w_wr    : in  std_logic
    );
end entity register_file;

architecture rtl of register_file is

    type register_array is array (0 to 15) of
        std_logic_vector(15 downto 0);

    signal registers : register_array;

begin

    -- Leitura combinacional
    rp_data <= registers(to_integer(unsigned(rp_addr)));
    rq_data <= registers(to_integer(unsigned(rq_addr)));

    -- Escrita sincronizada pelo clock
    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then

                for i in 0 to 15 loop
                    registers(i) <= (others => '0');
                end loop;

            elsif w_wr = '1' then

                registers(to_integer(unsigned(w_addr)))
                    <= w_data;

            end if;

        end if;
    end process;

end architecture rtl;
