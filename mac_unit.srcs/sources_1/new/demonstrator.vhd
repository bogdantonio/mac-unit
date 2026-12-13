library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2;
use work.rom_data.rom_test_case;

entity demonstrator is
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
end demonstrator;

architecture Behavioral of demonstrator is

component ROM is
    generic (
        n: positive := 16;
        test_case : rom_test_case := SIMPLE_CASE
        );
    port ( 
        clk : in std_logic;
        rc_addr : in STD_LOGIC_VECTOR (log2(n)-1 downto 0); -- row/column address
        row_data : out STD_LOGIC_VECTOR (32*n-1 downto 0);
        col_data : out STD_LOGIC_VECTOR (32*n-1 downto 0)
           );
end component;

signal row, col: std_logic_vector(32*n-1 downto 0);

component addresser is
    generic (n: positive := 16);
    port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           inc : in STD_LOGIC;
           addr : out STD_LOGIC_VECTOR (log2(n)-1 downto 0));
end component;

type address_array is array (n-1 downto 0) of std_logic_vector(log2(n)-1 downto 0);
signal addresses: address_array;

component bank is
    generic(n : positive := 16);
    port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           load: in std_logic;
           read: in std_logic;
           op_addr : in STD_LOGIC_VECTOR (log2(n)-1 downto 0); -- operator address
           rc_data : in STD_LOGIC_VECTOR (32*n-1 downto 0);
           rc_op : out STD_LOGIC_VECTOR (31 downto 0));
end component;

-- row and column input operator for the MAC array
type operator_array is array (n-1 downto 0) of std_logic_vector(31 downto 0);
signal row_ops, col_ops: operator_array := (others => (others => '0'));

-- the transfer registers
type register_matrix is array (n-1 downto 0, n-1 downto 0) of std_logic_vector(31 downto 0);
signal row_regs, col_regs: register_matrix := (others => (others => (others => '0')));

component mac_system is
    Port ( clk : in STD_LOGIC;
           start : in std_logic; 
           A : in STD_LOGIC_VECTOR (31 downto 0);
           B : in STD_LOGIC_VECTOR (31 downto 0);
           result : out STD_LOGIC_VECTOR (63 downto 0));
end component;

-- hold the 64-bit outputs of all the MACs
type mac_matrix is array (n-1 downto 0, n-1 downto 0) of std_logic_vector(63 downto 0);
signal mac_out: mac_matrix;

begin

ROM_M: ROM generic map (n => n, test_case => test_case) 
        port map(clk => clk, rc_addr => rc_addr, row_data => row, col_data => col);
        
addressers: for i in 0 to n-1 generate
    addrx: addresser generic map (n => n)
        port map (clk => clk, en => en(i), inc => inc(i), addr => addresses(i));
end generate addressers;

row_banks: for i in 0 to n-1  generate
    r_bankx: bank generic map (n => n)
        port map (clk => clk, en => en(i), load => load(i), read => read(i),
        op_addr => addresses(i), rc_data => row, rc_op => row_ops(i));
end generate row_banks;

column_banks: for i in 0 to n-1 generate
    c_bankx: bank generic map (n => n)
        port map (clk => clk, en => en(i), load => load(i), read => read(i),
        op_addr => addresses(i), rc_data => col, rc_op => col_ops(i));
end generate column_banks;

-- transfer registers used to transfer the operands inside the MAC matrix
transfer_outer: for i in 0 to n-1 generate
    transfer_inner: for j in 0 to n-1 generate
     
    row_transfers: process(clk)
    begin
    if rising_edge (clk) then
        if op_shift = '1' then
            if j = 0 then
                row_regs(i, j) <= row_ops(i);
            else
                row_regs(i, j) <= row_regs(i, j-1);
            end if;
        end if;
    end if;
    end process;
             
    column_transfers: process(clk)
    begin
        if rising_edge (clk) then
            if op_shift = '1' then
                if i = 0 then
                    col_regs(i, j) <= col_ops(j);
                else
                    col_regs(i, j) <= col_regs(i-1, j);
                end if;
            end if;
        end if;
    end process;
    
    end generate transfer_inner;
end generate transfer_outer;

-- MAC matrix
mac_outer: for i in 0 to n-1 generate
    mac_inner: for j in 0 to n-1 generate
        macxy: mac_system port map (clk => clk, start => mac_start, A => row_regs(i, j) , B => col_regs(i, j), result => mac_out(i, j));
    end generate mac_inner;
end generate mac_outer;

-- mac output query
process(out_row, out_col, mac_out)
    variable row_index : natural;
    variable col_index : natural;
begin
     mac_result <= (others => '0');
    
    row_index := TO_INTEGER(unsigned(out_row));
    col_index := TO_INTEGER(unsigned(out_col));

    if row_index < n and col_index < n then
        mac_result <= mac_out(row_index, col_index);
    end if;
end process;

end Behavioral;
