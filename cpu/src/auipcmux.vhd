library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity auipcmux is
    port(
        src_a : in std_logic_vector(1 downto 0);
        rd1 : in std_logic_vector(31 downto 0);
        pc_auipc_in : in STD_LOGIC_VECTOR(31 downto 0);
        final_a : out std_logic_vector(31 downto 0)
    );
end entity auipcmux;

architecture RTL of auipcmux is
begin
    process(src_a, rd1, pc_auipc_in)
    begin
        if src_a = "00" then
            final_a <= rd1;
        elsif src_a = "01" then
            final_a <= (others => '0');
        elsif src_a = "10" then
            final_a <= pc_auipc_in;
        else
            final_a <= (others => '0');
        end if;
    end process;
end architecture RTL;
