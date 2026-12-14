library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2;
use work.rom_data.all;

entity gmm_basys3 is
    port ( 
        clk : in std_logic;
        start : in std_logic;
        nxt : in std_logic;
        
        an : out std_logic_vector(3 downto 0);
        cat : out std_logic_vector(6 downto 0);
        leds : out std_logic_vector(15 downto 0)
    );
end gmm_basys3;

architecture Behavioral of gmm_basys3 is

constant n : positive := 3;

component MPG is
    Port ( CLK : in STD_LOGIC;
           BTN : in STD_LOGIC;
           ENABLE : out STD_LOGIC);
end component;

signal start_en, next_en: std_logic;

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

signal done: std_logic;
signal out_row, out_col: std_logic_vector(log2(n)-1 downto 0) := (others => '0');
signal mac_result: std_logic_vector(63 downto 0);

component SSD is
    Port ( CLK: in std_logic;
           DIGITS : in STD_LOGIC_VECTOR (15 downto 0);
           CAT : out STD_LOGIC_VECTOR (6 downto 0);
           AN : out STD_LOGIC_VECTOR (3 downto 0));
end component;

signal digits0, digits1: std_logic_vector(15 downto 0);

signal row_index, col_index: natural range 0 to n-1 := 0;

signal show_high : std_logic := '0';
signal display_started : std_logic := '0';
signal matrix_ready : std_logic := '0';

begin

MPG1: MPG port map (clk => clk, btn => start, enable => start_en);
MPG2: MPG port map (clk => clk, btn => nxt, enable => next_en);

GMM1: GMM generic map (n => n) 
    port map (clk => clk, start => start_en, done => done, 
        out_row => out_row, out_col => out_col, mac_result => mac_result);

process(clk)
begin
    if rising_edge (clk) then
        if start_en = '1' then
            matrix_ready <= '0';

            row_index <= 0;
            col_index <= 0;

            show_high <= '0';
            display_started <= '0';
        else
            -- mark that the result matrix is finished
            if done = '1' then
                matrix_ready <= '1'; 
            end if; 
            
            if next_en = '1' and matrix_ready = '1' then
                if display_started = '0' then
                    display_started <= '1';
                    show_high <= '0'; -- low bits
                elsif show_high = '0' then
                    show_high <= '1'; -- high bits
                else
                    show_high <= '0'; -- low bits for next element
                    if col_index = n-1 then
                        col_index <= 0;
                        if row_index = n-1 then row_index <= 0;
                        else row_index <= row_index + 1; end if;
                    else
                        col_index <= col_index + 1;
                    end if;
                end if;
            end if;
        end if;
    end if;
end process;

-- get the row and column addresses according to the index
out_row <= std_logic_vector(to_unsigned(row_index, log2(n)));
out_col <= std_logic_vector(to_unsigned(col_index, log2(n)));

process(mac_result, show_high, display_started)
begin
    digits0 <= (others => '0');
    digits1 <= (others => '0');
    
    if display_started = '1' then
        if show_high = '1' then
            digits1 <= mac_result (63 downto 48);
            digits0 <= mac_result (47 downto 32);
        else    
            digits1 <= mac_result (31 downto 16);
            digits0 <= mac_result (15 downto 0);
        end if;
    end if;
end process;

SSD1: SSD port map (clk => clk, digits => digits0, cat => cat, an => an);

leds <= digits1;

end Behavioral;
