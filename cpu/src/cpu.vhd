library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity cpu is
    port(
        clk : in std_logic;
        rst : in std_logic
    );
end entity cpu;

architecture RTL of cpu is
    signal instr : std_logic_vector(31 downto 0);
    signal pc : std_logic_vector(31 downto 0);
    signal mem_write : STD_LOGIC;
    signal alu_res : std_logic_vector(31 downto 0);
    signal datamemory_in : std_logic_vector(31 downto 0);
    signal datamemory_out : std_logic_vector(31 downto 0);
    signal byte_en : std_logic_vector(3 downto 0);
begin
    instr_memory_inst : entity work.instr_memory
        port map(
            adr       => pc,
            instr_out => instr
        );

    datamemory_inst : entity work.datamemory
        port map(
            clk        => clk,
            we         => mem_write,
            adr        => alu_res,
            write_data => datamemory_in,
            read_data  => datamemory_out,
            byte_en    => byte_en
        );

    core_inst : entity work.core
        port map(
            instr          => instr,
            clk            => clk,
            alu_res        => alu_res,
            wd             => datamemory_in,
            byte_en        => byte_en,
            datamemory_out => datamemory_out,
            pc             => pc,
            pc_rst         => rst,
            mw             => mem_write
        );
    
end architecture RTL;
