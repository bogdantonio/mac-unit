library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity kogge_stone_16bit is
    Port ( x : in STD_LOGIC_VECTOR (15 downto 0);
           y : in STD_LOGIC_VECTOR (15 downto 0);
           cin : in STD_LOGIC;
           s : out STD_LOGIC_VECTOR (15 downto 0);
           cout : out STD_LOGIC);
end kogge_stone_16bit;

architecture Behavioral of kogge_stone_16bit is

-- signals for the pre-processing layer
signal g0: std_logic_vector(15 downto 0);
signal p0: std_logic_vector(15 downto 0);

-- signals for the each stage of the prefix computation and carry generation layer
signal g1, g2, g3, g4: std_logic_vector(15 downto 0);
signal p1, p2, p3, p4: std_logic_vector(15 downto 0);

-- vector to keep the carries
signal carries: std_logic_vector(15 downto 0);

begin

pre_processing: for i in 0 to 15 generate
    g0(i) <= x(i) and y(i);
    p0(i) <= x(i) xor y(i);
end generate pre_processing;

buffer_generate_1: g1(0) <= g0(0);
buffer_propagate_1: p1(0) <= p0(0);
prefix_computation_and_carry_generation_1: for i in 1 to 15 generate
    g1(i) <= g0(i) or (p0(i) and g0(i-1));
    p1(i) <= p0(i) and p0(i-1);
end generate prefix_computation_and_carry_generation_1;

buffer_generate_2: g2(0) <= g1(0); 
g2(1) <= g1(1);
buffer_propagate_2: p2(0) <= p1(0); 
p2(1) <= p1(1);
prefix_computation_and_carry_generation_2: for i in 2 to 15 generate
    g2(i) <= g1(i) or (p1(i) and g1(i-2));
    p2(i) <= p1(i) and p1(i-2);
end generate prefix_computation_and_carry_generation_2;

buffer_generate_propagate_3: for j in 0 to 3 generate
    g3(j) <= g2(j);
    p3(j) <= p2(j);
end generate buffer_generate_propagate_3;  
prefix_computation_and_carry_generation_3: for i in 4 to 15 generate
    g3(i) <= g2(i) or (p2(i) and g2(i-4));
    p3(i) <= p2(i) and p2(i-4);
end generate prefix_computation_and_carry_generation_3;

buffer_generate_propagate_4: for j in 0 to 7 generate
    g4(j) <= g3(j);
    p4(j) <= p3(j);
end generate buffer_generate_propagate_4; 
prefix_computation_and_carry_generation_4: for i in 8 to 15 generate
    g4(i) <= g3(i) or (p3(i) and g3(i-8));
    p4(i) <= p3(i) and p3(i-8);
end generate prefix_computation_and_carry_generation_4;

carries(0) <= cin;
carry_generation: for i in 0 to 14 generate
    carries(i + 1) <= g4(i) or (p4(i) and cin);
end generate carry_generation;
cout <= g4(15) or (p4(15) and cin);

post_processing: for i in 0 to 15 generate
    s(i) <= p0(i) xor carries(i);
end generate post_processing;

end Behavioral;
