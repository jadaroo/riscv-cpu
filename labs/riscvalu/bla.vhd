library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bla is
    port(
        clk : in std_logic;
        rst : in std_logic
    );
end entity bla;


architecture RTL of bla is
begin
    clocking : process (clk, rst) is
        variable A : std_logic := '0';
        variable B : std_logic := '1';
    begin
        if rst = '1' then
            
        elsif rising_edge(clk) then
            A := B;
            B := A;
        end if;
    end process clocking;
    
end architecture RTL;
