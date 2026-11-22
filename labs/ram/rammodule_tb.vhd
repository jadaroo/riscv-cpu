library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rammodule_tb is
end entity rammodule_tb;

architecture sim of rammodule_tb is
    signal clk_tb : STD_LOGIC := '0';
    signal re_tb : STD_LOGIC := '1';
    signal we_tb : STD_LOGIC := '0';
    signal adr_tb : std_logic_vector(3 downto 0) := (others => '0');
    signal dout_tb : std_logic_vector(7 downto 0);
    signal din_tb : std_logic_vector(7 downto 0);
begin
    dut : entity work.ram_array
        port map(
            clk  => clk_tb,
            re   => re_tb,
            we   => we_tb,
            adr  => adr_tb,
            dout => dout_tb,
            din  => din_tb
        );

    clk_tb <= not clk_tb after 10 ns;
    stimulus : process
        begin
            we_tb <= '1';
            re_tb <= '0';
            for i in 0 to 15 loop
                adr_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 4));
                din_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(255 - i, 8));
                wait until rising_edge(clk_tb);
            end loop;

            we_tb <= '0';
            re_tb <= '1';

            din_tb <= (others => 'Z');    

            for i in 0 to 15 loop
                adr_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 4));
                wait until rising_edge(clk_tb);
                wait for 1 ns;
                assert dout_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(255 - i, 8)) report "fail" severity error;
            end loop;
            wait until rising_edge(clk_tb);
            report "all tests done";
            std.env.stop;
    end process stimulus;
end architecture sim;

