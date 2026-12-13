library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package utils is
    function log2(n: positive) return natural;
end utils;

package body utils is

    function log2(n: positive) return natural is
        variable value: natural := n - 1;
        variable bits: natural := 0;
    begin
        while value > 0 loop
            value := value / 2;
            bits := bits + 1;
        end loop;
        
        return bits;
    end function;

end utils;
