library verilog;
use verilog.vl_types.all;
entity datapath_vlg_check_tst is
    port(
        alu_result      : in     vl_logic_vector(15 downto 0);
        memory_data     : in     vl_logic_vector(15 downto 0);
        operand_a       : in     vl_logic_vector(15 downto 0);
        operand_b       : in     vl_logic_vector(15 downto 0);
        zero            : in     vl_logic;
        sampler_rx      : in     vl_logic
    );
end datapath_vlg_check_tst;
