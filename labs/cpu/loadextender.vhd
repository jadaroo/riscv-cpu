library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity loadextender is
    port(
        func3 : in std_logic_vector(2 downto 0);
        alu_res : in std_logic_vector(31 downto 0);
        read_data : in std_logic_vector(31 downto 0);
        data_out : out std_logic_vector(31 downto 0)
    );
end entity loadextender;

architecture RTL of loadextender is

begin
    process(func3, alu_res, read_data)
    begin
        data_out <= (others => '0');

        case func3 is
            when "000" => --lb
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(7 downto 0)), 32));
                    when "01" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(15 downto 8)), 32));
                    when "10" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(23 downto 16)), 32));
                    when "11" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(31 downto 24)), 32));
                    when others => null;
                end case;

            when "010" => --lw
                data_out <= read_data;
            
            when "001" => --lh
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(15 downto 0)), 32));
                    when "10" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(31 downto 16)), 32));
                    when others => null;
                end case;
            
            when "100" => --lbu
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(7 downto 0)), 32));
                    when "01" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(15 downto 8)), 32));
                    when "10" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(23 downto 16)), 32));
                    when "11" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(31 downto 24)), 32));
                    when others => null;
                end case;

            when "101" => --lhu
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(15 downto 0)), 32));
                    when "10" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(31 downto 16)), 32));
                    when others => null;
                end case;
            
            when others => null;
        end case;
    end process;
end architecture RTL;
