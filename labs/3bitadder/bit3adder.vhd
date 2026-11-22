library ieee; use ieee.std_logic_1164.all;

entity bit3adder is
    port(a, b : in STD_LOGIC_VECTOR(2 downto 0);
         s : out STD_LOGIC_VECTOR(2 downto 0);
         cout: out STD_LOGIC);
end;

architecture RTL of bit3adder is
    signal cout0, cout1: STD_LOGIC;
begin
    fullbitadder0 : entity work.fulladder
        port map(
            a    => a(0),
            b    => b(0),
            cin  => '0',
            s    => s(0),
            cout => cout0
        );
    
    fullbitadder1 : entity work.fulladder
        port map(
            a    => a(1),
            b    => b(1),
            cin  => cout0,
            s    => s(1),
            cout => cout1
        );
    
    fullbitadder2 : entity work.fulladder
        port map(
            a    => a(2),
            b    => b(2),
            cin  => cout1,
            s    => s(2),
            cout => cout
        );
    
end architecture RTL;
