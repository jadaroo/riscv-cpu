library ieee; use ieee.std_logic_1164.all; use ieee.NUMERIC_STD.all;

entity bit3adder_tb is
end;

architecture sim of bit3adder_tb is
    signal a_tb, b_tb : STD_LOGIC_VECTOR(2 downto 0);
    signal s_tb : STD_LOGIC_VECTOR(2 downto 0);
    signal cout : STD_LOGIC;
begin
    dut : entity work.bit3adder
        port map(
            a    => a_tb,
            b    => b_tb,
            s    => s_tb,
            cout => cout
        );
    
    stimulus : process
    begin 
        for i in 0 to 7 loop
            for j in 0 to 7 loop
                a_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 3));
                b_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(j, 3));
                wait for 10 ns;
                assert (cout & s_tb) = STD_LOGIC_VECTOR(TO_UNSIGNED(i + j, 4))
                    report "fail: n = " & integer'image(i + j)
                    severity error;
            end loop;
        end loop;

        report "all tests done";
        wait;
    end process stimulus;
end;