library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder4to7 is
    port(
        input4bits : in std_logic_vector(3 downto 0);
        out8bits : out std_logic_vector(7 downto 0)
    );
end entity decoder4to7;

architecture RTL of decoder4to7 is
begin
    process(input4bits)
    begin
        case input4bits is
            when "0000" => out8bits <= "11000000";
            when "0001" => out8bits <= "11111001";
            when "0010" => out8bits <= "10100100";
            when "0011" => out8bits <= "10110000";
            when "0100" => out8bits <= "10011001";
            when "0101" => out8bits <= "10010010";
            when "0110" => out8bits <= "00000010";
            when "0111" => out8bits <= "11111000";
            when "1000" => out8bits <= "10000000";
            when "1001" => out8bits <= "00011000";
            when "1010" => out8bits <= "10001000";
            when "1011" => out8bits <= "00000011";
            when "1100" => out8bits <= "01000110";
            when "1101" => out8bits <= "00100001";
            when "1110" => out8bits <= "10000110";
            when "1111" => out8bits <= "10001110";
            when others => out8bits <= "00000000";
        end case;
    end process;
end architecture RTL;