
library ieee;
use ieee.std_logic_1164.all;

entity control_fsm is
    port (
        clk                     : in  std_logic;
        reset                   : in  std_logic;

        opcode                  : in  std_logic_vector(3 downto 0);
        branch_taken            : in  std_logic;

        ir_enable               : out std_logic;
        pc_inc_enable           : out std_logic;

        load_read_enable        : out std_logic;
        load_writeback_enable   : out std_logic;
        store_enable            : out std_logic;

        execute_enable          : out std_logic;
        branch_enable           : out std_logic
    );
end entity control_fsm;

architecture rtl of control_fsm is

    type state_type is (
        FETCH,
        DECODE,
        LOAD_REQ,
        LOAD_WB,
        STORE,
        EXEC_ALU,
        EXEC_IMM,
        JMPZ
    );

    signal current_state : state_type;
    signal next_state    : state_type;

begin

    -- Registrador de estado
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                current_state <= FETCH;
            else
                current_state <= next_state;
            end if;
        end if;
    end process;


    -- Lógica de transição de estados
    process(current_state, opcode, branch_taken)
    begin

        next_state <= FETCH;

        case current_state is

            when FETCH =>
                next_state <= DECODE;

            when DECODE =>
                case opcode is

                    when "0000" =>
                        next_state <= LOAD_REQ;

                    when "0001" =>
                        next_state <= STORE;

                    when "0010" =>
                        next_state <= EXEC_ALU;

                    when "0011" =>
                        next_state <= EXEC_IMM;

                    when "0100" =>
                        next_state <= EXEC_ALU;

                    when "0101" =>
                        next_state <= JMPZ;

                    when others =>
                        next_state <= FETCH;

                end case;

            when LOAD_REQ =>
                next_state <= LOAD_WB;

            when LOAD_WB =>
                next_state <= FETCH;

            when STORE =>
                next_state <= FETCH;

            when EXEC_ALU =>
                next_state <= FETCH;

            when EXEC_IMM =>
                next_state <= FETCH;

            when JMPZ =>
                next_state <= FETCH;

            when others =>
                next_state <= FETCH;

        end case;

    end process;


    -- Decodificação das saídas por estado
    process(current_state, branch_taken)
    begin

        ir_enable             <= '0';
        pc_inc_enable         <= '0';

        load_read_enable      <= '0';
        load_writeback_enable <= '0';
        store_enable          <= '0';

        execute_enable        <= '0';
        branch_enable         <= '0';

        case current_state is

            when FETCH =>
                ir_enable     <= '1';
                pc_inc_enable <= '1';

            when LOAD_REQ =>
                load_read_enable <= '1';

            when LOAD_WB =>
                load_writeback_enable <= '1';

            when STORE =>
                store_enable <= '1';

            when EXEC_ALU =>
                execute_enable <= '1';

            when EXEC_IMM =>
                execute_enable <= '1';

            when JMPZ =>
                if branch_taken = '1' then
                    branch_enable <= '1';
                end if;

            when others =>
                null;

        end case;

    end process;

end architecture rtl;
