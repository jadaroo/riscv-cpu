library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv_tb is
end entity riscv_tb;

architecture sim of riscv_tb is
    signal     clk_tb : STD_LOGIC := '0';
    signal      we_tb : STD_LOGIC := '0';
    signal adr_re1_tb : std_logic_vector(4 downto 0) := (others => '0');
    signal adr_re2_tb : std_logic_vector(4 downto 0) := (others => '0');
    signal  adr_we_tb : std_logic_vector(4 downto 0) := (others => '0');
    signal   dout1_tb : std_logic_vector(31 downto 0) := (others => '0');
    signal   dout2_tb : std_logic_vector(31 downto 0) := (others => '0');
    signal     din_tb : std_logic_vector(31 downto 0) := (others => '0');
begin
    dut : entity work.riscv
        port map(
            clk     =>     clk_tb,
            we      =>      we_tb,
            adr_re1 => adr_re1_tb,
            adr_re2 => adr_re2_tb,
            adr_we  =>  adr_we_tb,
            dout1   =>   dout1_tb,
            dout2   =>   dout2_tb,
            din     =>     din_tb
        );

    clk_tb <= not clk_tb after 10 ns;
    stimulus : process
        begin
            we_tb <= '1';

            adr_we_tb <= "00000";
            din_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 32));
            wait until rising_edge(clk_tb);

            wait for 1 ns;
            adr_re1_tb <= "00000";
            assert dout1_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(0, 32)) report "x0 test fail" severity error;

            for i in 0 to 31 loop
                adr_re1_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                adr_re2_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                adr_we_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                din_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 32));
                wait until rising_edge(clk_tb);
            end loop;

            we_tb <= '0';
            adr_we_tb <= (others => '0');
            
            din_tb <= (others => '0');

            for i in 0 to 31 loop
                adr_re1_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                adr_re2_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                wait for 1 ns;
                assert dout1_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(i, 32)) report "fail" severity error;
                assert dout2_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(i, 32)) report "fail" severity error;
            end loop;
            wait until rising_edge(clk_tb);
            report "all tests done";
            std.env.stop;
        end process stimulus;
end architecture sim;