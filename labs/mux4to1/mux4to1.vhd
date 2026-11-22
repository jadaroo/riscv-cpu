library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mux4to1 is
    port(
        data : in std_logic_vector(3 downto 0);
        slt : in std_logic_vector(1 downto 0);
        y : out std_logic
    );
end entity mux4to1;

architecture RTL of mux4to1 is
    
begin
    process(slt, data)
    begin
        case slt is 
            when "00" => y <= data(0);
            when "01" => y <= data(1);
            when "10" => y <= data(2);
            when "11" => y <= data(3);
            when others => y <= '0';
        end case;
    end process;
end architecture RTL;


