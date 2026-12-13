library verilog;
use verilog.vl_types.all;
entity program_counter_vlg_sample_tst is
    port(
        clk             : in     vl_logic;
        enable          : in     vl_logic;
        pc_next         : in     vl_logic_vector(15 downto 0);
        reset           : in     vl_logic;
        sampler_tx      : out    vl_logic
    );
end program_counter_vlg_sample_tst;
