library verilog;
use verilog.vl_types.all;
entity program_counter is
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        enable          : in     vl_logic;
        pc_next         : in     vl_logic_vector(15 downto 0);
        pc_value        : out    vl_logic_vector(15 downto 0)
    );
end program_counter;
