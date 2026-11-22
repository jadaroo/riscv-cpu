library IEEE; 
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity ram_array is
  port(clk:  in  STD_LOGIC;                      -- clock
	    re:   in  STD_LOGIC;       
      we : in STD_LOGIC;               -- read enable
      adr:  in  STD_LOGIC_VECTOR(3 downto 0);   -- address bus width 3 = 8 addresses
      dout: out STD_LOGIC_VECTOR(7 downto 0);
      din : in std_logic_vector(7 downto 0)
    ); -- data output width 16 bits
end;

architecture synth of ram_array is
  type mem_array is array (15 downto 0) of STD_LOGIC_VECTOR (7 downto 0);
    signal mem: mem_array := (others => (others => '0'));
begin
	process(clk)
	begin
		if (rising_edge(clk)) then
      if (we = '1' and re = '0') then
        mem(TO_INTEGER(UNSIGNED(adr))) <= din;
			elsif (re = '1' and we = '0') then
				dout <= mem(to_integer(unsigned(adr)));
			else
				dout <= (others => 'Z'); -- Disable output when not reading
			end if;
		end if;
	end process;
end;