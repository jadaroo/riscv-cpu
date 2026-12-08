library IEEE; 
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use ieee.std_logic_textio.all;
use std.textio.all;

entity instr_memory is
  port(
       adr:  in  STD_LOGIC_VECTOR(31 downto 0);
       instr_out: out STD_LOGIC_VECTOR(31 downto 0));
end;

architecture synth of instr_memory is
  type mem_array is array (63 downto 0) of STD_LOGIC_VECTOR (31 downto 0);

  impure function init_rom(file_name : string) return mem_array is
    file f : text open READ_MODE is file_name;
    variable l : line;
    variable i : integer := 0;
    variable mem : mem_array := (others => (others => '0'));

    begin
      for j in mem'range loop
        if(not endfile(f)) then
          readline(f, l);
          hread(l, mem(i));
          i := i + 1;
        end if;
      end loop;
      return mem;
    end function;

    -- cpu/prog.hex: Quartus reads it from cpu/quartus/, GHDL from cpu/sim_build/
    signal mem : mem_array := init_rom("../prog.hex");
begin
	instr_out <= mem(TO_INTEGER(SHIFT_RIGHT(UNSIGNED(adr), 2)(5 downto 0)));
end;