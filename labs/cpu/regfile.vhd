library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity regfile is
    port(
        clk : in STD_LOGIC;
        we : in STD_LOGIC;
        adr_re1 : in std_logic_vector(4 downto 0);
        adr_re2 : in std_logic_vector(4 downto 0);
        adr_we : in std_logic_vector(4 downto 0);
        dout1 : out std_logic_vector(31 downto 0);
        dout2 : out std_logic_vector(31 downto 0);
        din : in std_logic_vector(31 downto 0)
    );
end entity regfile;

architecture RTL of regfile is
    type mem_array is array (31 downto 0) of std_logic_vector(31 downto 0);
    signal mem : mem_array := (
        others => (others => '0')
    );
begin
    process(clk)
    begin
        if(rising_edge(clk)) then
            if we = '1' and adr_we /= "00000" then
                mem(TO_INTEGER(UNSIGNED(adr_we))) <= din;
            end if;
        end if;
    end process;

    dout1 <= mem(TO_INTEGER(UNSIGNED(adr_re1)));
    dout2 <= mem(TO_INTEGER(UNSIGNED(adr_re2)));
end architecture RTL;
