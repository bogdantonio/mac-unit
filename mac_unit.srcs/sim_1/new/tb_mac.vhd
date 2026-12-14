library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_mac is
end tb_mac;

architecture Behavioral of tb_mac is

component MAC is
    Port ( clk : in STD_LOGIC;
           start : in std_logic; 
           A : in STD_LOGIC_VECTOR (31 downto 0);
           B : in STD_LOGIC_VECTOR (31 downto 0);
           result : out STD_LOGIC_VECTOR (63 downto 0));
end component;

constant T: time := 10 ns;

signal start: std_logic := '0';
signal A, B: std_logic_vector(31 downto 0);
signal result: std_logic_vector(63 downto 0);

signal clk: std_logic := '0';

begin

clk <= not clk after T;

start <= '0', '1' after 2*T;

A <= x"00000005",
     x"0000FF00" after 6*T,
     x"00FF0121" after 10*T,
     x"00000000" after 14*T,
     x"01BD2211" after 18*T;

B <= x"0000000A",
     x"00000001" after 6*T,
     x"432FA2E0" after 10*T,
     x"FFFF00AA" after 14*T,
     x"00000002" after 18*T;
         
uut: MAC port map (clk => clk, start => start, A => A, B => B, result => result);

end Behavioral;
