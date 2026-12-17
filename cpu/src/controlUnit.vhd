library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity controlUnit is
    port(
        instr : in std_logic_vector(31 downto 0);
        rw : out std_logic;
        alu_op : out std_logic_vector(3 downto 0);
        alu_src : out std_logic;
        immSrc : out STD_LOGIC_VECTOR(2 downto 0);
        res_src : out STD_LOGIC_VECTOR(1 downto 0);
        mem_write : out STD_LOGIC;
        branch : out std_logic;
        jalr_src : out std_logic;
        src_a : out std_logic_vector(1 downto 0);
        csr_op : out std_logic_vector(1 downto 0);
        csr_src : out std_logic;
        csr_we : out std_logic;
        csr_uimm : out std_logic_vector(4 downto 0);
        is_mret : out std_logic
    );
end entity controlUnit;

architecture RTL of controlUnit is

begin
    process(instr)
        begin
            alu_op <= "0000";
            rw <= '0';
            alu_src <= '0';
            immSrc <= "000";
            res_src <= "00";
            mem_write <= '0';
            branch <= '0';
            jalr_src <= '0';
            src_a <= "00";
            csr_op <= "00";
            csr_we <= '0';
            csr_src <= '0';
            is_mret <= '0';
            csr_uimm <= (others => '0');

            case instr(6 downto 0) is
                when "0110011" =>
                    case instr(31 downto 25) is
                        when "0000000" =>
                            case instr(14 downto 12) is
                                when "000" => alu_op <= "0000"; rw <= '1'; --add
                                when "001" => alu_op <= "0001"; rw <= '1'; --sll
                                when "010" => alu_op <= "0010"; rw <= '1'; --slt
                                when "011" => alu_op <= "0011"; rw <= '1'; --sltu
                                when "100" => alu_op <= "0100"; rw <= '1'; --xor
                                when "101" => alu_op <= "0101"; rw <= '1'; --srl
                                when "110" => alu_op <= "0110"; rw <= '1'; --or
                                when "111" => alu_op <= "0111"; rw <= '1'; --and
                                when others => null;
                            end case;
                
                        when "0100000" =>
                            case instr(14 downto 12) is
                                when "000" => alu_op <= "1000"; rw <= '1'; --sub
                                when "101" => alu_op <= "1101"; rw <= '1'; --sra

                                when others => null;
                            end case;

                        when others =>  
                            rw <= '0';
                    end case;
                
                when "0010011" =>
                    case instr(14 downto 12) is
                        when "000" => alu_op <= "0000"; rw <= '1'; alu_src <= '1'; --addi
                        when "001" => 
                            if instr(31 downto 25) = "0000000" then
                                alu_op <= "0001"; --slli
                                rw <= '1';
                                alu_src <= '1';
                            end if;
                        when "010" => alu_op <= "0010"; rw <= '1'; alu_src <= '1'; --slti
                        when "011" => alu_op <= "0011"; rw <= '1'; alu_src <= '1'; --sltiu
                        when "100" => alu_op <= "0100"; rw <= '1'; alu_src <= '1'; --xori
                        when "101" => 
                            case instr(31 downto 25) is
                                when "0000000" =>
                                    alu_op <= "0101"; --srli
                                    rw <= '1';
                                    alu_src <= '1';
                                when "0100000" =>
                                    alu_op <= "1101"; --srai
                                    rw <= '1';
                                    alu_src <= '1';
                                when others => null;
                            end case;
                        when "110" => alu_op <= "0110"; rw <= '1'; alu_src <= '1'; --ori
                        when "111" => alu_op <= "0111"; rw <= '1'; alu_src <= '1'; --andi

                        when others => null;
                        end case;

                when "1100011" => --b
                    case instr(14 downto 12) is
                        when "000" => --beq
                            alu_op <= "1000"; 
                            immSrc <= "010";
                            branch <= '1';

                        when "001" => --bne
                            alu_op <= "1000"; 
                            immSrc <= "010";
                            branch <= '1';

                        when "100" => --blt
                            alu_op <= "0010";
                            immSrc <= "010";
                            branch <= '1';

                        when "101" => --bge
                            alu_op <= "0010";
                            immSrc <= "010";
                            branch <= '1';

                        when "110" => --bltu
                            alu_op <= "0011";
                            immSrc <= "010";
                            branch <= '1';

                        when "111" => --bgeu
                            alu_op <= "0011";
                            immSrc <= "010";
                            branch <= '1';
    
                        when others => null;
                    end case;
                        
                when "0000011" => --l
                    case instr(14 downto 12) is
                        when "010" | "000" | "001" | "100" | "101" =>
                            alu_op <= "0000";
                            rw <= '1';
                            alu_src <= '1';
                            immSrc <= "000";
                            res_src <= "01";                        

                        when others => null;
                        end case;                


                when "0100011" => --s
                    case instr(14 downto 12) is
                        when "010" | "000" | "001"=>
                            alu_op <= "0000";
                            alu_src <= '1';
                            immSrc <= "001";
                            mem_write <= '1';
                        when others => null;
                        end case;

                when "1101111" => --jal
                    alu_op <= "0000";
                    rw <= '1';
                    alu_src <= '1';
                    immSrc <= "011";
                    branch <= '1';
                    res_src <= "10";

                when "1100111" => --jalr
                    case instr(14 downto 12) is
                        when "000" =>
                            alu_op <= "0000";
                            rw <= '1';
                            alu_src <= '1';
                            immSrc <= "000";
                            branch <= '1';
                            res_src <= "10";
                            jalr_src <= '1';

                        when others => null;
                    end case;
                
                when "0110111" => --lui
                    alu_op <= "0000";
                    rw <= '1';
                    alu_src <= '1';
                    immSrc <= "100";
                    res_src <= "00";
                    src_a <= "01";

                when "0010111" => --auipc
                    alu_op <= "0000";
                    rw <= '1';
                    alu_src <= '1';
                    immSrc <= "100";
                    res_src <= "00";
                    src_a <= "10";

                when "1110011" => --csr
                    csr_op <= instr(13 downto 12);
                    csr_src <= instr(14); --rs or uimm
                    csr_uimm <= instr(19 downto 15);
                    res_src <= "11";
                    if instr(13 downto 12) /= "00" then --csr instruction
                        rw <= '1';
                        if (instr(13 downto 12) = "01" or instr(19 downto 15) /= "00000") then --csrrw
                            csr_we <= '1';
                        end if;
                    elsif instr(14 downto 12) = "000" and instr(31 downto 20) = x"302" then --mret
                        is_mret <= '1';                
                    end if;

                when others => null;
            end case;
    end process ;
end architecture RTL;

