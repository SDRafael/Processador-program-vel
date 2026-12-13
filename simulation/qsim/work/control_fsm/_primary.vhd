library verilog;
use verilog.vl_types.all;
entity control_fsm is
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        opcode          : in     vl_logic_vector(3 downto 0);
        branch_taken    : in     vl_logic;
        ir_enable       : out    vl_logic;
        pc_inc_enable   : out    vl_logic;
        load_read_enable: out    vl_logic;
        load_writeback_enable: out    vl_logic;
        store_enable    : out    vl_logic;
        execute_enable  : out    vl_logic;
        branch_enable   : out    vl_logic
    );
end control_fsm;
