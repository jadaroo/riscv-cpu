library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity datapath is
    port(
        clk : in std_logic;
        instr : in std_logic_vector(31 downto 0);
        alu_control : in std_logic_vector(3 downto 0);
        immSrc : in std_logic_vector(2 downto 0);
        zero : out STD_LOGIC;
        alu_src : in STD_LOGIC;
        alu_res : out std_logic_vector(31 downto 0);
        write_data : out std_logic_vector(31 downto 0);
        byte_en : out std_logic_vector(3 downto 0);
        datamemory_out : in std_logic_vector(31 downto 0);
        res_src : in std_logic_vector(1 downto 0);
        pc : out std_logic_vector(31 downto 0);
        pcSrc : in std_logic;
        pc_rst : in STD_LOGIC;
        regfile_we : in std_logic;
        jalr_src : in std_logic;
        src_a : in std_logic_vector(1 downto 0)
    );
end entity datapath;

architecture RTL of datapath is
    signal dout1   : std_logic_vector(31 downto 0);
    signal dout2   : std_logic_vector(31 downto 0);
    signal res_src_out    : std_logic_vector(31 downto 0);

    signal final_a : std_logic_vector(31 downto 0);
    signal alu_mux_out       : std_logic_vector(31 downto 0);

    signal imm     : std_logic_vector(31 downto 0);
    signal data_out : std_logic_vector(31 downto 0);

    signal pc_datapath : STD_LOGIC_VECTOR(31 downto 0);
    signal pcp4 : std_logic_vector(31 downto 0);
    signal pcTarget : std_logic_vector(31 downto 0);
    signal pcNext : std_logic_vector(31 downto 0);
    signal jalr_mux_out : std_logic_vector(31 downto 0);
    signal jalr_flag : std_logic;

    signal alu_out : std_logic_vector(31 downto 0);
begin
    regfile_inst : entity work.regfile
        port map(
            clk     => clk,
            we      => regfile_we,
            adr_re1 => instr(19 downto 15),
            adr_re2 => instr(24 downto 20),
            adr_we  => instr(11 downto 7),
            dout1   => dout1,
            dout2   => dout2,
            din     => res_src_out
        );
    
    alusrcmux_inst : entity work.alusrcmux
        port map(
            r       => dout2,
            i       => imm,
            alu_src => alu_src,
            b       => alu_mux_out
        );
    
    alu_inst : entity work.alu
        port map(
            a           => final_a,
            b           => alu_mux_out,
            alu_control => alu_control,
            z           => zero,
            res         => alu_out
        );
    
    extender_inst : entity work.immextender
        port map(
            instr  => instr,
            imm    => imm,
            immSrc => immSrc
        );
    
    storeunit_inst : entity work.storeunit
        port map(
            wd       => dout2,
            alu_res  => alu_out,
            func3    => instr(14 downto 12),
            data_out => write_data,
            byte_en  => byte_en
        );
    
    loadextender_inst : entity work.loadextender
        port map(
            func3     => instr(14 downto 12),
            alu_res   => alu_out,
            read_data => datamemory_out,
            data_out  => data_out
        );

    pcplus4_inst : entity work.pcplus4
        port map(
            pc   => pc_datapath,
            pcp4 => pcp4
        );
    
    pctarget_inst : entity work.pctarget
        port map(
            pc       => jalr_mux_out,
            immExt   => imm,
            pcTarget => pcTarget,
            jalr_flag => jalr_flag
        );
    
    pcnext_inst : entity work.pcnext
        port map(
            pcTarget => pcTarget,
            pcplus4  => pcp4,
            pcSrc    => pcSrc,
            pcNext   => pcNext
        );
    
    pc_inst : entity work.pc
        port map(
            clk     => clk,
            pc_next => pcNext,
            pc_out  => pc_datapath,
            rst     => pc_rst
        );

    ressrcmux_inst : entity work.ressrcmux
        port map(
            res_src => res_src,
            alu_res => alu_out,
            rd      => data_out,
            pc4     => pcp4,
            wd      => res_src_out
        );

    jalrmux_inst : entity work.jalrmux
        port map(
            pc       => pc_datapath,
            rd1      => dout1,
            jalr_src => jalr_src,
            jalr_flag => jalr_flag,
            pc_final => jalr_mux_out
        );

    auipcmux_inst : entity work.auipcmux
        port map(
            src_a   => src_a,
            rd1     => dout1,
            pc_auipc_in => pc_datapath,
            final_a => final_a
        );

    alu_res <= alu_out;
    pc <= pc_datapath;

end architecture RTL;
