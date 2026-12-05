library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity storeunit is
    port(
        wd : in std_logic_vector(31 downto 0);
        alu_res : in std_logic_vector(31 downto 0);
        func3 : in std_logic_vector(2 downto 0);
        data_out : out std_logic_vector(31 downto 0);
        byte_en : out STD_LOGIC_VECTOR(3 downto 0)
    );
end entity storeunit;

architecture RTL of storeunit is
begin
    process(wd, alu_res, func3)
        begin
            data_out <= (others => '0');
            byte_en <= (others => '0');

        case func3 is
            when "000" => --sb
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out(7 downto 0) <= wd(7 downto 0);
                        byte_en(0) <= '1';
                    when "01" =>
                        data_out(15 downto 8) <= wd(7 downto 0);
                        byte_en(1) <= '1';
                    when "10" =>
                        data_out(23 downto 16) <= wd(7 downto 0);
                        byte_en(2) <= '1';
                    when "11" =>
                        data_out(31 downto 24) <= wd(7 downto 0);
                        byte_en(3) <= '1';
                    when others => null;
                end case;

            when "010" => --sw
                data_out <= wd;
                byte_en <= "1111";
            
            when "001" => --sh
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out(15 downto 0) <= wd(15 downto 0);
                        byte_en <= "0011";
                    when "10" =>
                        data_out(31 downto 16) <= wd(15 downto 0);
                        byte_en <= "1100";
                    when others => null;
                end case;
            
            when others => null;
        end case;  
    end process;  
end architecture RTL;
