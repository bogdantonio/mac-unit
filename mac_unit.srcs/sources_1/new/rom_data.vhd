library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package rom_data is
    type rom_test_case is (NULL_CASE, IDENTITY_CASE, INVERSE_CASE, SIMPLE_CASE);
    
    type rom3 is array (0 to 5) of std_logic_vector(95 downto 0);
    type matrix3 is array (0 to 2, 0 to 2) of integer;
    function rom3_null return rom3;
    function rom3_identity return rom3;
    function rom3_inverse return rom3;
    function rom3_simple return rom3;
    
    type rom4 is array (0 to 7) of std_logic_vector(127 downto 0);
    type matrix4 is array (0 to 3, 0 to 3) of integer;
    function rom4_null return rom4;
    function rom4_identity return rom4;
    function rom4_inverse return rom4;
    function rom4_simple return rom4;
    
    type rom8 is array (0 to 15) of std_logic_vector(255 downto 0);
    type matrix8 is array (0 to 7, 0 to 7) of integer;
    function rom8_null return rom8;
    function rom8_identity return rom8;
    function rom8_inverse return rom8;
    function rom8_simple return rom8;
    
    type rom16 is array (0 to 31) of std_logic_vector(511 downto 0);
    type matrix16 is array (0 to 15, 0 to 15) of integer;
    function rom16_null return rom16;
    function rom16_identity return rom16;
    function rom16_inverse return rom16;
    function rom16_simple return rom16;
end package;

package body rom_data is

-- packing procedures
procedure pack3(
    constant a_matrix : in matrix3;
    constant b_matrix : in matrix3;
    variable rom_data : out rom3
) is
begin
    rom_data := (others => (others => '0'));

    for i in 0 to 2 loop
        for j in 0 to 2 loop
            -- rows of A
            rom_data(i)(32*j+31 downto 32*j) :=
                std_logic_vector(to_signed(a_matrix(i,j), 32));
            -- column of B
            rom_data(3+j)(32*i+31 downto 32*i) :=
                std_logic_vector(to_signed(b_matrix(i,j), 32));
        end loop;
    end loop;
end procedure;

procedure pack4(
    constant a_matrix : in matrix4;
    constant b_matrix : in matrix4;
    variable rom_data : out rom4
) is
begin
    rom_data := (others => (others => '0'));

    for i in 0 to 3 loop
        for j in 0 to 3 loop
            -- rows of A
            rom_data(i)(32*j+31 downto 32*j) :=
                std_logic_vector(to_signed(a_matrix(i,j), 32));
            -- columns of B
            rom_data(4+j)(32*i+31 downto 32*i) :=
                std_logic_vector(to_signed(b_matrix(i,j), 32));
        end loop;
    end loop;
end procedure;


procedure pack8(
    constant a_matrix : in matrix8;
    constant b_matrix : in matrix8;
    variable rom_data : out rom8
) is
begin
    rom_data := (others => (others => '0'));

    for i in 0 to 7 loop
        for j in 0 to 7 loop
            -- rows of A
            rom_data(i)(32*j+31 downto 32*j) :=
                std_logic_vector(to_signed(a_matrix(i,j), 32));
            -- columns of B
            rom_data(8+j)(32*i+31 downto 32*i) :=
                std_logic_vector(to_signed(b_matrix(i,j), 32));
        end loop;
    end loop;
end procedure;

procedure pack16(
    constant a_matrix : in matrix16;
    constant b_matrix : in matrix16;
    variable rom_data : out rom16
) is
begin
    rom_data := (others => (others => '0'));

    for i in 0 to 15 loop
        for j in 0 to 15 loop
            -- rows of A
            rom_data(i)(32*j+31 downto 32*j) :=
                std_logic_vector(to_signed(a_matrix(i,j), 32));
            -- columns of B
            rom_data(16+j)(32*i+31 downto 32*i) :=
                std_logic_vector(to_signed(b_matrix(i,j), 32));
        end loop;
    end loop;
end procedure;

function rom3_null return rom3 is
    variable a_matrix : matrix3 := (others => (others => 0));
    variable b_matrix : matrix3 := (others => (others => 0));
    variable rom_data : rom3;
begin
    for i in 0 to 2 loop
        for j in 0 to 2 loop
            a_matrix(i,j) := i*3+j+1;
        end loop;
    end loop;

    -- B remains 0

    pack3(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;

function rom3_identity return rom3 is
    variable a_matrix : matrix3 := (others => (others => 0));
    variable b_matrix : matrix3 := (others => (others => 0));
    variable rom_data : rom3;
begin
    for i in 0 to 2 loop
        for j in 0 to 2 loop
            a_matrix(i,j) := i*3+j+1;
        end loop;

        b_matrix(i,i) := 1;
    end loop;

    pack3(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;

function rom3_inverse return rom3 is
    variable a_matrix : matrix3 := (others => (others => 0));
    variable b_matrix : matrix3 := (others => (others => 0));
    variable rom_data : rom3;
begin
    for i in 0 to 2 loop
        a_matrix(i,(i+1) mod 3) := 1;
        b_matrix((i+1) mod 3,i) := 1;
    end loop;

    pack3(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;

function rom3_simple return rom3 is
    variable a_matrix : matrix3 := (others => (others => 0));
    variable b_matrix : matrix3 := (others => (others => 0));
    variable rom_data : rom3;
begin
    for i in 0 to 2 loop
        for j in 0 to 2 loop
            a_matrix(i,j) := i+j+1;
            b_matrix(i,j) := i+j+1;
        end loop;
    end loop;

    pack3(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;

function rom4_null return rom4 is
    variable a_matrix : matrix4 := (others => (others => 0));
    variable b_matrix : matrix4 := (others => (others => 0));
    variable rom_data : rom4;
begin
    for i in 0 to 3 loop
        for j in 0 to 3 loop
            a_matrix(i,j) := i*4+j+1;
        end loop;
    end loop;

    -- B remains zero

    pack4(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;


function rom4_identity return rom4 is
    variable a_matrix : matrix4 := (others => (others => 0));
    variable b_matrix : matrix4 := (others => (others => 0));
    variable rom_data : rom4;
begin
    for i in 0 to 3 loop
        for j in 0 to 3 loop
            a_matrix(i,j) := i*4+j+1;
        end loop;

        b_matrix(i,i) := 1;
    end loop;

    pack4(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;


function rom4_inverse return rom4 is
    variable a_matrix : matrix4 := (others => (others => 0));
    variable b_matrix : matrix4 := (others => (others => 0));
    variable rom_data : rom4;
begin
    for i in 0 to 3 loop
        a_matrix(i,(i+1) mod 4) := 1;
        b_matrix((i+1) mod 4,i) := 1;
    end loop;

    pack4(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;


function rom4_simple return rom4 is
    variable a_matrix : matrix4 := (others => (others => 0));
    variable b_matrix : matrix4 := (others => (others => 0));
    variable rom_data : rom4;
begin
    for i in 0 to 3 loop
        for j in 0 to 3 loop
            a_matrix(i,j) := i+j+1;
            b_matrix(i,j) := i+j+1;
        end loop;
    end loop;

    pack4(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;


function rom8_null return rom8 is
    variable a_matrix : matrix8 := (others => (others => 0));
    variable b_matrix : matrix8 := (others => (others => 0));
    variable rom_data : rom8;
begin
    for i in 0 to 7 loop
        for j in 0 to 7 loop
            a_matrix(i,j) := i*8+j+1;
        end loop;
    end loop;

    -- B remains zero

    pack8(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;


function rom8_identity return rom8 is
    variable a_matrix : matrix8 := (others => (others => 0));
    variable b_matrix : matrix8 := (others => (others => 0));
    variable rom_data : rom8;
begin
    for i in 0 to 7 loop
        for j in 0 to 7 loop
            a_matrix(i,j) := i*8+j+1;
        end loop;

        b_matrix(i,i) := 1;
    end loop;

    pack8(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;


function rom8_inverse return rom8 is
    variable a_matrix : matrix8 := (others => (others => 0));
    variable b_matrix : matrix8 := (others => (others => 0));
    variable rom_data : rom8;
begin
    for i in 0 to 7 loop
        a_matrix(i,(i+1) mod 8) := 1;
        b_matrix((i+1) mod 8,i) := 1;
    end loop;

    pack8(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;


function rom8_simple return rom8 is
    variable a_matrix : matrix8 := (others => (others => 0));
    variable b_matrix : matrix8 := (others => (others => 0));
    variable rom_data : rom8;
begin
    for i in 0 to 7 loop
        for j in 0 to 7 loop
            a_matrix(i,j) := i+j+1;
            b_matrix(i,j) := i+j+1;
        end loop;
    end loop;

    pack8(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;

function rom16_null return rom16 is
    variable a_matrix : matrix16 := (others => (others => 0));
    variable b_matrix : matrix16 := (others => (others => 0));
    variable rom_data : rom16;
begin

    for i in 0 to 15 loop
        for j in 0 to 15 loop
            a_matrix(i,j) := i*16+j+1;
        end loop;
    end loop;

    -- B remains zero

    pack16(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;

function rom16_identity return rom16 is
    variable a_matrix : matrix16 := (others => (others => 0));
    variable b_matrix : matrix16 := (others => (others => 0));
    variable rom_data : rom16;
begin
    for i in 0 to 15 loop
        for j in 0 to 15 loop
            a_matrix(i,j) := i*16+j+1;
        end loop;

        b_matrix(i,i) := 1;
    end loop;

    pack16(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;

function rom16_inverse return rom16 is
    variable a_matrix : matrix16 := (others => (others => 0));
    variable b_matrix : matrix16 := (others => (others => 0));
    variable rom_data : rom16;
begin
    for i in 0 to 15 loop
        a_matrix(i,(i+1) mod 16) := 1;
        b_matrix((i+1) mod 16,i) := 1;
    end loop;

    pack16(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;

function rom16_simple return rom16 is
    variable a_matrix : matrix16 := (others => (others => 0));
    variable b_matrix : matrix16 := (others => (others => 0));
    variable rom_data : rom16;
begin
    for i in 0 to 15 loop
        for j in 0 to 15 loop
            a_matrix(i,j) := i+j+1;
            b_matrix(i,j) := i+j+1;
        end loop;
    end loop;

    pack16(a_matrix, b_matrix, rom_data);

    return rom_data;
end function;

end package body;
