library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2;
use work.rom_data.rom_test_case;

entity GMM is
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
end GMM;

architecture Behavioral of GMM is

component gmm_data_path is
    generic (                                                   
        n: positive := 16;                                      
        test_case : rom_test_case := SIMPLE_CASE                
        );                                                      
    port (                                                      
        clk: in std_logic;                                      
        en: in std_logic_vector(n-1 downto 0);                  
        inc: in std_logic_vector(n-1 downto 0);                 
        load: in std_logic_vector(n-1 downto 0);                
        read: in std_logic_vector(n-1 downto 0);                
        op_shift: in std_logic;                                 
        mac_start: in std_logic;                                
        rc_addr: in std_logic_vector(log2(n)-1 downto 0);       
        out_row    : in  std_logic_vector(log2(n)-1 downto 0);  
        out_col    : in  std_logic_vector(log2(n)-1 downto 0);  
        mac_result : out std_logic_vector(63 downto 0)          
    );                                                          
end component;

component gmm_control is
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
end component;

signal op_shift: std_logic;
signal mac_start: std_logic;
signal en, inc, load, read: std_logic_vector(n-1 downto 0);
signal rc_addr: std_logic_vector(log2(n)-1 downto 0);

begin

dp: gmm_data_path generic map (n => n, test_case => test_case)
    port map (clk => clk, en => en, inc => inc, load => load, read => read, op_shift => op_shift,
    mac_start => mac_start, rc_addr => rc_addr,
    out_row => out_row, out_col => out_col, mac_result => mac_result);

ctrl: gmm_control generic map (n => n) 
    port map (clk => clk, start => start, op_shift => op_shift, mac_start => mac_start,
    done => done, en => en, inc => inc, load => load, read => read, rc_addr => rc_addr);

end Behavioral;
