library verilog;
use verilog.vl_types.all;
entity datapath is
    port(
        clk             : in     vl_logic;
        reset           : in     vl_logic;
        rf_rp_addr      : in     vl_logic_vector(3 downto 0);
        rf_rq_addr      : in     vl_logic_vector(3 downto 0);
        rf_w_addr       : in     vl_logic_vector(3 downto 0);
        rf_wr_en        : in     vl_logic;
        alu_sel         : in     vl_logic_vector(1 downto 0);
        wb_sel          : in     vl_logic_vector(1 downto 0);
        imm_value       : in     vl_logic_vector(15 downto 0);
        dm_addr         : in     vl_logic_vector(7 downto 0);
        dm_rd_en        : in     vl_logic;
        dm_wr_en        : in     vl_logic;
        zero            : out    vl_logic;
        alu_result      : out    vl_logic_vector(15 downto 0);
        memory_data     : out    vl_logic_vector(15 downto 0);
        operand_a       : out    vl_logic_vector(15 downto 0);
        operand_b       : out    vl_logic_vector(15 downto 0)
    );
end datapath;
