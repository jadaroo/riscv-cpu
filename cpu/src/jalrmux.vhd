library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity jalrmux is
    port(
        pc : in std_logic_vector(31 downto 0);
        rd1 : in std_logic_vector(31 downto 0);
        jalr_src : in STD_LOGIC;
        jalr_flag : out std_logic;
        pc_final : out std_logic_vector(31 downto 0)
    );
end entity jalrmux;

architecture RTL of jalrmux is
begin
   process(pc, rd1, jalr_src)
    begin
        if jalr_src = '0' then
            jalr_flag <= '0';
            pc_final <= pc;
        else
            jalr_flag <= '1';
            pc_final <= rd1;
        end if;
    end process;
end architecture RTL;
