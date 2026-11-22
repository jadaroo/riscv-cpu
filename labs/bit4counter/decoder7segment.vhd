library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder7segment is
    port(
        segments : out std_logic_vector(7 downto 0);
        clk : in STD_LOGIC;
        rst : in STD_LOGIC;
        en : in STD_LOGIC
    );
end entity decoder7segment;

architecture RTL of decoder7segment is
    signal count_tb : std_logic_vector(3 downto 0);
begin
    bit4counter_inst : entity work.bit4counter
        port map(
            clk   => clk,
            rst   => rst,
            en    => en,
            count => count_tb
        );

    
    decoder4to7 : entity work.decoder4to7
        port map(
            input4bits => count_tb,
            out8bits   => segments
        );
end architecture RTL;
