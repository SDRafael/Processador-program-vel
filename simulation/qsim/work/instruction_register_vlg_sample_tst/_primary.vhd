library verilog;
use verilog.vl_types.all;
entity instruction_register_vlg_sample_tst is
    port(
        clk             : in     vl_logic;
        enable          : in     vl_logic;
        instruction_in  : in     vl_logic_vector(15 downto 0);
        reset           : in     vl_logic;
        sampler_tx      : out    vl_logic
    );
end instruction_register_vlg_sample_tst;
