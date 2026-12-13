library verilog;
use verilog.vl_types.all;
entity processor is
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        pc_debug        : out    vl_logic_vector(15 downto 0);
        instruction_debug: out    vl_logic_vector(15 downto 0);
        alu_result_debug: out    vl_logic_vector(15 downto 0);
        operand_a_debug : out    vl_logic_vector(15 downto 0);
        operand_b_debug : out    vl_logic_vector(15 downto 0);
        memory_data_debug: out    vl_logic_vector(15 downto 0);
        zero_debug      : out    vl_logic
    );
end processor;
