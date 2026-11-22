library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder7segment is
    port(
        segments : out std_logic_vector(7 downto 0);
        a_input : in std_logic_vector(2 downto 0);
        b_input : in std_logic_vector(2 downto 0)
    );
end entity decoder7segment;

architecture RTL of decoder7segment is
    signal s_g : std_logic_vector(2 downto 0);
    signal cout_g : std_logic;
begin
    bit3adder : entity work.bit3adder
        port map(
            a    => a_input,
            b    => b_input,
            s    => s_g,
            cout => cout_g
        );
    
    decoder4to7 : entity work.decoder4to7
        port map(
            input4bits => cout_g & s_g,
            out8bits   => segments
        );
end architecture RTL;
