library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity controlBlock is
    port(
        clk : in STD_LOGIC;
        rst : in STD_LOGIC;
        res : out std_logic_vector(31 downto 0)
    );
end entity controlBlock;

architecture RTL of controlBlock is
    signal rw : std_logic := '0';
    signal mw : STD_LOGIC;

    signal alu_op : std_logic_vector(3 downto 0) := (others => '0');
    signal alu_src : std_logic := '0';
    signal final_alu_b : std_logic_vector(31 downto 0) := (others => '0');
    signal alu_res : std_logic_vector(31 downto 0) := (others => '0');

    signal immSrc : std_logic_vector(1 downto 0);
    signal resSrc : std_logic_vector(1 downto 0);

    signal imm : std_logic_vector(31 downto 0) := (others => '0');

    signal pcSrc : STD_LOGIC;
    signal pc : std_logic_vector(31 downto 0);
    signal pcp4 : std_logic_vector(31 downto 0);
    signal pc_next : std_logic_vector(31 downto 0);
    signal pcTarget : std_logic_vector(31 downto 0);

    signal dout1 : std_logic_vector(31 downto 0) := (others => '0');
    signal dout2 : std_logic_vector(31 downto 0) := (others => '0');
    signal adr_we : std_logic_vector(4 downto 0) := (others => '0');
    signal adr_re1 : std_logic_vector(4 downto 0) := (others => '0');
    signal adr_re2 : std_logic_vector(4 downto 0) := (others => '0');

    signal instr : std_logic_vector(31 downto 0);

    signal datapath_out : std_logic_vector(31 downto 0);
    signal resMuxOut : std_logic_vector(31 downto 0);
    signal zero : STD_LOGIC;
begin
    controlUnit_inst : entity work.controlUnit
        port map(
            instr     => instr,
            rw        => rw,
            alu_op    => alu_op,
            alu_src   => alu_src,
            immSrc    => immSrc,
            res_src   => resSrc,
            mem_write => mw
        );
    
    riscv_inst : entity work.riscv
        port map(
            clk     => clk,
            we      => rw,
            adr_re1 => adr_re1,
            adr_re2 => adr_re2,
            adr_we  => adr_we,
            dout1   => dout1,
            dout2   => dout2,
            din     => resMuxOut
        );
    
    Alu : entity work.alu
        port map(
            a           => dout1,
            b           => final_alu_b,
            alu_control => alu_op,
            z           => zero,
            res         => alu_res
        );

    Mux : entity work.alusrcmux
        port map(
            r       => dout2,
            i       => imm,
            alu_src => alu_src,
            b       => final_alu_b
        );

    Extender : entity work.extender
        port map(
            instr => instr,
            imm   => imm,
            immSrc => immSrc
        );

    pcplus4_inst : entity work.pcplus4
        port map(
            pc   => pc,
            pcp4 => pcp4
        );
    
    pc_inst : entity work.pc
        port map(
            clk     => clk,
            pc_next => pc_next,
            pc_out  => pc,
            rst     => rst
        );

    pcnext_inst : entity work.pcnext
        port map(
            pcTarget => pcTarget,
            pcplus4  => pcp4,
            pcSrc    => pcSrc,
            pcNext   => pc_next
        );

    pctarget_inst : entity work.pctarget
        port map(
            pc       => pc,
            immExt   => imm,
            pcTarget => pcTarget
        );

    instr_memory_inst : entity work.instr_memory
        port map(
            adr       => pc,
            instr_out => instr
        );

    ressrcmux_inst : entity work.ressrcmux
        port map(
            res_src => resSrc,
            alu_res => alu_res,
            rd      => datapath_out,
            pc4     => pcp4,
            wd      => resMuxOut
        );

    datapath_inst : entity work.datapath
        port map(
            clk        => clk,
            we         => mw,
            adr        => alu_res,
            write_data => dout2,
            read_data  => datapath_out
        );

    adr_we <= instr(11 downto 7);
    adr_re1 <= instr(19 downto 15);
    adr_re2 <= instr(24 downto 20);
    res <= resMuxOut;
    pcSrc <= '1' when immSrc = "10" and zero = '1' else '0';
end architecture RTL;