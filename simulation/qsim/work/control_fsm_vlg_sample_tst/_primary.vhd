library verilog;
use verilog.vl_types.all;
entity control_fsm_vlg_sample_tst is
    port(
        branch_taken    : in     vl_logic;
        clk             : in     vl_logic;
        opcode          : in     vl_logic_vector(3 downto 0);
        reset           : in     vl_logic;
        sampler_tx      : out    vl_logic
    );
end control_fsm_vlg_sample_tst;
