library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.log2;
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

function init_rom return mem is
    variable contents : mem := (others => (others => '0'));
    
    variable data3 : rom3 := (others => (others => '0'));
    variable data4 : rom4 := (others => (others => '0'));
    variable data8 : rom8 := (others => (others => '0'));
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
    elsif n = 4 then
        case test_case is
            when NULL_CASE => 
                data4 := rom4_null;
            when IDENTITY_CASE => 
                data4 := rom4_identity;
            when INVERSE_CASE => 
                data4 := rom4_inverse;
            when SIMPLE_CASE => 
                data4 := rom4_simple;
        end case;
    
        for i in 0 to 7 loop
            contents(i) := data4(i);
        end loop;
    elsif n = 8 then
        case test_case is
            when NULL_CASE => 
                data8 := rom8_null;
            when IDENTITY_CASE => 
                data8 := rom8_identity;
            when INVERSE_CASE => 
                data8 := rom8_inverse;
            when SIMPLE_CASE => 
                data8 := rom8_simple;
        end case;
    
        for i in 0 to 15 loop
            contents(i) := data8(i);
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

constant rom_m: mem := init_rom;

begin

process(clk)
begin
    if rising_edge (clk) then
        row_data <= rom_m(TO_INTEGER(unsigned(rc_addr)));
        col_data <= rom_m(n + TO_INTEGER(unsigned(rc_addr)));
    end if;
end process;

end Behavioral;
