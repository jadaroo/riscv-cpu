library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rtype is
    port(
        instr : in std_logic_vector(31 downto 0);
        rw : out std_logic;
        alu_op : out std_logic_vector(3 downto 0);
        alu_src : out std_logic
    );
end entity rtype;

architecture RTL of rtype is

begin
    process(instr)
        begin
            rw <= '0';
            alu_op <= "0000";
            alu_src <= '0';

            case instr(6 downto 0) is
                when "0110011" =>
                    case instr(31 downto 25) is
                        when "0000000" =>
                            case instr(14 downto 12) is
                                when "000" => alu_op <= "0000"; rw <= '1'; alu_src <= '0'; --add
                                when "001" => alu_op <= "0001"; rw <= '1'; alu_src <= '0'; --sll
                                when "010" => alu_op <= "0010"; rw <= '1'; alu_src <= '0'; --slt
                                when "011" => alu_op <= "0011"; rw <= '1'; alu_src <= '0'; --sltu
                                when "100" => alu_op <= "0100"; rw <= '1'; alu_src <= '0'; --xor
                                when "101" => alu_op <= "0101"; rw <= '1'; alu_src <= '0'; --srl
                                when "110" => alu_op <= "0110"; rw <= '1'; alu_src <= '0'; --or
                                when "111" => alu_op <= "0111"; rw <= '1'; alu_src <= '0'; --and
                                when others => 
                                    alu_op <= "0000";
                                    rw <= '0';
                                    alu_src <= '0';
                            end case;
                
                        when "0100000" =>
                            case instr(14 downto 12) is
                                when "000" => alu_op <= "1000"; rw <= '1'; alu_src <= '0'; --sub
                                when "101" => alu_op <= "1101"; rw <= '1'; alu_src <= '0'; --sra

                                when others => 
                                    alu_op <= "0000";
                                    rw <= '0';
                                    alu_src <= '0';
                            end case;

                        when others => 
                            alu_op <= "0000"; 
                            rw <= '0';
                            alu_src <= '0';
                    end case;
                
                when "0010011" =>
                    case instr(14 downto 12) is
                        when "000" => alu_op <= "0000"; rw <= '1'; alu_src <= '1'; --add
                        when "001" => alu_op <= "0001"; rw <= '1'; alu_src <= '1'; --sll
                        when "010" => alu_op <= "0010"; rw <= '1'; alu_src <= '1'; --slt
                        when "011" => alu_op <= "0011"; rw <= '1'; alu_src <= '1'; --sltu
                        when "100" => alu_op <= "0100"; rw <= '1'; alu_src <= '1'; --xori
                        when "101" => alu_op <= "0101"; rw <= '1'; alu_src <= '1'; --srl
                        when "110" => alu_op <= "0110"; rw <= '1'; alu_src <= '1'; --or
                        when "111" => alu_op <= "0111"; rw <= '1'; alu_src <= '1'; --and
                        when others => 
                            alu_op <= "0000";
                            rw <= '0';
                            alu_src <= '0';
                        end case;

                when others => 
                    alu_op <= "0000";
                    rw <= '0';
                    alu_src <= '0';
            end case;
    end process ;
end architecture RTL;

