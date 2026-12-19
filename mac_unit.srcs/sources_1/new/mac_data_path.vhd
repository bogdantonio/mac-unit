library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity mac_data_path is
    port ( clk: in std_logic;
           cbreak_wr: in std_logic;
           acc_wr: in std_logic;
           A : in STD_LOGIC_VECTOR (31 downto 0);
           B : in STD_LOGIC_VECTOR (31 downto 0);
           result : out STD_LOGIC_VECTOR (63 downto 0)
           );
end mac_data_path;

architecture Behavioral of mac_data_path is

component dadda_32bit is
    Port ( a : in STD_LOGIC_VECTOR (31 downto 0);
           b : in STD_LOGIC_VECTOR (31 downto 0);
           result : out STD_LOGIC_VECTOR (63 downto 0));
end component;

component kogge_stone_64bit is
    Port ( x : in STD_LOGIC_VECTOR (63 downto 0);
           y : in STD_LOGIC_VECTOR (63 downto 0);
           cin : in STD_LOGIC;
           s : out STD_LOGIC_VECTOR (63 downto 0);
           cout : out STD_LOGIC);
end component;

-- registers
signal ACCH, ACCL: std_logic_vector (31 downto 0) := (others => '0');
signal CBREAK: std_logic_vector(127 downto 0) := (others => '0');

-- intermediary signals to store the results at each stage
signal mul_result: std_logic_vector(63 downto 0);
signal acc_result: std_logic_vector(63 downto 0);

begin

multiply: dadda_32bit port map (a => A, b => B, result => mul_result);

process(clk)
begin
    if rising_edge (clk) then
        if cbreak_wr = '1' then
            CBREAK(127 downto 64) <= mul_result;
            CBREAK(63 downto 0) <= ACCH & ACCL;
        end if;
    end if;
end process;

accumulate: kogge_stone_64bit port map (x => CBREAK(127 downto 64), y => CBREAK(63 downto 0) , cin => '0', 
                                        s => acc_result, cout => open);

process(clk)
begin
    if rising_edge (clk) then
        if acc_wr = '1' then
            ACCH <= acc_result(63 downto 32);
            ACCL <= acc_result(31 downto 0);
        end if;
    end if;
end process;

result <= ACCH & ACCL;

end Behavioral;