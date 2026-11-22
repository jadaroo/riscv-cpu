library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscvalu is
    port(
        clk : in STD_LOGIC;
        instr : in std_logic_vector(31 downto 0);
        z : out std_logic;
        alu_res : out std_logic_vector(31 downto 0);
        dout : out std_logic_vector(31 downto 0)
    );
end entity riscvalu;

architecture RTL of riscvalu is
    signal data : std_logic_vector(31 downto 0) := (others => '0');
    signal dout1 : std_logic_vector(31 downto 0) := (others => '0');
    signal dout2 : std_logic_vector(31 downto 0) := (others => '0');
    signal rw : std_logic := '0';
    signal alu_op : std_logic_vector(3 downto 0) := (others => '0');
    signal alu_src : std_logic := '0';
    signal adr_we : std_logic_vector(4 downto 0) := (others => '0');
    signal adr_re1 : std_logic_vector(4 downto 0) := (others => '0');
    signal adr_re2 : std_logic_vector(4 downto 0) := (others => '0');
    signal imm : std_logic_vector(31 downto 0) := (others => '0');
    signal final_data : std_logic_vector(31 downto 0) := (others => '0');
begin
    Riscv : entity work.riscv
        port map(
            clk     => clk,
            we      => rw,
            adr_re1 => adr_re1,
            adr_re2 => adr_re2,
            adr_we  => adr_we,
            dout1   => dout1,
            dout2   => dout2,
            din     => data
        );
    
    Alu : entity work.alu
        port map(
            a           => dout1,
            b           => final_data,
            alu_control => alu_op,
            z           => z,
            res           => data
        );

    Rtype : entity work.rtype
        port map(
            instr  => instr,
            rw     => rw,
            alu_op => alu_op,
            alu_src => alu_src
        );

    Mux : entity work.alusrcmux
        port map(
            r       => dout2,
            i       => imm,
            alu_src => alu_src,
            b       => final_data
        );

    Extender : entity work.extender
        port map(
            instr => instr,
            imm   => imm
        );

    process(all)
    begin
        adr_we <= instr(11 downto 7);
        adr_re1 <= instr(19 downto 15);
        adr_re2 <= instr(24 downto 20);
    end process;

    alu_res <= data;
    dout <= dout1;
    
end architecture RTL;