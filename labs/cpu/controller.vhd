library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity controller is
    port(
        instr : in std_logic_vector(31 downto 0);
        zero : in STD_LOGIC;
        rw : out std_logic;
        alu_op : out std_logic_vector(3 downto 0);
        alu_src : out std_logic;
        immSrc : out STD_LOGIC_VECTOR(2 downto 0);
        res_src : out STD_LOGIC_VECTOR(1 downto 0);
        mem_write : out STD_LOGIC;
        pcSrc : out std_logic;
        jalr_src : out std_logic;
        src_a : out std_logic_vector(1 downto 0)
    );
end entity controller;

architecture RTL of controller is
    signal branch : STD_LOGIC;
begin
    controlUnit_inst : entity work.controlUnit
        port map(
            instr     => instr,
            rw        => rw,
            alu_op    => alu_op,
            alu_src   => alu_src,
            immSrc    => immSrc,
            res_src   => res_src,
            mem_write => mem_write,
            branch    => branch,
            jalr_src  => jalr_src,
            src_a     => src_a
        );
    
        pcSrc <= '1' when branch = '1' and
        ((
        zero = '1'  
        and instr(14 downto 12) = "000") --beq

        or (
        zero = '0'  
        and instr(14 downto 12) = "001") --bne

        or (
        zero = '0'  
        and instr(14 downto 12) = "100" --blt
        )

        or(
        zero = '1'  
        and instr(14 downto 12) = "101" --bge
        )

        or(
        zero = '0'  
        and instr(14 downto 12) = "110" --bltu
        )

        or(
        zero = '1'  
        and instr(14 downto 12) = "111" --bgeu
        )
        
        or(
        instr(6 downto 0) = "1101111" --jal
        )
        
        or(
        instr(6 downto 0) = "1100111" --jalr
        and instr(14 downto 12) = "000"
        ))

        else '0';

end architecture RTL;

