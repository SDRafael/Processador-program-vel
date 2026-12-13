
library ieee;
use ieee.std_logic_1164.all;

entity tb_processor is
end entity tb_processor;

architecture simulation of tb_processor is

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';

    signal pc_debug          : std_logic_vector(15 downto 0);
    signal instruction_debug : std_logic_vector(15 downto 0);
    signal alu_result_debug  : std_logic_vector(15 downto 0);
    signal operand_a_debug   : std_logic_vector(15 downto 0);
    signal operand_b_debug   : std_logic_vector(15 downto 0);
    signal memory_data_debug : std_logic_vector(15 downto 0);
    signal zero_debug        : std_logic;

begin

    -- Clock com periodo de 10 ns
    clk <= not clk after 5 ns;

    -- Instancia do processador
    DUT: entity work.processor(structural)
        port map (
            clk                => clk,
            reset              => reset,

            pc_debug           => pc_debug,
            instruction_debug  => instruction_debug,
            alu_result_debug   => alu_result_debug,
            operand_a_debug    => operand_a_debug,
            operand_b_debug    => operand_b_debug,
            memory_data_debug  => memory_data_debug,
            zero_debug         => zero_debug
        );

    -- Reset inicial
    process
    begin
        reset <= '1';

        wait for 20 ns;

        reset <= '0';

        wait;
    end process;

end architecture simulation;
