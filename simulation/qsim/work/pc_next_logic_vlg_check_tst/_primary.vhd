library verilog;
use verilog.vl_types.all;
entity pc_next_logic_vlg_check_tst is
    port(
        pc_enable       : in     vl_logic;
        pc_next         : in     vl_logic_vector(15 downto 0);
        sampler_rx      : in     vl_logic
    );
end pc_next_logic_vlg_check_tst;
