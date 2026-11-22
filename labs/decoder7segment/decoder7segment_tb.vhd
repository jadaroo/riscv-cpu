library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder7segment_tb is
end entity decoder7segment_tb;

architecture sim of decoder7segment_tb is
    signal a_tb, b_tb  : std_logic_vector(2 downto 0);
    signal segments_tb : std_logic_vector(7 downto 0);

    -- expected patterns for sums 0..14
    -- bit 7 = dp, bits 6..0 = g f e d c b a, active-low (0 = on)
    type pattern_array is array (0 to 14) of std_logic_vector(7 downto 0);
    constant expected : pattern_array := (
        "11000000",  -- 0
        "11111001",  -- 1
        "10100100",  -- 2
        "10110000",  -- 3
        "10011001",  -- 4
        "10010010",  -- 5
        "00000010",  -- 6, dp on
        "11111000",  -- 7
        "10000000",  -- 8
        "00011000",  -- 9, dp on
        "10001000",  -- A
        "00000011",  -- b, dp on
        "01000110",  -- C, dp on
        "00100001",  -- d, dp on
        "10000110"   -- E
    );
begin
    dut : entity work.decoder7segment
        port map(
            segments => segments_tb,
            a_input  => a_tb,
            b_input  => b_tb
        );

    stimulus : process
    begin
        for i in 0 to 7 loop
            for j in 0 to 7 loop
                a_tb <= std_logic_vector(to_unsigned(i, 3));
                b_tb <= std_logic_vector(to_unsigned(j, 3));
                wait for 10 ns;

                assert segments_tb = expected(i + j)
                    report "fail: " & integer'image(i) & " + " & integer'image(j)
                         & " = " & integer'image(i + j)
                    severity error;
            end loop;
        end loop;

        report "all tests done";
        wait;
    end process stimulus;
end architecture sim;