library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity displays is
    port(
        clk : in std_logic;
        seg_we : in std_logic;
        write_data : in std_logic_vector(31 downto 0);
        seg_cmd : in std_logic_vector(1 downto 0);
        pins_h : out std_logic_vector(23 downto 0);
        pins_l : out std_logic_vector(23 downto 0);
        seg_rd : out std_logic_vector(31 downto 0)
    );
end entity displays;

architecture RTL of displays is
    signal out_h : std_logic_vector(31 downto 0) := (others => '1');
    signal out_l : std_logic_vector(31 downto 0) := (others => '1');
begin
    process(clk)
    begin
        if rising_edge(clk) then            
            if seg_we = '1' then
                if seg_cmd = "00" then
                    out_l <= write_data;
                elsif seg_cmd = "01" then
                    out_h <= write_data;
                end if;
            end if;
        end if;
    end process;

    process(all)
    begin
        pins_h <= out_h(23 downto 0);
        pins_l <= out_l(23 downto 0);
        
        if seg_cmd = "00" then
            seg_rd <= out_l;
        elsif seg_cmd = "01" then
            seg_rd <= out_h;
        else
            seg_rd <= (others => '0');
        end if;
    end process;

end architecture RTL;
