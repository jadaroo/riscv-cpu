library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adrDecoder is
    port(
        mem_write : in std_logic;
        adr_decoder_in : in std_logic_vector(31 downto 0);
        res_src : in std_logic_vector(1 downto 0);
        we_datamem : out std_logic;
        we_mmio_gpio : out std_logic;
        we_mmio_uart : out std_logic;
        re_uart : out std_logic;
        rdSel : out std_logic_vector(2 downto 0);
        gpio_cmd : out std_logic_vector(1 downto 0);
        uart_cmd : out std_logic_vector(1 downto 0);
        seg_cmd : out std_logic_vector(1 downto 0);
        seg_we : out std_logic
    );
end entity adrDecoder;

architecture RTL of adrDecoder is
begin
    process(mem_write, adr_decoder_in, res_src)
        begin
            we_datamem <= '0';
            we_mmio_gpio <= '0';
            we_mmio_uart <= '0';
            seg_we <= '0';
            rdSel <= "000";
            re_uart <= '0';
            gpio_cmd <= (others => '0');
            uart_cmd <= (others => '0');
            seg_cmd <= (others => '0');

            case adr_decoder_in(31 downto 11) is
                when x"FFFFF" & '1' =>
                    case adr_decoder_in(10 downto 8) is
                        when "111" => --gpio
                            rdSel <= "001";
                            if mem_write = '1' then
                                we_mmio_gpio <= '1';
                            end if;
                            gpio_cmd <= adr_decoder_in(3 downto 2);

                        when "101" => --uart
                            uart_cmd <= adr_decoder_in(3 downto 2);
                            rdSel <= "010";
                            if mem_write = '1' then
                                we_mmio_uart <= '1';
                            end if;

                            if res_src = "01" then --lw
                                re_uart <= '1';
                            end if;

                        when "100" => --7segments
                            seg_cmd <= adr_decoder_in(3 downto 2);
                            rdSel <= "100";
                            if mem_write = '1' then
                                seg_we <= '1';
                            end if;
                
                        when others => null;
                    end case;
                        
                when others => 
                    if mem_write = '1' then
                        we_datamem <= '1';
                    end if;
            end case;
            
    end process;
end architecture RTL;
