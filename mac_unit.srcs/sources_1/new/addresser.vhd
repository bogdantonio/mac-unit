library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2;

entity addresser is
    generic (n: positive := 16);
    port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           inc : in STD_LOGIC;
           addr : out STD_LOGIC_VECTOR (log2(n)-1 downto 0));
end addresser;

architecture Behavioral of addresser is

signal counter_state: natural range 0 to n-1 := 0;

begin

process(clk, en, inc)
begin
    if rising_edge (clk) then
        if en = '1' then -- adresser enabled
            if inc = '1' then -- increment to get the next address
                if counter_state = n - 1 then
                    counter_state <= 0;  
                else    
                    counter_state <= counter_state + 1;
                end if;
            end if;
        end if;
    end if;
end process;

addr <= std_logic_vector(TO_UNSIGNED(counter_state, log2(n)));

end Behavioral;
