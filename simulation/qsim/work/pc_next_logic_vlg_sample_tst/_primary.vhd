library verilog;
use verilog.vl_types.all;
entity pc_next_logic_vlg_sample_tst is
    port(
        branch_enable   : in     vl_logic;
        branch_offset   : in     vl_logic_vector(7 downto 0);
        pc_inc_enable   : in     vl_logic;
        pc_value        : in     vl_logic_vector(15 downto 0);
        sampler_tx      : out    vl_logic
    );
end pc_next_logic_vlg_sample_tst;
