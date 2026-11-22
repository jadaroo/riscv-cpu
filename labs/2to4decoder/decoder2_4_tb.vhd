library ieee; use ieee.std_logic_1164.all;

entity decoder2_4_tb is
end;

architecture sim of decoder2_4_tb is
    signal a_tb : STD_LOGIC_VECTOR(1 downto 0); 
    signal y_tb : STD_LOGIC_VECTOR(3 downto 0);

begin
    dut : entity work.decoder2_4
        port map(
            a => a_tb,
            y => y_tb
        );

    stimulus : process
    begin
        a_tb <= "00";
        wait for 10 ns;
        assert y_tb = "0001" report "fail a_tb = 00" severity error;
        
        a_tb <= "01";
        wait for 10 ns;
        assert y_tb = "0010" report "fail a_tb = 01" severity error;

        a_tb <= "10";
        wait for 10 ns;
        assert y_tb = "0100" report "fail a_tb = 10" severity error;

        a_tb <= "11";
        wait for 10 ns;
        assert y_tb = "1000" report "fail a_tb = 11" severity error;

        report "all tests done";
        wait;
    end process stimulus;

end architecture sim;
