library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2; -- import the function from the package
use work.rom_data.all;

entity ROM is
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
end ROM;

architecture Behavioral of ROM is

type mem is array (2*n-1 downto 0) of std_logic_vector (32*n-1 downto 0);

function init_rom2 return mem is
    variable contents : mem := (others => (others => '0'));
begin
    if n = 3 then

        -- Rows of matrix A
        contents(0) := x"000000000000000200000001"; -- 1, 2, 0
        contents(1) := x"000000000000000400000003"; -- 3, 4, 0
        contents(2) := x"000000000000000600000005"; -- 5, 6, 0

        -- Columns of matrix B
        contents(3) := x"000000000000000400000001"; -- 1, 4, 0
        contents(4) := x"000000000000000500000002"; -- 2, 5, 0
        contents(5) := x"000000000000000600000003"; -- 3, 6, 0

    end if;

    return contents;
end function;

function init_rom return mem is
    variable contents : mem := (others => (others => '0'));
    
    variable data3 : rom3 := (others => (others => '0'));
    variable data16 : rom16 := (others => (others => '0'));
begin
    if n = 3 then
        case test_case is
            when NULL_CASE => 
                data3 := rom3_null;
            when IDENTITY_CASE => 
                data3 := rom3_identity;
            when INVERSE_CASE => 
                data3 := rom3_inverse;
            when SIMPLE_CASE => 
                data3 := rom3_simple;
        end case;
        
        for i in 0 to 5 loop
            contents(i) := data3(i);
        end loop;
    elsif n = 16 then
        case test_case is
            when NULL_CASE => 
                data16 := rom16_null;
            when IDENTITY_CASE => 
                data16 := rom16_identity;
            when INVERSE_CASE => 
                data16 := rom16_inverse;
            when SIMPLE_CASE => 
                data16 := rom16_simple;
        end case;
        
        for i in 0 to 31 loop
            contents(i) := data16(i);
        end loop;  
    end if;

    return contents;
end function;

constant rom_mem: mem := init_rom2;

begin

process(clk)
    variable addr_index : natural;
begin
    if rising_edge (clk) then
        addr_index := TO_INTEGER(unsigned(rc_addr));
        
        if addr_index < n then
            row_data <= rom_mem(addr_index);
            col_data <= rom_mem(n + addr_index);
        else
            row_data <= (others => '0');
            col_data <= (others => '0');
        end if;
    end if;
end process;

end Behavioral;
