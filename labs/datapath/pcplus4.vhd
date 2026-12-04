library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pcplus4 is
    port(
        pc : in std_logic_vector(31 downto 0);
        pcp4 : out std_logic_vector(31 downto 0) 
    );
end entity pcplus4;

architecture RTL of pcplus4 is
begin
    pcp4 <= STD_LOGIC_VECTOR(UNSIGNED(pc) + 4);
end architecture RTL;