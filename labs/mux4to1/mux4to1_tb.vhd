library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mux4to1_tb is
end entity mux4to1_tb;

architecture sim of mux4to1_tb is
    signal data_tb : std_logic_vector(3 downto 0);
    signal slt_tb : std_logic_vector(1 downto 0);
    signal y_tb : std_logic;
begin
    dut : entity work.mux4to1
        port map(
            data => data_tb,
            slt  => slt_tb,
            y    => y_tb
        );
    
    stimulus : process
    begin 
        for i in 0 to 15 loop
            for j in 0 to 3 loop
                data_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 4));
                slt_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(j, 2));
                wait for 10 ns;
                assert y_tb = data_tb(j) report "fail data = " & integer'image(i) severity error;
            end loop;
        end loop;
    
    report "all tests done";
    wait;
    end process stimulus;
end architecture sim;