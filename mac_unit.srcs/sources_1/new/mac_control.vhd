library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mac_control is
    port ( clk : in std_logic;
           start : in std_logic; 
           cbreak_wr: out std_logic;
           acc_wr: out std_logic 
    );
end mac_control;

architecture Behavioral of mac_control is

type states is (IDLE, LOAD_MUL, ADD);
signal current_state, next_state: states := IDLE;

begin

process(clk)
begin
    if rising_edge (CLK) then
        current_state <= next_state;
    end if;
end process;

process(current_state, start)
begin
    cbreak_wr <= '0';
    acc_wr <= '0';
    next_state <= current_state;
    
    case current_state is
        when IDLE =>
            if start = '1' then
                next_state <= LOAD_MUL;
            end if;
        when LOAD_MUL =>
            cbreak_wr <= '1';
            next_state <= ADD;
        when ADD =>
            acc_wr <= '1';
            next_state <= LOAD_MUL;
    end case;
end process;

end Behavioral;