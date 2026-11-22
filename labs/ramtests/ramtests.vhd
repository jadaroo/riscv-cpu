library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity ramtests is

	generic (
		addr_width : positive := 4;
		data_width : positive := 8);

	port (
		clk        : in STD_LOGIC; -- clock
		re         : in STD_LOGIC; -- read enable
		we         : in std_logic; -- write enable
		read_addr  : in STD_LOGIC_VECTOR(addr_width-1 downto 0);
		write_addr : in STD_LOGIC_VECTOR(addr_width-1 downto 0);
		din        : in std_logic_vector(data_width-1 downto 0);
		dout       : out STD_LOGIC_VECTOR(data_width-1 downto 0));
end;

architecture synth of ramtests is

	type mem_array is array (0 to (2**addr_width - 1)) of STD_LOGIC_VECTOR(data_width-1 downto 0);

	signal mem : mem_array;

begin

	process (clk)
	begin

		if (rising_edge(clk)) then

			if we = '1' then

				mem(to_integer(unsigned(write_addr))) <= din;

			end if;

		end if;

	end process;

	dout <= mem(to_integer(unsigned(read_addr))) when re = '1' else (others => 'Z'); -- Disable output when not reading

end;