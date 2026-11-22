library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rommodule_tb is
end entity rommodule_tb;

architecture sim of rommodule_tb is
    signal clk_tb : STD_LOGIC := '0';
    signal re_tb : STD_LOGIC := '1';
    signal adr_tb : std_logic_vector(2 downto 0) := (others => '0');
    signal dout_tb : std_logic_vector(15 downto 0) := (others => '0');
begin
    dut : entity work.rom_array
        port map(
            clk  => clk_tb,
            re   => re_tb,
            adr  => adr_tb,
            dout => dout_tb
        );

    clk_tb <= not clk_tb after 10 ns; 
    
    stimulus : process
        begin
            for i in 0 to 7 loop
                wait until rising_edge(clk_tb);
                adr_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 3));
            end loop;
            wait until rising_edge(clk_tb);
            std.env.stop;
        end process stimulus;
end architecture sim;

