-- AI code review and minor fixes

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity control_unit is
    Port ( clk : in std_logic;
           start : in std_logic; 
           CBREAK_wr: out std_logic;
           ACC_wr: out std_logic 
    );
end control_unit;

architecture Behavioral of control_unit is

type available_states is (IDLE, S_LOAD_MUL, S_ADD);
signal current_state, next_state: available_states := IDLE;

begin

process(clk)
begin
    if rising_edge (CLK) then
        current_state <= next_state;
    end if;
end process;

process(current_state, start)
begin
    CBREAK_wr <= '0';
    ACC_wr <= '0';
    next_state <= current_state;
    
    case current_state is
        when IDLE =>
            if start = '1' then
                next_state <= S_LOAD_MUL;
            end if;
        when S_LOAD_MUL =>
            CBREAK_wr <= '1';
            next_state <= S_ADD;
        when S_ADD =>
            ACC_wr <= '1';
            next_state <= S_LOAD_MUL;
    end case;
end process;

end Behavioral;
