library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alusrcmux is
    port(
        r : in STD_LOGIC_VECTOR(31 downto 0);
        i : in std_logic_vector(31 downto 0);
        alu_src : in std_logic;
        b : out std_logic_vector(31 downto 0)
    );
end entity alusrcmux;

architecture RTL of alusrcmux is
    
begin
    process(alu_src, i, r)
    begin
        if (alu_src = '0') then
            b <= r;
        else 
            b <= i;
        end if;
    end process;   
end architecture RTL;
