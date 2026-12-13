library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gpio is
    port(
        clk : in std_logic;
        gpio_we : in std_logic;
        write_data : in std_logic_vector(31 downto 0);
        gpio_cmd : in std_logic_vector(1 downto 0);
        pins : inout std_logic_vector(31 downto 0);
        gpio_rd : out std_logic_vector(31 downto 0)
    );
end entity gpio;

architecture RTL of gpio is
    signal out_reg : std_logic_vector(31 downto 0) := (others => '0');
    signal dir_reg : std_logic_vector(31 downto 0) := (others => '0');
    signal sync : std_logic_vector(31 downto 0) := (others => '0');
    signal sync_pins : std_logic_vector(31 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            sync <= pins;
            sync_pins <= sync;

            if gpio_we = '1' then
                case gpio_cmd is
                    when "01" => --gpio out
                        out_reg <= write_data;
                    when "10" => --gpio dir
                        dir_reg <= write_data;
                    when others => null;
                end case;
            end if;
        end if;
    end process;

    process(all)
    begin
        case gpio_cmd is
            when "01" =>
                gpio_rd <= out_reg;
            when "10" =>
                gpio_rd <= dir_reg;
            when "00" =>
                gpio_rd <= sync_pins;
            when others => gpio_rd <= (others => '0');
        end case;
    end process;

    process(all)
    begin
        for i in 0 to 31 loop
            if dir_reg(i) = '1' then
                pins(i) <= out_reg(i);
            else
                pins(i) <= 'Z';
            end if;
        end loop;
    end process;

end architecture RTL;
