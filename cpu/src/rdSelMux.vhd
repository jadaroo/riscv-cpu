library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rdSelMux is
    port(
        rdSel : in std_logic_vector(2 downto 0);
        datamemory_out : in std_logic_vector(31 downto 0);
        gpio_out : in std_logic_vector(31 downto 0);
        uart_out : in std_logic_vector(31 downto 0);
        seg_out : in std_logic_vector(31 downto 0);
        rdSelMuxOut : out std_logic_vector(31 downto 0)
    );
end entity rdSelMux;

architecture RTL of rdSelMux is
begin
    process(rdSel, datamemory_out, gpio_out, uart_out)
    begin
        rdSelMuxOut <= (others => '0');
        case rdSel is
            when "000" => rdSelMuxOut <= datamemory_out;
            when "001" => rdSelMuxOut <= gpio_out;
            when "010" => rdSelMuxOut <= uart_out;
            when "100" => rdSelMuxOut <= seg_out;
            when others => null;
        end case;
    end process;
end architecture RTL;
