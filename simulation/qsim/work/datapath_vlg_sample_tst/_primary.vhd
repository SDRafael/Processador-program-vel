library verilog;
use verilog.vl_types.all;
entity datapath_vlg_sample_tst is
    port(
        alu_sel         : in     vl_logic_vector(1 downto 0);
        clk             : in     vl_logic;
        dm_addr         : in     vl_logic_vector(7 downto 0);
        dm_rd_en        : in     vl_logic;
        dm_wr_en        : in     vl_logic;
        imm_value       : in     vl_logic_vector(15 downto 0);
        reset           : in     vl_logic;
        rf_rp_addr      : in     vl_logic_vector(3 downto 0);
        rf_rq_addr      : in     vl_logic_vector(3 downto 0);
        rf_w_addr       : in     vl_logic_vector(3 downto 0);
        rf_wr_en        : in     vl_logic;
        wb_sel          : in     vl_logic_vector(1 downto 0);
        sampler_tx      : out    vl_logic
    );
end datapath_vlg_sample_tst;
