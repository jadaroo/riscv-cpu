-- Testbench used by run.sh: runs prog.hex for CYCLES clock cycles after
-- reset, then prints the PC and all 32 registers so run.sh can show them
-- and check the "# expect:" line of the program.
--
-- It does not read the register file directly (its type is private to
-- regfile.vhd). Instead it watches the write port of regfile_inst
-- (we, adr_we, din) on every rising edge and keeps its own copy of the
-- registers, following the same rule as regfile.vhd.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_report is
    generic(CYCLES : natural := 10000);
end entity;

architecture sim of tb_report is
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
        alias rw     is <<signal .tb_report.dut.core_inst.datapath_inst.regfile_inst.we     : std_logic>>;
        alias adr_we is <<signal .tb_report.dut.core_inst.datapath_inst.regfile_inst.adr_we : std_logic_vector(4 downto 0)>>;
        alias wd     is <<signal .tb_report.dut.core_inst.datapath_inst.regfile_inst.din    : std_logic_vector(31 downto 0)>>;
        alias pc     is <<signal .tb_report.dut.pc : std_logic_vector(31 downto 0)>>;
        type reg_copy is array (0 to 31) of std_logic_vector(31 downto 0);
        variable regs  : reg_copy := (others => (others => '0'));
        variable count : natural := 0;
    begin
        while count < CYCLES loop
            wait until rising_edge(clk);
            -- at this point the signals still hold the values being written
            if rw = '1' and adr_we /= "00000" then
                regs(to_integer(unsigned(adr_we))) := wd;
            end if;
            if rst = '0' then
                count := count + 1;
            end if;
        end loop;

        report "DONE pc=" & to_hstring(pc) & " cycles=" & integer'image(CYCLES);
        for i in 0 to 31 loop
            report "REG " & integer'image(i) & " " & to_hstring(regs(i));
        end loop;
        std.env.stop;
    end process sim;
end architecture;
