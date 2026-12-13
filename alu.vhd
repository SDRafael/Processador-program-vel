
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    port (
        -- Entradas dos operandos
        a       : in  std_logic_vector(15 downto 0);
        b       : in  std_logic_vector(15 downto 0);

        -- Seleção da operação
        alu_sel : in  std_logic_vector(1 downto 0);

        -- Saídas
        result  : out std_logic_vector(15 downto 0);
        zero    : out std_logic
    );
end entity alu;


architecture rtl of alu is

    signal result_internal : std_logic_vector(15 downto 0);

begin

    -- Unidade lógica e aritmética combinacional
    process(a, b, alu_sel)
    begin

        -- Valor padrão
        result_internal <= (others => '0');

        case alu_sel is

            -- PASS A: encaminha o primeiro operando
            when "00" =>
                result_internal <= a;

            -- ADD: soma os operandos
            when "01" =>
                result_internal <= std_logic_vector(
                    unsigned(a) + unsigned(b)
                );

            -- SUB: subtrai o segundo operando do primeiro
            when "10" =>
                result_internal <= std_logic_vector(
                    unsigned(a) - unsigned(b)
                );

            -- Operação reservada
            when others =>
                result_internal <= (others => '0');

        end case;

    end process;

    -- Disponibiliza o resultado
    result <= result_internal;

    -- Indica se o resultado é zero
    zero <= '1' when result_internal = x"0000" else '0';

end architecture rtl;
