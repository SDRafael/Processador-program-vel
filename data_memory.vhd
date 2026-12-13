
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_memory is
    port (
        clk      : in  std_logic;

        -- Endereço da memória
        addr     : in  std_logic_vector(7 downto 0);

        -- Dados
        data_in  : in  std_logic_vector(15 downto 0);
        data_out : out std_logic_vector(15 downto 0);

        -- Controles
        wr_en    : in  std_logic;
        rd_en    : in  std_logic
    );
end entity data_memory;


architecture rtl of data_memory is

    -- Memória de 256 posições com 16 bits cada
    type memory_array is array (0 to 255) of
        std_logic_vector(15 downto 0);

    signal ram : memory_array;

    -- Registrador da saída de leitura
    signal data_out_reg : std_logic_vector(15 downto 0);

begin

    process(clk)
    begin
        if rising_edge(clk) then

            -- Escrita na memória
            if wr_en = '1' then

                ram(to_integer(unsigned(addr))) <= data_in;

            -- Leitura da memória
            elsif rd_en = '1' then

                data_out_reg <=
                    ram(to_integer(unsigned(addr)));

            end if;

        end if;
    end process;

    -- Saída da memória
    data_out <= data_out_reg;

end architecture rtl;
