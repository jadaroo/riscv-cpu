library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity extender is
    port(
        instr : in std_logic_vector(31 downto 0);
        imm : out std_logic_vector(31 downto 0)
    );
end entity extender;

architecture RTL of extender is
begin
    process(instr)
    begin
        imm <= STD_LOGIC_VECTOR(TO_SIGNED(TO_INTEGER(SIGNED(instr(31 downto 20))), 32));
    end process ;
    
end architecture RTL;

