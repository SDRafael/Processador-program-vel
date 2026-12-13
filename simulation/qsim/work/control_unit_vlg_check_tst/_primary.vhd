library verilog;
use verilog.vl_types.all;
entity control_unit_vlg_check_tst is
    port(
        alu_sel         : in     vl_logic_vector(1 downto 0);
        branch_offset   : in     vl_logic_vector(7 downto 0);
        branch_taken    : in     vl_logic;
        dm_addr         : in     vl_logic_vector(7 downto 0);
        dm_rd_en        : in     vl_logic;
        dm_wr_en        : in     vl_logic;
        imm_value       : in     vl_logic_vector(15 downto 0);
        rf_rp_addr      : in     vl_logic_vector(3 downto 0);
        rf_rq_addr      : in     vl_logic_vector(3 downto 0);
        rf_w_addr       : in     vl_logic_vector(3 downto 0);
        rf_wr_en        : in     vl_logic;
        wb_sel          : in     vl_logic_vector(1 downto 0);
        sampler_rx      : in     vl_logic
    );
end control_unit_vlg_check_tst;
