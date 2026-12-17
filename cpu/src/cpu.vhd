library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity cpu is
    port(
        clk : in std_logic;
        rst : in std_logic;
        rdSelMuxOut_cpu : out std_logic_vector(31 downto 0);
        pins : inout std_logic_vector(31 downto 0);
        seg_l : out std_logic_vector(23 downto 0);
        seg_h : out std_logic_vector(23 downto 0)
    );
end entity cpu;

architecture RTL of cpu is
    signal instr : std_logic_vector(31 downto 0);
    signal pc : std_logic_vector(31 downto 0);
    signal mem_write : STD_LOGIC;
    signal alu_res : std_logic_vector(31 downto 0);
    signal datamemory_out : std_logic_vector(31 downto 0);
    signal byte_en : std_logic_vector(3 downto 0);
    signal res_src : std_logic_vector(1 downto 0);
    signal we_datamem : std_logic;
    signal we_mmio_gpio : STD_LOGIC;
    signal we_mmio_uart : STD_LOGIC;
    signal re_uart : std_logic;
    signal rdSel : std_logic_vector(2 downto 0);
    signal rdSelMuxOut : std_logic_vector(31 downto 0);  
    signal gpio_out : std_logic_vector(31 downto 0);
    signal uart_out : STD_LOGIC_VECTOR(31 downto 0);
    signal gpio_cmd : std_logic_vector(1 downto 0);
    signal uart_cmd : std_logic_vector(1 downto 0);
    signal core_wd : std_logic_vector(31 downto 0);
    signal seg_cmd : std_logic_vector(1 downto 0);
    signal seg_we : STD_LOGIC;
    signal seg_out : std_logic_vector(31 downto 0);
    
begin
    instr_memory_inst : entity work.instr_memory
        port map(
            adr       => pc,
            instr_out => instr
        );

    datamemory_inst : entity work.datamemory
        port map(
            clk        => clk,
            we         => we_datamem,
            adr        => alu_res,
            write_data => core_wd,
            read_data  => datamemory_out,
            byte_en    => byte_en
        );
    
    rdSelMux_inst : entity work.rdSelMux
        port map(
            rdSel          => rdSel,
            datamemory_out => datamemory_out,
            gpio_out       => gpio_out,
            uart_out       => uart_out,
            seg_out        => seg_out,
            rdSelMuxOut    => rdSelMuxOut
        );

    gpio_inst : entity work.gpio
        port map(
            clk        => clk,
            gpio_we    => we_mmio_gpio,
            write_data => core_wd,
            gpio_cmd   => gpio_cmd,
            pins       => pins,
            gpio_rd    => gpio_out
        );

    displays_inst : entity work.displays
        port map(
            clk        => clk,
            seg_we     => seg_we,
            write_data => core_wd,
            seg_cmd    => seg_cmd,
            pins_h     => seg_h,
            pins_l     => seg_l,
            seg_rd     => seg_out
        );

    adrDecoder_inst : entity work.adrDecoder
        port map(
            mem_write      => mem_write,
            adr_decoder_in => alu_res,
            res_src        => res_src,
            we_datamem     => we_datamem,
            we_mmio_gpio   => we_mmio_gpio,
            we_mmio_uart   => we_mmio_uart,
            re_uart        => re_uart,
            rdSel          => rdSel,
            gpio_cmd       => gpio_cmd,
            uart_cmd       => uart_cmd,
            seg_cmd        => seg_cmd,
            seg_we         => seg_we
        );

    core_inst : entity work.core
        port map(
            instr          => instr,
            clk            => clk,
            alu_res        => alu_res,
            wd             => core_wd,
            byte_en        => byte_en,
            read_data      => rdSelMuxOut,
            pc             => pc,
            pc_rst         => rst,
            mw             => mem_write,
            res_src        => res_src
        );

    rdSelMuxOut_cpu <= rdSelMuxOut;
    
end architecture RTL;
 