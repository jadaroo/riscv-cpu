library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ressrcmux is
    port(
        res_src : in std_logic_vector(1 downto 0);
        alu_res : in std_logic_vector(31 downto 0);
        rd : in std_logic_vector(31 downto 0); 
        pc4 : in std_logic_vector(31 downto 0);
        csr_out : in std_logic_vector(31 downto 0);
        wd : out std_logic_vector(31 downto 0)
    );
end entity ressrcmux;

architecture RTL of ressrcmux is
begin
    process(res_src, alu_res, rd, pc4)
        begin
            case res_src is
                when "00" =>
                    wd <= alu_res;
                when "10" =>
                    wd <= pc4; 
                when "01" =>
                    wd <= rd;        
                when "11" =>
                    wd <= csr_out;
                when others =>
                    wd <= (others => '0');
            end case;
    end process;
end architecture RTL;

