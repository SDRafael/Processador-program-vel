library verilog;
use verilog.vl_types.all;
entity processor_vlg_check_tst is
    port(
        alu_result_debug: in     vl_logic_vector(15 downto 0);
        instruction_debug: in     vl_logic_vector(15 downto 0);
        memory_data_debug: in     vl_logic_vector(15 downto 0);
        operand_a_debug : in     vl_logic_vector(15 downto 0);
        operand_b_debug : in     vl_logic_vector(15 downto 0);
        pc_debug        : in     vl_logic_vector(15 downto 0);
        zero_debug      : in     vl_logic;
        sampler_rx      : in     vl_logic
    );
end processor_vlg_check_tst;
