
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity control_unit is
    port (
        -- Entrada da instrução
        instruction : in std_logic_vector(15 downto 0);

        -- Flag da ULA
        zero : in std_logic;

        -- Endereços do banco de registradores
        rf_rp_addr : out std_logic_vector(3 downto 0);
        rf_rq_addr : out std_logic_vector(3 downto 0);
        rf_w_addr  : out std_logic_vector(3 downto 0);

        -- Controle da ULA e do write-back
        alu_sel : out std_logic_vector(1 downto 0);
        wb_sel  : out std_logic_vector(1 downto 0);
        imm_value : out std_logic_vector(15 downto 0);

        -- Controle da memória de dados
        dm_addr  : out std_logic_vector(7 downto 0);
        dm_rd_en : out std_logic;
        dm_wr_en : out std_logic;

        -- Escrita no banco de registradores
        rf_wr_en : out std_logic;

        -- Controle do desvio
        branch_taken : out std_logic;
        branch_offset : out std_logic_vector(7 downto 0)
    );
end entity control_unit;


architecture rtl of control_unit is

    constant OP_MOV_LOAD : std_logic_vector(3 downto 0) := "0000";
    constant OP_MOV_STORE: std_logic_vector(3 downto 0) := "0001";
    constant OP_ADD      : std_logic_vector(3 downto 0) := "0010";
    constant OP_MOV_IMM  : std_logic_vector(3 downto 0) := "0011";
    constant OP_SUB      : std_logic_vector(3 downto 0) := "0100";
    constant OP_JMPZ     : std_logic_vector(3 downto 0) := "0101";

begin

    process(instruction, zero)
    begin

        -- Valores padrão: nenhuma escrita ou acesso à memória
        rf_rp_addr <= (others => '0');
        rf_rq_addr <= (others => '0');
        rf_w_addr  <= (others => '0');

        alu_sel <= "00";
        wb_sel  <= "00";
        imm_value <= (others => '0');

        dm_addr  <= (others => '0');
        dm_rd_en <= '0';
        dm_wr_en <= '0';

        rf_wr_en <= '0';

        branch_taken <= '0';
        branch_offset <= (others => '0');

        case instruction(15 downto 12) is

            -- MOV Ra, d
            -- RF[Ra] <- M[d]
            when OP_MOV_LOAD =>
                rf_w_addr <= instruction(11 downto 8);
                wb_sel <= "01";

                dm_addr <= instruction(7 downto 0);
                dm_rd_en <= '1';

                -- rf_wr_en permanece 0:
                -- a escrita ocorrerá após a leitura síncrona.

            -- MOV d, Ra
            -- M[d] <- RF[Ra]
            when OP_MOV_STORE =>
                rf_rp_addr <= instruction(11 downto 8);

                dm_addr <= instruction(7 downto 0);
                dm_wr_en <= '1';

            -- ADD Ra, Rb, Rc
            -- RF[Ra] <- RF[Rb] + RF[Rc]
            when OP_ADD =>
                rf_rp_addr <= instruction(7 downto 4);
                rf_rq_addr <= instruction(3 downto 0);
                rf_w_addr  <= instruction(11 downto 8);

                alu_sel <= "01";
                wb_sel  <= "00";
                rf_wr_en <= '1';

            -- MOV Ra, #C
            -- RF[Ra] <- C
            when OP_MOV_IMM =>
                rf_w_addr <= instruction(11 downto 8);

                imm_value <= x"00" & instruction(7 downto 0);
                wb_sel <= "10";
                rf_wr_en <= '1';

            -- SUB Ra, Rb, Rc
            -- RF[Ra] <- RF[Rb] - RF[Rc]
            when OP_SUB =>
                rf_rp_addr <= instruction(7 downto 4);
                rf_rq_addr <= instruction(3 downto 0);
                rf_w_addr  <= instruction(11 downto 8);

                alu_sel <= "10";
                wb_sel  <= "00";
                rf_wr_en <= '1';

            -- JMPZ Ra, offset
            -- Se RF[Ra] = 0, solicita desvio
            when OP_JMPZ =>
                rf_rp_addr <= instruction(11 downto 8);

                alu_sel <= "00";
                branch_offset <= instruction(7 downto 0);

                if zero = '1' then
                    branch_taken <= '1';
                end if;

            -- Opcode não reconhecido
            when others =>
                null;

        end case;

    end process;

end architecture rtl;
