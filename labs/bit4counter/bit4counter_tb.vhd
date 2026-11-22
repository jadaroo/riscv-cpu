library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity bit4counter_tb is
end entity bit4counter_tb;

architecture sim of bit4counter_tb is
    signal clk_tb : std_logic := '0';
    signal rst_tb : std_logic := '0';
    signal en_tb : std_logic := '1';
    signal count_tb : std_logic_vector(3 downto 0); 
    signal count_state_tb : unsigned(3 downto 0) := "0000";
begin
    dut : entity work.bit4counter
        port map(
            clk   => clk_tb,
            rst   => rst_tb,
            en    => en_tb,
            count => count_tb
        );
    
    clk_tb <= not clk_tb after 10 ns;
    
    stimulus : process
    begin
        for i in 0 to 10000 loop
            wait until rising_edge(clk_tb);
            if en_tb = '1' then
                count_state_tb <= count_state_tb + 1;
            end if;

            if rst_tb = '1' then
                count_state_tb <= (others => '0');
                rst_tb <= '0';
            end if;            

            wait for 1 ns;
            if count_state_tb = 10 then
                rst_tb <= '1';
            end if;

            if i = 1000 then
                en_tb <= '0'; 
            end if;

            if i = 1050 then
                en_tb <= '1';
            end if;

            assert count_tb = STD_LOGIC_VECTOR(count_state_tb) report "fail count_tb = " severity error;
        end loop;
        report "all tests done";
        std.env.stop;
        wait;
    end process stimulus;
end architecture sim;
