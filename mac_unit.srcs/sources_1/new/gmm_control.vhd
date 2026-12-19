library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2;

entity gmm_control is
    generic (n: positive := 16);
    port ( 
        clk : in std_logic;
        start : in std_logic;
        op_shift : out std_logic;
        mac_start : out std_logic;
        done : out std_logic;
        en : out std_logic_vector(n-1 downto 0);
        inc : out std_logic_vector(n-1 downto 0);
        load : out std_logic_vector(n-1 downto 0);
        read : out std_logic_vector(n-1 downto 0);
        rc_addr: out std_logic_vector(log2(n)-1 downto 0)
    );
end gmm_control;

architecture Behavioral of gmm_control is

type states is (IDLE, READ_ROM, LOAD_BANKS, MAC_MUL, MAC_ADD);
signal current_state, next_state : states := IDLE; 

signal load_index : natural range 0 to n-1 := 0;
signal step_count : natural range 0 to 3*n-2 := 0;

signal enabled_regs : std_logic_vector(n-1 downto 0) := (others => '0');
signal load_sig : std_logic_vector(n-1 downto 0);

begin

process(clk)
begin
    if rising_edge (clk) then
        current_state <= next_state;
        
        if current_state = IDLE then
            load_index <= 0;
            step_count <= 0;
            enabled_regs <= (others => '0');
        elsif current_state = LOAD_BANKS then
            enabled_regs(load_index) <= '1';
            
            if load_index < n-1 then
                load_index <= load_index + 1;
            end if;
        elsif current_state = MAC_ADD then    
            if step_count < 3*n-2 then
                step_count <= step_count + 1;
            end if;
        end if;
    end if;
end process;

process (current_state, start, load_index, step_count)
begin
    next_state <= current_state;
    
    rc_addr <= (others => '0');
    load_sig <= (others => '0');
    read <= (others => '0');
    inc <= (others => '0');
    op_shift <= '0';
    mac_start <= '0';
    done <= '0';
    
    case current_state is
        when IDLE =>
            if start = '1' then
                next_state <= READ_ROM; 
            end if;      
        when READ_ROM =>
            rc_addr <= std_logic_vector(TO_UNSIGNED(load_index, log2(n)));  
 
            next_state <= LOAD_BANKS;
        when LOAD_BANKS =>
            load_sig(load_index) <= '1';

            if load_index = n-1 then
                mac_start <= '1'; -- start mac matrix when all the banks are filled
                next_state <= MAC_MUL;
            else
                next_state <= READ_ROM;
            end if;
        when MAC_MUL =>
            for i in 0 to n-1 loop
                if step_count >= i and step_count < i+n then
                    read(i) <= '1';
                    inc(i) <= '1';
                end if;
            end loop;
            
            next_state <= MAC_ADD;
        when MAC_ADD =>
            op_shift <= '1';
            
            if step_count = 3*n-2 then
                next_state <= IDLE;
                done <= '1';
            else
                next_state <= MAC_MUL;
            end if;
    end case;
end process;

load <= load_sig;
en <= enabled_regs or load_sig;

end Behavioral;
