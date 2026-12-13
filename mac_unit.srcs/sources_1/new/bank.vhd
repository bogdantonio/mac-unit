library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2;

entity bank is
    generic(n : positive := 16);
    port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           load: in std_logic;
           read: in std_logic;
           rc_data : in STD_LOGIC_VECTOR (32*n-1 downto 0);
           op_addr : in STD_LOGIC_VECTOR (log2(n)-1 downto 0); -- operator address
           rc_op : out STD_LOGIC_VECTOR (31 downto 0)
           
           );
end bank;

architecture Behavioral of bank is

type mem is array (n-1 downto 0) of std_logic_vector(31 downto 0);
signal bank_mem: mem := (others => (others => '0'));

begin

process(clk)
begin
    if rising_edge (clk) then
        if en = '1' then 
            if load = '1' then
                for i in 0 to n-1 loop
                    bank_mem(i) <= rc_data(32*(i+1)-1 downto 32*i);
                end loop;
                
                rc_op <= (others => '0');
            elsif read = '1' then
                rc_op <= bank_mem(TO_INTEGER (unsigned(op_addr)));
            end if;                     
        end if;
    end if;
end process;

end Behavioral;
