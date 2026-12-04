library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pctarget is
    port(
        pc : in std_logic_vector(31 downto 0);
        immExt : in std_logic_vector(31 downto 0);
        pcTarget : out std_logic_vector(31 downto 0)
    );
end entity pctarget;

architecture RTL of pctarget is
begin
    pcTarget <= STD_LOGIC_VECTOR(UNSIGNED(pc) + UNSIGNED(immExt));
end architecture RTL;