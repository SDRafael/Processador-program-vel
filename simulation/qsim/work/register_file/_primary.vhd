library verilog;
use verilog.vl_types.all;
entity register_file is
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        rp_addr         : in     vl_logic_vector(3 downto 0);
        rp_data         : out    vl_logic_vector(15 downto 0);
        rq_addr         : in     vl_logic_vector(3 downto 0);
        rq_data         : out    vl_logic_vector(15 downto 0);
        w_addr          : in     vl_logic_vector(3 downto 0);
        w_data          : in     vl_logic_vector(15 downto 0);
        w_wr            : in     vl_logic
    );
end register_file;
