library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2;
use work.rom_data.rom_test_case;

entity tb_mac_demo is
end tb_mac_demo;

architecture Behavioral of tb_mac_demo is

component mac_demo is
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

signal clk : std_logic := '0';
signal stop_clock : std_logic := '0';

signal start : std_logic := '0';
signal done : std_logic;

signal out_row : std_logic_vector(1 downto 0) := "00";
signal out_col : std_logic_vector(1 downto 0) := "00";

signal mac_result : std_logic_vector(63 downto 0);

begin

clock_process: process
begin
    while stop_clock = '0' loop
        clk <= '0';
        wait for T;

        clk <= '1';
        wait for T;
    end loop;

    wait;
end process;

start <= '0', '1' after 2*T, '0' after 4*T;

uut: mac_demo generic map (n => 3, test_case => IDENTITY_CASE)
    port map (clk => clk, start => start, done => done, 
    out_row => out_row, out_col => out_col, mac_result => mac_result);

-- Wait for completion, stop the clock and select each result
process
begin

    wait until done = '1';
    wait until done = '0';

    stop_clock <= '1';

    wait for T + 1 ns;

    -- First row
    out_row <= "00";
    out_col <= "00";
    wait for 2*T;

    out_col <= "01";
    wait for 2*T;

    out_col <= "10";
    wait for 2*T;

    -- Second row
    out_row <= "01";
    out_col <= "00";
    wait for 2*T;

    out_col <= "01";
    wait for 2*T;

    out_col <= "10";
    wait for 2*T;

    -- Third row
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