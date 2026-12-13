library verilog;
use verilog.vl_types.all;
entity instruction_register_vlg_check_tst is
    port(
        instruction_out : in     vl_logic_vector(15 downto 0);
        sampler_rx      : in     vl_logic
    );
end instruction_register_vlg_check_tst;
