library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity MAC is
    Port ( clk : in STD_LOGIC;
           start : in std_logic; 
           A : in STD_LOGIC_VECTOR (31 downto 0);
           B : in STD_LOGIC_VECTOR (31 downto 0);
           result : out STD_LOGIC_VECTOR (63 downto 0));
end MAC;

architecture Behavioral of MAC is

component mac_data_path is
    Port ( clk: in std_logic;
           cbreak_wr: in std_logic;
           acc_wr: in std_logic;
           A : in STD_LOGIC_VECTOR (31 downto 0);
           B : in STD_LOGIC_VECTOR (31 downto 0);
           result : out STD_LOGIC_VECTOR (63 downto 0)
           );
end component;

component mac_control is
    Port ( clk : in std_logic;
           start : in std_logic; 
           cbreak_wr: out std_logic;
           acc_wr: out std_logic 
    );
end component;
 
signal cbreak_wr: std_logic;
signal acc_wr: std_logic;

begin

dp: mac_data_path port map (clk => clk, A => A, B => B, result => result, cbreak_wr => cbreak_wr, acc_wr => acc_wr);

ctrl: mac_control port map (clk => clk, start => start, cbreak_wr => cbreak_wr, acc_wr => acc_wr);

end Behavioral;