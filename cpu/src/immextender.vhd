library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity immextender is
    port(
        instr : in std_logic_vector(31 downto 0);
        imm : out std_logic_vector(31 downto 0);
        immSrc : in std_logic_vector(2 downto 0)
    );
end entity immextender;

architecture RTL of immextender is
begin
    process(instr, immSrc)
    begin
        case immSrc is
            when "000" => 
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31 downto 20)), 32));
            when "010" =>
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31) & instr(7) & instr(30 downto 25) & instr(11 downto 8) & '0'), 32));
            when "001" => 
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31 downto 25) & instr(11 downto 7)), 32));
            when "011" =>
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31) & instr(19 downto 12) & instr(20) & instr(30 downto 21) & '0'), 32));
            when "100" =>
                imm <= instr(31 downto 12) & "000000000000";
            when others =>
                imm <= (others => '0');
        end case;
    end process ;
    
end architecture RTL;

