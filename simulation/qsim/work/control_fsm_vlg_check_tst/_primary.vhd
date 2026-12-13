library verilog;
use verilog.vl_types.all;
entity control_fsm_vlg_check_tst is
    port(
        branch_enable   : in     vl_logic;
        execute_enable  : in     vl_logic;
        ir_enable       : in     vl_logic;
        load_read_enable: in     vl_logic;
        load_writeback_enable: in     vl_logic;
        pc_inc_enable   : in     vl_logic;
        store_enable    : in     vl_logic;
        sampler_rx      : in     vl_logic
    );
end control_fsm_vlg_check_tst;
