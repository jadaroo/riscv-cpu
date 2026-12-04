library IEEE; 
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use ieee.std_logic_textio.all;
use std.textio.all;

entity datapath is
    port(
        clk : in std_logic;
        we : in STD_LOGIC;
        adr : in STD_LOGIC_VECTOR(31 downto 0);
        write_data : in STD_LOGIC_VECTOR(31 downto 0);
        read_data : out std_logic_vector(31 downto 0)
    );
end entity datapath;

architecture RTL of datapath is
    type mem_array is array (63 downto 0) of STD_LOGIC_VECTOR(31 downto 0);
    signal mem : mem_array := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                mem(TO_INTEGER(UNSIGNED(adr(7 downto 2)))) <= write_data;
            end if;
        end if;
    end process;

    read_data <= mem(TO_INTEGER(UNSIGNED(adr(7 downto 2))));
end architecture RTL;

