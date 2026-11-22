library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    port(
        a : in STD_LOGIC_VECTOR(31 downto 0);
        b : in std_logic_vector(31 downto 0);
        alu_control : in std_logic_vector(3 downto 0);
        z : out std_logic;
        res : out std_logic_vector(31 downto 0)
    );
end entity alu;

architecture RTL of alu is
    signal r : std_logic_vector(31 downto 0) := (others => '0');
begin
    process(a, b, alu_control)
    begin
        case alu_control is
            when "0000" => r <= STD_LOGIC_VECTOR(UNSIGNED(a) + UNSIGNED(b));
            when "1000" => r <= STD_LOGIC_VECTOR(UNSIGNED(a) - UNSIGNED(b));
            when "0111" => r <= a and b;
            when "0110" => r <= a or b;
            when "0001" => r <= STD_LOGIC_VECTOR(SHIFT_LEFT(UNSIGNED(a), TO_INTEGER(UNSIGNED(b(4 downto 0)))));
            when "0101" => r <= STD_LOGIC_VECTOR(SHIFT_RIGHT(UNSIGNED(a), TO_INTEGER(UNSIGNED(b(4 downto 0)))));
            when "1101" => r <= STD_LOGIC_VECTOR(SHIFT_RIGHT(SIGNED(a), TO_INTEGER(UNSIGNED(b(4 downto 0)))));
            when "0011" => 
                if UNSIGNED(a) < UNSIGNED(b) then
                    r <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 32));
                else
                    r <= (others => '0');
                end if;
            when "0100" => r <= a xor b;
            when "0010" =>
                if SIGNED(a) < SIGNED(b) then
                    r <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 32));
                else
                    r <= (others => '0');
                end if;
            when others => r <= (others => '0');
        end case;
    end process;

    res <= r;
    z <= '1' when r = STD_LOGIC_VECTOR(TO_UNSIGNED(0, 32)) else '0';
end architecture RTL;
