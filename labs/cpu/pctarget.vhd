library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pctarget is
    port(
        pc : in std_logic_vector(31 downto 0);
        immExt : in std_logic_vector(31 downto 0);
        pcTarget : out std_logic_vector(31 downto 0);
        jalr_flag : in std_logic
    );
end entity pctarget;

architecture RTL of pctarget is
    signal res : std_logic_vector(31 downto 0);
begin
    res <= STD_LOGIC_VECTOR(UNSIGNED(pc) + UNSIGNED(immExt));

    process(pc, immExt, jalr_flag, res)
        begin
            if jalr_flag = '0' then
                pcTarget <= res;
            else
                pcTarget <= res(31 downto 1) & '0';
            end if;
    end process;
end architecture RTL;