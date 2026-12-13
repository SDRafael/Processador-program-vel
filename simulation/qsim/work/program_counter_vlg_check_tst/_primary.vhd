library verilog;
use verilog.vl_types.all;
entity program_counter_vlg_check_tst is
    port(
        pc_value        : in     vl_logic_vector(15 downto 0);
        sampler_rx      : in     vl_logic
    );
end program_counter_vlg_check_tst;
