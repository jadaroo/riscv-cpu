library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity control_tb is
end entity control_tb;

architecture RTL of control_tb is
    signal pins : std_logic_vector(31 downto 0) := (others => 'Z');
    signal clk : STD_LOGIC := '0';
    signal rdSelMuxOut_cpu : std_logic_vector(31 downto 0);
    signal rst : std_logic;
begin
    cpu_inst : entity work.cpu
        port map(
            clk             => clk,
            rst             => rst,
            rdSelMuxOut_cpu => rdSelMuxOut_cpu,
            pins            => pins
        );

    clk <= not clk after 10 ns;

    sim : process
    begin
        rst <= '1';
        wait for 40 ns;
        rst <= '0';

        pins(19 downto 10) <= (others => '1');
        wait for 600 ns;
        assert pins(9 downto 0) = "1111111111" report "LEDs do not match switches" severity error;

        pins(19 downto 10) <= (others => '0');
        wait for 600 ns;
        assert pins(9 downto 0) = "0000000000" report "LEDs do not match switches" severity error;
        
        report "done";
        std.env.stop; 
    end process;
    
end architecture RTL;
