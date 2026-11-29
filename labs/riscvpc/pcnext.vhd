library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pcnext is
    port(
        pcTarget : in std_logic_vector(31 downto 0);
        pcplus4 : in std_logic_vector(31 downto 0);
        pcSrc : in std_logic;
        pcNext : out std_logic_vector(31 downto 0)
    );
end entity pcnext;

architecture RTL of pcnext is
begin
    pcNext <= pcplus4 when pcSrc = '0' else pcTarget;
end architecture RTL;
