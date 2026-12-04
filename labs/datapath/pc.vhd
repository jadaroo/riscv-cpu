library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pc is
    port(
        clk : in std_logic;
        pc_next : in std_logic_vector(31 downto 0);
        pc_out : out std_logic_vector(31 downto 0);
        rst : in std_logic
    );
end entity pc;

architecture RTL of pc is
begin
    process(clk)
    begin        
        if(rising_edge(clk)) then
            if(rst = '1') then
                pc_out <= (others => '0');
            else
                pc_out <= pc_next;
            end if;
        end if;
    end process;
end architecture RTL;
