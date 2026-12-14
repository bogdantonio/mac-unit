library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2;
use work.rom_data.rom_test_case;

entity tb_gmm_3x3 is
end tb_gmm_3x3;

architecture Behavioral of tb_gmm_3x3 is

component GMM is
    generic (
        n: positive := 16;
        test_case : rom_test_case := SIMPLE_CASE
    );
    port ( 
        clk : in std_logic;
        start : in std_logic;
        done : out std_logic;
        out_row    : in  std_logic_vector(log2(n)-1 downto 0);
        out_col    : in  std_logic_vector(log2(n)-1 downto 0);
        mac_result : out std_logic_vector(63 downto 0)
    );
end component;

constant T : time := 10 ns;

signal start : std_logic := '0';
signal done : std_logic;
signal out_row : std_logic_vector(1 downto 0) := "00";
signal out_col : std_logic_vector(1 downto 0) := "00";
signal mac_result : std_logic_vector(63 downto 0);

signal clk : std_logic := '0';

begin

clk <= not clk after T;

start <= '0', '1' after 2*T, '0' after 4*T;

uut: GMM generic map (n => 3, test_case => INVERSE_CASE)
    port map (clk => clk, start => start, done => done, 
    out_row => out_row, out_col => out_col, mac_result => mac_result);

process
begin
    wait until done = '1';
    wait until done = '0';
    
    wait for T + 1 ns;

    -- first row
    out_row <= "00";
    
    out_col <= "00";
    wait for 2*T;
    out_col <= "01";
    wait for 2*T;
    out_col <= "10";
    wait for 2*T;

    -- second row
    out_row <= "01";
    
    out_col <= "00";
    wait for 2*T;
    out_col <= "01";
    wait for 2*T;
    out_col <= "10";
    wait for 2*T;

    -- third row
    out_row <= "10";
    
    out_col <= "00";
    wait for 2*T;
    out_col <= "01";
    wait for 2*T;
    out_col <= "10";
    wait for 2*T;

    wait;
end process;

end Behavioral;