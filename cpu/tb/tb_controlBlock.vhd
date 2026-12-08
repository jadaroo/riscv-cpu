library ieee;
use ieee.std_logic_1164.all;

entity tb is
end entity;

architecture sim of tb is
    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
begin
    dut : entity work.cpu port map(
        clk => clk,
        rst => rst
    );

    clk <= not clk after 5 ns; 
    rst <= '0' after 20 ns;
    sim : process is
        variable count : integer := 0;
    begin
        wait until rising_edge(clk);
        if rst = '0' then
            count := count + 1;
        end if;

        if count = 10000 then
            std.env.stop;
        end if;
    end process sim;       
end architecture;