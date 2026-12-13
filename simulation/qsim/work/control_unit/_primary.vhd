library verilog;
use verilog.vl_types.all;
entity control_unit is
    port(
        instruction     : in     vl_logic_vector(15 downto 0);
        zero            : in     vl_logic;
        rf_rp_addr      : out    vl_logic_vector(3 downto 0);
        rf_rq_addr      : out    vl_logic_vector(3 downto 0);
        rf_w_addr       : out    vl_logic_vector(3 downto 0);
        alu_sel         : out    vl_logic_vector(1 downto 0);
        wb_sel          : out    vl_logic_vector(1 downto 0);
        imm_value       : out    vl_logic_vector(15 downto 0);
        dm_addr         : out    vl_logic_vector(7 downto 0);
        dm_rd_en        : out    vl_logic;
        dm_wr_en        : out    vl_logic;
        rf_wr_en        : out    vl_logic;
        branch_taken    : out    vl_logic;
        branch_offset   : out    vl_logic_vector(7 downto 0)
    );
end control_unit;
