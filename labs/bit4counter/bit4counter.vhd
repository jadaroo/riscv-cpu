library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bit4counter is
    port(
        clk : in std_logic;
        rst : in std_logic;
        en : in STD_LOGIC;
        count : out std_logic_vector(3 downto 0)
    );
end entity bit4counter;

architecture RTL of bit4counter is
    signal count_state : unsigned(3 downto 0) := (others => '0');
begin
    process(clk, rst)
        begin
            if rst = '1' then
                count_state <= (others => '0');
            elsif rising_edge(clk) then
                if en = '1' then
                    count_state <= count_state + 1;
                end if;
            end if;
    end process;
    count <= STD_LOGIC_VECTOR(count_state);
end architecture RTL;