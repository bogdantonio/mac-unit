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
           A : in STD_LOGIC_VECTOR (31 downto 0);
           B : in STD_LOGIC_VECTOR (31 downto 0);
           result : out STD_LOGIC_VECTOR (63 downto 0);
           
           -- control signals
           CBREAK_wr: in std_logic;
           ACC_wr: in std_logic
           );
end component;

component mac_control is
    Port ( clk : in std_logic;
           start : in std_logic; 
           CBREAK_wr: out std_logic;
           ACC_wr: out std_logic 
    );
end component;
 
signal cu_buffer1, cu_buffer2: std_logic;

begin

dp: mac_data_path port map (clk => clk, A => A, B => B, result => result, CBREAK_wr => cu_buffer1, ACC_wr => cu_buffer2);

ctrl: mac_control port map (clk => clk, start => start, CBREAK_wr => cu_buffer1, ACC_wr => cu_buffer2);

end Behavioral;