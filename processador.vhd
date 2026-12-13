
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity processor is
    port (
        clk   : in std_logic;
        reset : in std_logic;

        -- Saidas de depuracao
        pc_debug           : out std_logic_vector(15 downto 0);
        instruction_debug  : out std_logic_vector(15 downto 0);
        alu_result_debug   : out std_logic_vector(15 downto 0);
        operand_a_debug    : out std_logic_vector(15 downto 0);
        operand_b_debug    : out std_logic_vector(15 downto 0);
        memory_data_debug  : out std_logic_vector(15 downto 0);
        zero_debug         : out std_logic
    );
end entity processor;


architecture structural of processor is

    --------------------------------------------------
    -- SINAIS DO PC E DA MEMORIA DE INSTRUCOES
    --------------------------------------------------

    signal pc_value       : std_logic_vector(15 downto 0);
    signal pc_next        : std_logic_vector(15 downto 0);
    signal pc_enable      : std_logic;

    signal rom_instruction : std_logic_vector(15 downto 0);


    --------------------------------------------------
    -- SINAIS DO REGISTRADOR DE INSTRUCAO
    --------------------------------------------------

    signal instruction_reg : std_logic_vector(15 downto 0);
    signal ir_enable       : std_logic;


    --------------------------------------------------
    -- SINAIS DA UNIDADE DE CONTROLE
    --------------------------------------------------

    signal rf_rp_addr : std_logic_vector(3 downto 0);
    signal rf_rq_addr : std_logic_vector(3 downto 0);
    signal rf_w_addr  : std_logic_vector(3 downto 0);

    signal alu_sel    : std_logic_vector(1 downto 0);
    signal wb_sel     : std_logic_vector(1 downto 0);
    signal imm_value  : std_logic_vector(15 downto 0);

    signal dm_addr    : std_logic_vector(7 downto 0);
    signal dm_rd_en   : std_logic;
    signal dm_wr_en   : std_logic;

    signal cu_rf_wr_en : std_logic;

    signal branch_taken  : std_logic;
    signal branch_offset : std_logic_vector(7 downto 0);


    --------------------------------------------------
    -- SINAIS DA FSM
    --------------------------------------------------

    signal pc_inc_enable         : std_logic;
    signal load_read_enable      : std_logic;
    signal load_writeback_enable : std_logic;
    signal store_enable          : std_logic;
    signal execute_enable        : std_logic;
    signal branch_enable         : std_logic;


    --------------------------------------------------
    -- SINAIS EFETIVOS DO DATAPATH
    --------------------------------------------------

    signal rf_wr_en_effective : std_logic;
    signal dm_rd_en_effective : std_logic;
    signal dm_wr_en_effective : std_logic;

    signal zero_internal       : std_logic;
    signal alu_result_internal : std_logic_vector(15 downto 0);
    signal memory_data_internal: std_logic_vector(15 downto 0);
    signal operand_a_internal  : std_logic_vector(15 downto 0);
    signal operand_b_internal  : std_logic_vector(15 downto 0);


begin

    --------------------------------------------------
    -- 1. CONTADOR DE PROGRAMA
    --------------------------------------------------

    PC: entity work.program_counter(rtl)
        port map (
            clk      => clk,
            reset    => reset,
            enable   => pc_enable,
            pc_next  => pc_next,
            pc_value => pc_value
        );


    --------------------------------------------------
    -- 2. MEMORIA DE INSTRUCOES
    --------------------------------------------------

    ROM: entity work.instruction_memory(rtl)
        port map (
            address     => pc_value(7 downto 0),
            instruction => rom_instruction
        );


    --------------------------------------------------
    -- 3. REGISTRADOR DE INSTRUCAO
    --------------------------------------------------

    IR: entity work.instruction_register(rtl)
        port map (
            clk             => clk,
            reset           => reset,
            enable          => ir_enable,
            instruction_in  => rom_instruction,
            instruction_out => instruction_reg
        );


    --------------------------------------------------
    -- 4. UNIDADE DE CONTROLE
    --------------------------------------------------

    CU: entity work.control_unit(rtl)
        port map (
            instruction   => instruction_reg,
            zero          => zero_internal,

            rf_rp_addr    => rf_rp_addr,
            rf_rq_addr    => rf_rq_addr,
            rf_w_addr     => rf_w_addr,

            alu_sel       => alu_sel,
            wb_sel        => wb_sel,
            imm_value     => imm_value,

            dm_addr       => dm_addr,
            dm_rd_en      => dm_rd_en,
            dm_wr_en      => dm_wr_en,

            rf_wr_en      => cu_rf_wr_en,

            branch_taken  => branch_taken,
            branch_offset => branch_offset
        );


    --------------------------------------------------
    -- 5. MAQUINA DE ESTADOS
    --------------------------------------------------

    FSM: entity work.control_fsm(rtl)
        port map (
            clk                     => clk,
            reset                   => reset,

            opcode                  => instruction_reg(15 downto 12),
            branch_taken            => branch_taken,

            ir_enable               => ir_enable,
            pc_inc_enable           => pc_inc_enable,

            load_read_enable        => load_read_enable,
            load_writeback_enable   => load_writeback_enable,
            store_enable            => store_enable,

            execute_enable          => execute_enable,
            branch_enable           => branch_enable
        );


    --------------------------------------------------
    -- 6. LOGICA DE PROXIMO ENDERECO DO PC
    --------------------------------------------------

    PC_LOGIC: entity work.pc_next_logic(rtl)
        port map (
            pc_value      => pc_value,
            branch_offset => branch_offset,

            pc_inc_enable => pc_inc_enable,
            branch_enable => branch_enable,

            pc_next       => pc_next,
            pc_enable     => pc_enable
        );


    --------------------------------------------------
    -- 7. COMBINACAO DOS SINAIS DE CONTROLE
    --------------------------------------------------

    -- Escrita no banco de registradores:
    -- Operacoes aritmeticas e MOV imediato em EXEC.
    -- LOAD em LOAD_WB.

    rf_wr_en_effective <=
        (cu_rf_wr_en and execute_enable)
        or load_writeback_enable;


    -- Leitura da memoria somente em LOAD_REQ.

    dm_rd_en_effective <=
        dm_rd_en and load_read_enable;


    -- Escrita na memoria somente em STORE.

    dm_wr_en_effective <=
        dm_wr_en and store_enable;


    --------------------------------------------------
    -- 8. DATAPATH
    --------------------------------------------------

    DP: entity work.datapath(structural)
        port map (
            clk         => clk,
            reset       => reset,

            rf_rp_addr  => rf_rp_addr,
            rf_rq_addr  => rf_rq_addr,
            rf_w_addr   => rf_w_addr,

            rf_wr_en    => rf_wr_en_effective,

            alu_sel     => alu_sel,
            wb_sel      => wb_sel,
            imm_value   => imm_value,

            dm_addr     => dm_addr,
            dm_rd_en    => dm_rd_en_effective,
            dm_wr_en    => dm_wr_en_effective,

            zero        => zero_internal,
            alu_result  => alu_result_internal,
            memory_data => memory_data_internal,
            operand_a   => operand_a_internal,
            operand_b   => operand_b_internal
        );


    --------------------------------------------------
    -- 9. SAIDAS DE DEPURACAO
    --------------------------------------------------

    pc_debug          <= pc_value;
    instruction_debug <= instruction_reg;
    alu_result_debug  <= alu_result_internal;
    operand_a_debug   <= operand_a_internal;
    operand_b_debug   <= operand_b_internal;
    memory_data_debug <= memory_data_internal;
    zero_debug        <= zero_internal;

end architecture structural;
