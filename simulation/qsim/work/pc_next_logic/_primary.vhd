library verilog;
use verilog.vl_types.all;
entity pc_next_logic is
    port(
        pc_value        : in     vl_logic_vector(15 downto 0);
        branch_offset   : in     vl_logic_vector(7 downto 0);
        pc_inc_enable   : in     vl_logic;
        branch_enable   : in     vl_logic;
        pc_next         : out    vl_logic_vector(15 downto 0);
        pc_enable       : out    vl_logic
    );
end pc_next_logic;
