library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity core is
    port(
        instr : in std_logic_vector(31 downto 0);
        clk : in std_logic;
        alu_res : out std_logic_vector(31 downto 0);
        wd : out std_logic_vector(31 downto 0);
        byte_en : out std_logic_vector(3 downto 0);
        read_data      : in std_logic_vector(31 downto 0);
        pc : out std_logic_vector(31 downto 0);
        pc_rst : in STD_LOGIC;
        mw : out STD_LOGIC;
        res_src : out std_logic_vector(1 downto 0)
    );
end entity core;

architecture RTL of core is
    signal rw : STD_LOGIC;
    signal alu_op : std_logic_vector(3 downto 0);
    signal alu_src : STD_LOGIC;
    signal imm_src : STD_LOGIC_VECTOR(2 downto 0);
    signal res_src_core : STD_LOGIC_VECTOR(1 downto 0);
    signal pcSrc : STD_LOGIC;
    signal zero : STD_LOGIC;
    signal jalr_src : std_logic;
    signal src_a : STD_LOGIC_VECTOR(1 downto 0);
begin
    controller_inst : entity work.controller
        port map(
            instr     => instr,
            zero      => zero,
            rw        => rw,
            alu_op    => alu_op,
            alu_src   => alu_src,
            immSrc    => imm_src,
            res_src   => res_src_core,
            mem_write => mw,
            pcSrc     => pcSrc,
            jalr_src  => jalr_src,
            src_a     => src_a
        );

    datapath_inst : entity work.datapath
        port map(
            clk            => clk,
            instr          => instr,
            alu_control    => alu_op,
            immSrc         => imm_src,
            zero           => zero,
            alu_src        => alu_src,
            alu_res        => alu_res,
            write_data     => wd,
            byte_en        => byte_en,
            read_data      => read_data,
            res_src        => res_src_core,
            pc             => pc,
            pcSrc          => pcSrc,
            pc_rst         => pc_rst,
            regfile_we     => rw,
            jalr_src       => jalr_src,
            src_a          => src_a
        );

    res_src <= res_src_core;
end architecture RTL;
