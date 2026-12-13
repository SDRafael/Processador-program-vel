
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity datapath is
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;

        -- Enderecos do banco de registradores
        rf_rp_addr  : in  std_logic_vector(3 downto 0);
        rf_rq_addr  : in  std_logic_vector(3 downto 0);
        rf_w_addr   : in  std_logic_vector(3 downto 0);

        -- Controle do banco de registradores
        rf_wr_en    : in  std_logic;

        -- Controle da ULA
        alu_sel     : in  std_logic_vector(1 downto 0);

        -- Selecao do dado de escrita no banco
        wb_sel      : in  std_logic_vector(1 downto 0);

        -- Valor imediato de 16 bits
        imm_value   : in  std_logic_vector(15 downto 0);

        -- Memoria de dados
        dm_addr     : in  std_logic_vector(7 downto 0);
        dm_rd_en    : in  std_logic;
        dm_wr_en    : in  std_logic;

        -- Sinais de saida e depuracao
        zero        : out std_logic;
        alu_result  : out std_logic_vector(15 downto 0);
        memory_data : out std_logic_vector(15 downto 0);
        operand_a   : out std_logic_vector(15 downto 0);
        operand_b   : out std_logic_vector(15 downto 0)
    );
end entity datapath;


architecture structural of datapath is

    -- Dados lidos do banco de registradores
    signal rp_data_internal : std_logic_vector(15 downto 0);
    signal rq_data_internal : std_logic_vector(15 downto 0);

    -- Resultado da ULA
    signal alu_result_internal : std_logic_vector(15 downto 0);

    -- Saida da memoria
    signal dm_data_out_internal : std_logic_vector(15 downto 0);

    -- Dado selecionado para escrita no banco
    signal rf_w_data_internal : std_logic_vector(15 downto 0);

    -- Indicacao de zero da ULA
    signal zero_internal : std_logic;

begin

    --------------------------------------------------
    -- 1. BANCO DE REGISTRADORES
    --------------------------------------------------

    RF: entity work.register_file(rtl)
        port map (
            clk     => clk,
            reset   => reset,

            rp_addr => rf_rp_addr,
            rp_data => rp_data_internal,

            rq_addr => rf_rq_addr,
            rq_data => rq_data_internal,

            w_addr  => rf_w_addr,
            w_data  => rf_w_data_internal,
            w_wr    => rf_wr_en
        );


    --------------------------------------------------
    -- 2. UNIDADE LOGICA E ARITMETICA
    --------------------------------------------------

    ALU: entity work.alu(rtl)
        port map (
            a       => rp_data_internal,
            b       => rq_data_internal,
            alu_sel => alu_sel,

            result  => alu_result_internal,
            zero    => zero_internal
        );


    --------------------------------------------------
    -- 3. MEMORIA DE DADOS
    --------------------------------------------------

    DM: entity work.data_memory(rtl)
        port map (
            clk      => clk,

            addr     => dm_addr,

            data_in  => rp_data_internal,
            data_out => dm_data_out_internal,

            wr_en    => dm_wr_en,
            rd_en    => dm_rd_en
        );


    --------------------------------------------------
    -- 4. MULTIPLEXADOR DE ESCRITA
    --------------------------------------------------

    process(
        wb_sel,
        alu_result_internal,
        dm_data_out_internal,
        imm_value
    )
    begin

        -- Valor padrao
        rf_w_data_internal <= (others => '0');

        case wb_sel is

            -- Resultado da ULA
            when "00" =>
                rf_w_data_internal <= alu_result_internal;

            -- Dado lido da memoria
            when "01" =>
                rf_w_data_internal <= dm_data_out_internal;

            -- Valor imediato
            when "10" =>
                rf_w_data_internal <= imm_value;

            -- Reservado
            when others =>
                rf_w_data_internal <= (others => '0');

        end case;

    end process;


    --------------------------------------------------
    -- 5. SAIDAS DE DEPURACAO
    --------------------------------------------------

    zero        <= zero_internal;
    alu_result  <= alu_result_internal;
    memory_data <= dm_data_out_internal;

    operand_a   <= rp_data_internal;
    operand_b   <= rq_data_internal;

end architecture structural;
