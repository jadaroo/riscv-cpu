library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.MATH_REAL.all;

entity alu_tb is
end entity alu_tb;

architecture sim of alu_tb is
    signal a_tb : std_logic_vector(31 downto 0) := (others => '0');
    signal b_tb : std_logic_vector(31 downto 0) := (others => '0');
    signal alu_control_tb : std_logic_vector(3 downto 0) := (others => '0');
    signal z_tb : STD_LOGIC := '0';
    signal r_tb : std_logic_vector(31 downto 0) := (others => '0');
begin
    dut : entity work.alu
        port map(
            a           => a_tb,
            b           => b_tb,
            alu_control => alu_control_tb,
            z           => z_tb,
            res           => r_tb
        );
    
    stimulus : process
        variable seed1 : positive := 24587;
        variable seed2 : positive := 58109;
        variable r : real;        
        variable hi, lo : integer;
    begin
        for i in 0 to 100000 loop
            UNIFORM(seed1, seed2, r);
            hi := integer(FLOOR(r * 65536.0));
            UNIFORM(seed1, seed2, r);
            lo := integer(FLOOR(r * 65536.0));
            a_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(hi, 16)) & STD_LOGIC_VECTOR(TO_UNSIGNED(lo, 16));

            UNIFORM(seed1, seed2, r);
            hi := integer(FLOOR(r * 65536.0));
            UNIFORM(seed1, seed2, r);
            lo := integer(FLOOR(r * 65536.0));
            b_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(hi, 16)) & STD_LOGIC_VECTOR(TO_UNSIGNED(lo, 16));
            
            alu_control_tb <= "0000";
            wait for 5 ns;
            assert r_tb = std_logic_vector(UNSIGNED(a_tb) + unsigned(b_tb)) report "fail in adding" severity error;

            alu_control_tb <= "1000";
            wait for 5 ns;
            assert r_tb = std_logic_vector(UNSIGNED(a_tb) - unsigned(b_tb)) report "fail in sub" severity error;

            alu_control_tb <= "0111";
            wait for 5 ns;
            assert r_tb = (a_tb and b_tb) report "fail in and" severity error;
            
            alu_control_tb <= "0110";
            wait for 5 ns;
            assert r_tb = (a_tb or b_tb) report "fail in or" severity error;
            
            alu_control_tb <= "0001";
            wait for 5 ns;
            assert r_tb = STD_LOGIC_VECTOR(SHIFT_LEFT(UNSIGNED(a_tb), TO_INTEGER(UNSIGNED(b_tb(4 downto 0))))) report "fail in sll" severity error;
            
            alu_control_tb <= "0101";
            wait for 5 ns;
            assert r_tb = STD_LOGIC_VECTOR(SHIFT_RIGHT(UNSIGNED(a_tb), TO_INTEGER(UNSIGNED(b_tb(4 downto 0))))) report "fail in srl" severity error;
            
            alu_control_tb <= "1101";
            wait for 5 ns;
            assert r_tb = STD_LOGIC_VECTOR(SHIFT_RIGHT(SIGNED(a_tb), TO_INTEGER(UNSIGNED(b_tb(4 downto 0))))) report "fail in sra" severity error;
            
            alu_control_tb <= "0010";
            wait for 5 ns;
            if(SIGNED(a_tb) < SIGNED(b_tb)) then
                assert r_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(1, 32)) report "fail in slt" severity error;
            else 
                assert r_tb = std_logic_vector(TO_UNSIGNED(0, 32)) report "fail in slt" severity error;
            end if;

        end loop;

        a_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(67, 32));
        b_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(67, 32));
        alu_control_tb <= "1000";

        wait for 5 ns;
        assert z_tb = '1' report "fail in z" severity error;
        
        report "all tests done";
        wait;
    end process stimulus;
end architecture sim;

