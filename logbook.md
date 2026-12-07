### title: Logbook Computer Architecture & Synthesis
### author: Dilmukhammed Bergenev, 583528

# Week 1

**3-bit Adder**

Here the implementation of 3-bit Adder. I used the fulladder which was provided in brightspace, then i created the entity for 3-bit Adder, where i use 3 fulladders that have connected Carry out, i have set signals for it: cout0 for wiring the Cout of first fulladder to Cin of the second fulladder and cout1 for Cout of second fulladder to Cin of last one, and the Cout of last one is the Cout for the whole 3-bit adder.

```vhdl

library ieee; use ieee.std_logic_1164.all;

entity bit3adder is
    port(a, b : in STD_LOGIC_VECTOR(2 downto 0);
         s : out STD_LOGIC_VECTOR(2 downto 0);
         cout: out STD_LOGIC);
end;

architecture RTL of bit3adder is
    signal cout0, cout1: STD_LOGIC;
begin
    fullbitadder0 : entity work.fulladder
        port map(
            a    => a(0),
            b    => b(0),
            cin  => '0',
            s    => s(0),
            cout => cout0
        );
    
    fullbitadder1 : entity work.fulladder
        port map(
            a    => a(1),
            b    => b(1),
            cin  => cout0,
            s    => s(1),
            cout => cout1
        );
    
    fullbitadder2 : entity work.fulladder
        port map(
            a    => a(2),
            b    => b(2),
            cin  => cout1,
            s    => s(2),
            cout => cout
        );
    
end architecture RTL;

```

Then i wrote testbench for this program. There are two loops, to check every possible pair of A and B inputs, and in the assert it is checked if the result of adder suits the actual numbers from loop.g

```vhdl

library ieee; use ieee.std_logic_1164.all; use ieee.NUMERIC_STD.all;

entity bit3adder_tb is
end;

architecture sim of bit3adder_tb is
    signal a_tb, b_tb : STD_LOGIC_VECTOR(2 downto 0);
    signal s_tb : STD_LOGIC_VECTOR(2 downto 0);
    signal cout : STD_LOGIC;
begin
    dut : entity work.bit3adder
        port map(
            a    => a_tb,
            b    => b_tb,
            s    => s_tb,
            cout => cout
        );
    
    stimulus : process
    begin 
        for i in 0 to 7 loop
            for j in 0 to 7 loop
                a_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 3));
                b_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(j, 3));
                wait for 10 ns;
                assert (cout & s_tb) = STD_LOGIC_VECTOR(TO_UNSIGNED(i + j, 4))
                    report "fail: n = " & integer'image(i + j)
                    severity error;
            end loop;
        end loop;

        report "all tests done";
        wait;
    end process stimulus;
end;

```

And here is the simulation of this in GTKWAVE.

![](images/screenshot_2026-11-09_19-37-51.png)

The photo of FPGA with led toggle, with first not pressed button KEY0:

![](images/led1.jpg)

And photo after i pressed the button and now it toggled. For the clk i've set pin to push button KEY0 with 3.3 V SCHMITT TRIGGER"

![](images/led2.jpg)

The photo of FPGA with fulladder. I've set switches for bit 0 to 1 and for the Cin to 1 too, so the output gives 0 for the sum and 1 for the Cout.

![](images/fulladder.jpg)

The image with 3bitadder on the FPGA. Here the A is 7 and B is 7, so the output is E in hex.

![](images/3bitadder.jpg)

**2 to 4 decoder**

I wrote tests for the code provided in Brightspace and it works. Here is the code for tests:

```vhdl

library ieee; use ieee.std_logic_1164.all;

entity decoder2_4_tb is
end;

architecture sim of decoder2_4_tb is
    signal a_tb : STD_LOGIC_VECTOR(1 downto 0); 
    signal y_tb : STD_LOGIC_VECTOR(3 downto 0);

begin
    dut : entity work.decoder2_4
        port map(
            a => a_tb,
            y => y_tb
        );

    stimulus : process
    begin
        a_tb <= "00";
        wait for 10 ns;
        assert y_tb = "0001" report "fail a_tb = 00" severity error;
        
        a_tb <= "01";
        wait for 10 ns;
        assert y_tb = "0010" report "fail a_tb = 01" severity error;

        a_tb <= "10";
        wait for 10 ns;
        assert y_tb = "0100" report "fail a_tb = 10" severity error;

        a_tb <= "11";
        wait for 10 ns;
        assert y_tb = "1000" report "fail a_tb = 11" severity error;

        report "all tests done";
        wait;
    end process stimulus;

end architecture sim;

```

And the simulation from GTKWAVE:

![](images/screenshot_2026-11-09_19-51-19.png)

And the picture of decoder on the FPGA. The bits are set 11 so the output is 1000.

![](images/4to2.jpg)

**4 to 1 multiplexer**

For the implementation of 4 to 1 multiplexer i wrote all the cases for each select pair of bits to output the corresponded data input.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mux4to1 is
    port(
        data : in std_logic_vector(3 downto 0);
        slt : in std_logic_vector(1 downto 0);
        y : out std_logic
    );
end entity mux4to1;

architecture RTL of mux4to1 is
    
begin
    process(all)
    begin
        case slt is 
            when "00" => y <= data(0);
            when "01" => y <= data(1);
            when "10" => y <= data(2);
            when "11" => y <= data(3);
            when others => y <= '0';
        end case;
    end process;
end architecture RTL;

```

Also here is the testbench for this. It is loop over all possible data inputs, and for each there is a loop inside for select input and then it is checked if the output signal is equal to the loop value.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mux4to1_tb is
end entity mux4to1_tb;

architecture sim of mux4to1_tb is
    signal data_tb : std_logic_vector(3 downto 0);
    signal slt_tb : std_logic_vector(1 downto 0);
    signal y_tb : std_logic;
begin
    dut : entity work.mux4to1
        port map(
            data => data_tb,
            slt  => slt_tb,
            y    => y_tb
        );
    
    stimulus : process
    begin 
        for i in 0 to 15 loop
            for j in 0 to 3 loop
                data_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 4));
                slt_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(j, 2));
                wait for 10 ns;
                assert y_tb = data_tb(j) report "fail data = " & integer'image(i) severity error;
            end loop;
        end loop;
    
    report "all tests done";
    wait;
    end process stimulus;
end architecture sim;

```

And here is the screenshot from GTKWAVE:

![](images/screenshot_2026-11-09_20-53-30.png)

The image of mux on the FPGA. The data is 1000, i hope you can see that SW5 is on, and the select is 11, so the output shows 1

![](images/mux.jpg)

**7-segment decoder**

For the 7-segment decoder i created an entity for decoding 4 bits to 8 bits output for the 7-segment display, the output includes decimal point to it is 8 bits. And the cases are from 0 to F.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder4to7 is
    port(
        input4bits : in std_logic_vector(3 downto 0);
        out8bits : out std_logic_vector(7 downto 0)
    );
end entity decoder4to7;

architecture RTL of decoder4to7 is
begin
    process(input4bits)
    begin
        case input4bits is
            when "0000" => out8bits <= "11000000";
            when "0001" => out8bits <= "11111001";
            when "0010" => out8bits <= "10100100";
            when "0011" => out8bits <= "10110000";
            when "0100" => out8bits <= "10011001";
            when "0101" => out8bits <= "10010010";
            when "0110" => out8bits <= "00000010";
            when "0111" => out8bits <= "11111000";
            when "1000" => out8bits <= "10000000";
            when "1001" => out8bits <= "00011000";
            when "1010" => out8bits <= "10001000";
            when "1011" => out8bits <= "00000011";
            when "1100" => out8bits <= "01000110";
            when "1101" => out8bits <= "00100001";
            when "1110" => out8bits <= "10000110";
            when "1111" => out8bits <= "10001110";
            when others => out8bits <= "00000000";
        end case;
    end process;
end architecture RTL;

```

Next step is to create entity for the 7-segment decoder itself. It uses the entity which was already created before the 3bitadder and puts its result to the 4 to 8 bits decoder that is shown above.

```vhdl 

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder7segment is
    port(
        segments : out std_logic_vector(7 downto 0);
        a_input : in std_logic_vector(2 downto 0);
        b_input : in std_logic_vector(2 downto 0)
    );
end entity decoder7segment;

architecture RTL of decoder7segment is
    signal s_g : std_logic_vector(2 downto 0);
    signal cout_g : std_logic;
begin
    bit3adder : entity work.bit3adder
        port map(
            a    => a_input,
            b    => b_input,
            s    => s_g,
            cout => cout_g
        );
    
    decoder4to7 : entity work.decoder4to7
        port map(
            input4bits => cout_g & s_g,
            out8bits   => segments
        );
end architecture RTL;

```

The visualization from GTKWAVE:

![](images/screenshot_2026-11-10_15-57-03.png)


The use of it on the FPGA is shown above in the 3bitadder picture.

# Week 2

1. Sequential Circuit Example:

**This design is synchronous** because it uses CLK line and makes actions on rising edges.

**This circuit is sequential** because it stores led_state on which the next state is decided.

**The state signal** needed to store the state of led to toggle it each clk rising edge.

2. **4-bit counter**

For the implementation of 4-bit counter it is checked if the clock reached the rising edge. Then based on the reset and enable "flags" the actions are being made, for storing counter value i use signal with unsigned type. After every edge the count rewritten using counter state.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bit4counter is
    port(
        clk : in std_logic;
        rst : in std_logic;
        en : in STD_LOGIC;
        count : out std_logic_vector(3 downto 0)
    );
end entity bit4counter;

architecture RTL of bit4counter is
    signal count_state : unsigned(3 downto 0) := (others => '0');
begin
    process(clk, rst)
        begin
            if rst then
                count_state <= (others => '0');
            elsif rising_edge(clk) then
                if en = '1' then
                    count_state <= count_state + 1;
                end if;
            end if;
    end process;
    count <= STD_LOGIC_VECTOR(count_state);
end architecture RTL;

```

The tests for this program. 
To test counter the basic loop was created, counter resets after value is equal to 10 by setting reset flag to 1. To test enable switch the enable signal set to 0 when loop reaches 1000 and toggled when 1050, the effect of all this visible on the GTKWAVE visualization. 

![](images/screenshot_2026-11-10_19-21-38.png)

Here it can be seen, that when enable is low the count outputs 0 and when it is returned to 1 the counting process continues. Also the effect of reset switch can be seen here.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity bit4counter_tb is
end entity bit4counter_tb;

architecture sim of bit4counter_tb is
    signal clk_tb : std_logic := '0';
    signal rst_tb : std_logic := '0';
    signal en_tb : std_logic := '1';
    signal count_tb : std_logic_vector(3 downto 0); 
    signal count_state_tb : unsigned(3 downto 0) := "0000";
begin
    dut : entity work.bit4counter
        port map(
            clk   => clk_tb,
            rst   => rst_tb,
            en    => en_tb,
            count => count_tb
        );
    
    clk_tb <= not clk_tb after 10 ns;
    
    stimulus : process
    begin
        for i in 0 to 10000 loop
            wait until rising_edge(clk_tb);
            if en_tb = '1' then
                count_state_tb <= count_state_tb + 1;
            end if;

            if rst_tb = '1' then
                count_state_tb <= (others => '0');
                rst_tb <= '0';
            end if;            

            wait for 1 ns;
            if count_state_tb = 10 then
                rst_tb <= '1';
            end if;

            if i = 1000 then
                en_tb <= '0'; 
            end if;

            if i = 1050 then
                en_tb <= '1';
            end if;

            assert count_tb = STD_LOGIC_VECTOR(count_state_tb) report "fail count_tb = " severity error;
        end loop;
        report "all tests done";
        std.env.stop;
        wait;
    end process stimulus;
end architecture sim;

```

The photos of counter work on the FPGA, on the first picture it can be seen that the 7 segment shows 4. And after the push button was pressed so the output is 7 and the Switches did not change, so the counter worked. The 7 segment decoder which was implemented before was also used.

![](images/counter1.jpg)

![](images/counter2.jpg)

**Rom and ram module**

Question a: the difference between type 1 and 2 is that in type 1 the signal is used for storing register data, and in the second one the variable is used for this. The difference is that when using signal, the value which it has is being read when the rising edge happens and if the new value assigned the result of it will be visible at the next edge. When using the var, it uses blocking assignment, then the new value is visible instantly.

Question b: type 1 and 2 using memory bits and logic elements, while type 3 is only logic elements. Because on this fpga that we use, the memory blocks have the flip flop and after the read address input which only works on clk edge, so it has to be sync to capture it. That is how first and second type work, they take the read address on the clk edge. In the type 3 the memory blocks cannot be used because the addresses go straight to the output and it is async, then the memory is build of flip flops which outputs are available without clk.

Type 1 build:

![](images/screenshot_2026-11-19_14-19-34.png)

Type 2 build.

![](images/screenshot_2026-11-19_14-22-37.png)

Type 3 build.

![](images/screenshot_2026-11-19_14-25-12.png)

The visualization of ROM example given in the brightspace. To check how the visualization of it works i have set values for dout in the example code.

```vhdl

architecture synth of rom_array is
  type mem_array is array (7 downto 0) of STD_LOGIC_VECTOR (15 downto 0);
    signal mem: mem_array := (
        0 => x"AAAA",
        1 => x"BBBB",
        2 => x"EEEE",
        3 => x"FFFF",
        4 => x"CCCC",
        5 => x"1234",
        6 => x"7890",
        7 => x"ABCD"
    );
begin

```

Now the visualization of this can be implemented, here is the code and screenshot from GTKWAVE. For the checking this program the loop for all possible values for adr, so the corresponding adr will show its data in the mem array.

```vhdl 

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rommodule_tb is
end entity rommodule_tb;

architecture sim of rommodule_tb is
    signal clk_tb : STD_LOGIC := '0';
    signal re_tb : STD_LOGIC := '1';
    signal adr_tb : std_logic_vector(2 downto 0) := (others => '0');
    signal dout_tb : std_logic_vector(15 downto 0) := (others => '0');
begin
    dut : entity work.rom_array
        port map(
            clk  => clk_tb,
            re   => re_tb,
            adr  => adr_tb,
            dout => dout_tb
        );

    clk_tb <= not clk_tb after 10 ns; 
    
    stimulus : process
        begin
            for i in 0 to 7 loop
                wait until rising_edge(clk_tb);
                adr_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 3));
            end loop;
            wait until rising_edge(clk_tb);
            std.env.stop;
        end process stimulus;
end architecture sim;

```

![](images/screenshot_2026-11-10_20-44-04.png)

Here it can be seen, that each data element in array is shown related to its adr. Also the first dout is none because before first clk rising edge no adr is set, then it is fine.



In the RAM module implementation, the write enabled port appears and also the data input. Each clk rising edge it checks if re = 1 and we = 0 or opposite, if the we = 1 and re = 0 it writes to the current address data on the din.

```vhdl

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

```

The tests for this module. First it goes through whole memory array and writes data to it, then it again loops and checks if the signal on output of ram module is the same as the calculated in the loop is. In the GTKWAVE visualization it can be seen, that under the address the data output is for the previous address, it happens because the ram samples that address has been changed only at the next rising edge and outputs the data for it on the next one.

![](images/screenshot_2026-11-11_14-21-02.png)

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rammodule_tb is
end entity rammodule_tb;

architecture sim of rammodule_tb is
    signal clk_tb : STD_LOGIC := '0';
    signal re_tb : STD_LOGIC := '1';
    signal we_tb : STD_LOGIC := '0';
    signal adr_tb : std_logic_vector(3 downto 0) := (others => '0');
    signal dout_tb : std_logic_vector(7 downto 0);
    signal din_tb : std_logic_vector(7 downto 0);
begin
    dut : entity work.ram_array
        port map(
            clk  => clk_tb,
            re   => re_tb,
            we   => we_tb,
            adr  => adr_tb,
            dout => dout_tb,
            din  => din_tb
        );

    clk_tb <= not clk_tb after 10 ns;
    stimulus : process
        begin
            we_tb <= '1';
            re_tb <= '0';
            for i in 0 to 15 loop
                adr_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 4));
                din_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(255 - i, 8));
                wait until rising_edge(clk_tb);
            end loop;

            we_tb <= '0';
            re_tb <= '1';

            din_tb <= (others => 'Z');    

            for i in 0 to 15 loop
                adr_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 4));
                wait until rising_edge(clk_tb);
                wait for 1 ns;
                assert dout_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(255 - i, 8)) report "fail" severity error;
            end loop;
            wait until rising_edge(clk_tb);
            report "all tests done";
            std.env.stop;
    end process stimulus;
end architecture sim;

```

**RISC-V register file**

The implementation of RISC-V register file uses 32x32 memory array as mentioned in the task on the Brightspace. The writing depends on the clk and on the write enable signal, also the hardware x0 register is set, so the condition for writing operation is that writing address is not 0, the reading goes without dependency on the clk.
 
```vhdl 

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv is
    port(
        clk : in STD_LOGIC;
        we : in STD_LOGIC;
        adr_re1 : in std_logic_vector(4 downto 0);
        adr_re2 : in std_logic_vector(4 downto 0);
        adr_we : in std_logic_vector(4 downto 0);
        dout1 : out std_logic_vector(31 downto 0);
        dout2 : out std_logic_vector(31 downto 0);
        din : in std_logic_vector(31 downto 0)
    );
end entity riscv;

architecture RTL of riscv is
    type mem_array is array (31 downto 0) of std_logic_vector(31 downto 0);
    signal mem: mem_array := (others => (others => '0'));
begin
    process(clk)
    begin
        if(rising_edge(clk)) then
            if we = '1' and adr_we /= "00000" then
                mem(TO_INTEGER(UNSIGNED(adr_we))) <= din;
            end if;
        end if;
    end process;

    dout1 <= mem(TO_INTEGER(UNSIGNED(adr_re1)));
    dout2 <= mem(TO_INTEGER(UNSIGNED(adr_re2)));
end architecture RTL;

```

For the tests of this, all signals are set 0 as a default value. The x0 register is tested with writing 1 to it in the beginning, waiting for the first clk rising edge so the write is completed and then read the address of x0 register and asserting it is 0. For the writing to all registers there is a loop with waiting for the rising edge of clk because it is synchronous. For the reading, the clk stops and then loop checks in the assertion that each register has the data which was put in the first loop.

The screenshots from GTKWAVE. The test of x0 can be seen in the beginning, then the values are being written to the registers.

![](images/screenshot_2026-11-11_18-35-14.png)

Here is the process of reading the registers:

![](images/screenshot_2026-11-11_18-37-16.png)

```vhdl 

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscv_tb is
end entity riscv_tb;

architecture sim of riscv_tb is
    signal     clk_tb : STD_LOGIC := '0';
    signal      we_tb : STD_LOGIC := '0';
    signal adr_re1_tb : std_logic_vector(4 downto 0) := (others => '0');
    signal adr_re2_tb : std_logic_vector(4 downto 0) := (others => '0');
    signal  adr_we_tb : std_logic_vector(4 downto 0) := (others => '0');
    signal   dout1_tb : std_logic_vector(31 downto 0) := (others => '0');
    signal   dout2_tb : std_logic_vector(31 downto 0) := (others => '0');
    signal     din_tb : std_logic_vector(31 downto 0) := (others => '0');
begin
    dut : entity work.riscv
        port map(
            clk     =>     clk_tb,
            we      =>      we_tb,
            adr_re1 => adr_re1_tb,
            adr_re2 => adr_re2_tb,
            adr_we  =>  adr_we_tb,
            dout1   =>   dout1_tb,
            dout2   =>   dout2_tb,
            din     =>     din_tb
        );

    clk_tb <= not clk_tb after 10 ns;
    stimulus : process
        begin
            we_tb <= '1';

            adr_we_tb <= "00000";
            din_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 32));
            wait until rising_edge(clk_tb);

            wait for 1 ns;
            adr_re1_tb <= "00000";
            assert dout1_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(0, 32)) report "x0 test fail" severity error;

            for i in 0 to 31 loop
                adr_re1_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                adr_re2_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                adr_we_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                din_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 32));
                wait until rising_edge(clk_tb);
            end loop;

            we_tb <= '0';
            adr_we_tb <= (others => '0');
            
            din_tb <= (others => '0');

            for i in 0 to 31 loop
                adr_re1_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                adr_re2_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(i, 5));
                wait for 1 ns;
                assert dout1_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(i, 32)) report "fail" severity error;
                assert dout2_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(i, 32)) report "fail" severity error;
            end loop;
            wait until rising_edge(clk_tb);
            report "all tests done";
            std.env.stop;
        end process stimulus;
end architecture sim;

```

# Week 3

**RISC-V ALU**

For the implementation of RISC-V ALU, i used vhdl functions for the actions of it, the alu_control is in the format of RISC-V. The zero flag and sll, srl, sra, slt are also implemented.


| ALUControl | Operation | funct3 | funct7[5] |
|------------|-----------|--------|-----------|
| `0000`     | ADD       | `000`  | 0         |
| `1000`     | SUB       | `000`  | 1         |
| `0001`     | SLL       | `001`  | 0         |
| `0010`     | SLT       | `010`  | 0         |
| `0011`     | SLTU      | `011`  | 0         |
| `0100`     | XOR       | `100`  | 0         |
| `0101`     | SRL       | `101`  | 0         |
| `1101`     | SRA       | `101`  | 1         |
| `0110`     | OR        | `110`  | 0         |
| `0111`     | AND       | `111`  | 0         |


```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    port(
        a : in STD_LOGIC_VECTOR(31 downto 0);
        b : in std_logic_vector(31 downto 0);
        alu_control : in std_logic_vector(3 downto 0);
        z : out std_logic;
        res : out std_logic_vector(31 downto 0)
    );
end entity alu;

architecture RTL of alu is
    signal r : std_logic_vector(31 downto 0) := (others => '0');
begin
    process(a, b, alu_control)
    begin
        case alu_control is
            when "0000" => r <= STD_LOGIC_VECTOR(UNSIGNED(a) + UNSIGNED(b));
            when "1000" => r <= STD_LOGIC_VECTOR(UNSIGNED(a) - UNSIGNED(b));
            when "0111" => r <= a and b;
            when "0110" => r <= a or b;
            when "0001" => r <= STD_LOGIC_VECTOR(SHIFT_LEFT(UNSIGNED(a), TO_INTEGER(UNSIGNED(b(4 downto 0)))));
            when "0101" => r <= STD_LOGIC_VECTOR(SHIFT_RIGHT(UNSIGNED(a), TO_INTEGER(UNSIGNED(b(4 downto 0)))));
            when "1101" => r <= STD_LOGIC_VECTOR(SHIFT_RIGHT(SIGNED(a), TO_INTEGER(UNSIGNED(b(4 downto 0)))));
            when "0011" => 
                if UNSIGNED(a) < UNSIGNED(b) then
                    r <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 32));
                else
                    r <= (others => '0');
                end if;
            when "0100" => r <= a xor b;
            when "0010" =>
                if SIGNED(a) < SIGNED(b) then
                    r <= STD_LOGIC_VECTOR(TO_UNSIGNED(1, 32));
                else
                    r <= (others => '0');
                end if;
            when others => r <= (others => '0');
        end case;
    end process;

    res <= r;
    z <= '1' when r = STD_LOGIC_VECTOR(TO_UNSIGNED(0, 32)) else '0';
end architecture RTL;

```

The more important part are the tests. For generating random values, the UNIFORM was used. The for loop goes 100`000 times over all instructions and asserts if the result from ALU entity is the actual result which is made in the testbench itself. In the end Zero flag is also checked.

The screenshot from GTKWAVE:

![](images/screenshot_2026-11-15_20-30-46.png)

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.MATH_REAL.all;

entity alu_tb is
end entity alu_tb;

architecture sim of alu_tb is
    signal a_tb : std_logic_vector(31 downto 0) := (others => '0');
    signal b_tb : std_logic_vector(31 downto 0) := (others => '0');
    signal alu_control_tb : std_logic_vector(3 downto 0) := (others => '0');
    signal z_tb : STD_LOGIC := '0';
    signal r_tb : std_logic_vector(31 downto 0) := (others => '0');
begin
    dut : entity work.alu
        port map(
            a           => a_tb,
            b           => b_tb,
            alu_control => alu_control_tb,
            z           => z_tb,
            res           => r_tb
        );
    
    stimulus : process
        variable seed1 : positive := 24587;
        variable seed2 : positive := 58109;
        variable r : real;        
        variable hi, lo : integer;
    begin
        for i in 0 to 100000 loop
            UNIFORM(seed1, seed2, r);
            hi := integer(FLOOR(r * 65536.0));
            UNIFORM(seed1, seed2, r);
            lo := integer(FLOOR(r * 65536.0));
            a_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(hi, 16)) & STD_LOGIC_VECTOR(TO_UNSIGNED(lo, 16));

            UNIFORM(seed1, seed2, r);
            hi := integer(FLOOR(r * 65536.0));
            UNIFORM(seed1, seed2, r);
            lo := integer(FLOOR(r * 65536.0));
            b_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(hi, 16)) & STD_LOGIC_VECTOR(TO_UNSIGNED(lo, 16));
            
            alu_control_tb <= "0000";
            wait for 5 ns;
            assert r_tb = std_logic_vector(UNSIGNED(a_tb) + unsigned(b_tb)) report "fail in adding" severity error;

            alu_control_tb <= "1000";
            wait for 5 ns;
            assert r_tb = std_logic_vector(UNSIGNED(a_tb) - unsigned(b_tb)) report "fail in sub" severity error;

            alu_control_tb <= "0111";
            wait for 5 ns;
            assert r_tb = (a_tb and b_tb) report "fail in and" severity error;
            
            alu_control_tb <= "0110";
            wait for 5 ns;
            assert r_tb = (a_tb or b_tb) report "fail in or" severity error;
            
            alu_control_tb <= "0001";
            wait for 5 ns;
            assert r_tb = STD_LOGIC_VECTOR(SHIFT_LEFT(UNSIGNED(a_tb), TO_INTEGER(UNSIGNED(b_tb(4 downto 0))))) report "fail in sll" severity error;
            
            alu_control_tb <= "0101";
            wait for 5 ns;
            assert r_tb = STD_LOGIC_VECTOR(SHIFT_RIGHT(UNSIGNED(a_tb), TO_INTEGER(UNSIGNED(b_tb(4 downto 0))))) report "fail in srl" severity error;
            
            alu_control_tb <= "1101";
            wait for 5 ns;
            assert r_tb = STD_LOGIC_VECTOR(SHIFT_RIGHT(SIGNED(a_tb), TO_INTEGER(UNSIGNED(b_tb(4 downto 0))))) report "fail in sra" severity error;
            
            alu_control_tb <= "0010";
            wait for 5 ns;
            if(SIGNED(a_tb) < SIGNED(b_tb)) then
                assert r_tb = STD_LOGIC_VECTOR(TO_UNSIGNED(1, 32)) report "fail in slt" severity error;
            else 
                assert r_tb = std_logic_vector(TO_UNSIGNED(0, 32)) report "fail in slt" severity error;
            end if;

        end loop;

        a_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(67, 32));
        b_tb <= STD_LOGIC_VECTOR(TO_UNSIGNED(67, 32));
        alu_control_tb <= "1000";

        wait for 5 ns;
        assert z_tb = '1' report "fail in z" severity error;
        
        report "all tests done";
        wait;
    end process stimulus;
end architecture sim;

```

# Week 4

The implementation of R and I type instructions with the instruction and the alu control, also alu src used for the I type instructions to set flag to 1.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rtype is
    port(
        instr : in std_logic_vector(31 downto 0);
        rw : out std_logic;
        alu_op : out std_logic_vector(3 downto 0);
        alu_src : out std_logic
    );
end entity rtype;

architecture RTL of rtype is

begin
    process(instr)
        begin
            rw <= '0';
            alu_op <= "0000";
            alu_src <= '0';

            case instr(6 downto 0) is
                when "0110011" =>
                    case instr(31 downto 25) is
                        when "0000000" =>
                            case instr(14 downto 12) is
                                when "000" => alu_op <= "0000"; rw <= '1'; alu_src <= '0'; --add
                                when "001" => alu_op <= "0001"; rw <= '1'; alu_src <= '0'; --sll
                                when "010" => alu_op <= "0010"; rw <= '1'; alu_src <= '0'; --slt
                                when "011" => alu_op <= "0011"; rw <= '1'; alu_src <= '0'; --sltu
                                when "100" => alu_op <= "0100"; rw <= '1'; alu_src <= '0'; --xor
                                when "101" => alu_op <= "0101"; rw <= '1'; alu_src <= '0'; --srl
                                when "110" => alu_op <= "0110"; rw <= '1'; alu_src <= '0'; --or
                                when "111" => alu_op <= "0111"; rw <= '1'; alu_src <= '0'; --and
                                when others => 
                                    alu_op <= "0000";
                                    rw <= '0';
                                    alu_src <= '0';
                            end case;
                
                        when "0100000" =>
                            case instr(14 downto 12) is
                                when "000" => alu_op <= "1000"; rw <= '1'; alu_src <= '0'; --sub
                                when "101" => alu_op <= "1101"; rw <= '1'; alu_src <= '0'; --sra

                                when others => 
                                    alu_op <= "0000";
                                    rw <= '0';
                                    alu_src <= '0';
                            end case;

                        when others => 
                            alu_op <= "0000"; 
                            rw <= '0';
                            alu_src <= '0';
                    end case;
                
                when "0010011" =>
                    case instr(14 downto 12) is
                        when "000" => alu_op <= "0000"; rw <= '1'; alu_src <= '1'; --add
                        when "001" => alu_op <= "0001"; rw <= '1'; alu_src <= '1'; --sll
                        when "010" => alu_op <= "0010"; rw <= '1'; alu_src <= '1'; --slt
                        when "011" => alu_op <= "0011"; rw <= '1'; alu_src <= '1'; --sltu
                        when "100" => alu_op <= "0100"; rw <= '1'; alu_src <= '1'; --xori
                        when "101" => alu_op <= "0101"; rw <= '1'; alu_src <= '1'; --srl
                        when "110" => alu_op <= "0110"; rw <= '1'; alu_src <= '1'; --or
                        when "111" => alu_op <= "0111"; rw <= '1'; alu_src <= '1'; --and
                        when others => 
                            alu_op <= "0000";
                            rw <= '0';
                            alu_src <= '0';
                        end case;

                when others => 
                    alu_op <= "0000";
                    rw <= '0';
                    alu_src <= '0';
            end case;
    end process ;
end architecture RTL;

```

Also since IMM in the instruction is 12 bit, it is needed to convert it to 32 bits, since it is the the format of Reg file. It just takes instruction and gives the IMM in 32 bits as an output.

```vhdl 

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity extender is
    port(
        instr : in std_logic_vector(31 downto 0);
        imm : out std_logic_vector(31 downto 0)
    );
end entity extender;

architecture RTL of extender is
begin
    process(instr)
    begin
        imm <= STD_LOGIC_VECTOR(TO_SIGNED(TO_INTEGER(SIGNED(instr(31 downto 20))), 32));
    end process ;
    
end architecture RTL;

```

The next step is to use the ALU mux for using the R and I type instructions. It takes the register value and IMM which was converted to 32 bits with the extender and the ALU SRC which was generated with the Instruction file. The output is the reg value or the IMM depending on the ALU SRC, 0 stands for the reg and 1 for the IMM.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alusrcmux is
    port(
        r : in STD_LOGIC_VECTOR(31 downto 0);
        i : in std_logic_vector(31 downto 0);
        alu_src : in std_logic;
        b : out std_logic_vector(31 downto 0)
    );
end entity alusrcmux;

architecture RTL of alusrcmux is
    
begin
    process(alu_src, i, r)
    begin
        if (alu_src = '0') then
            b <= r;
        else 
            b <= i;
        end if;
    end process;   
end architecture RTL;

```

Final step is to combine all this in the main entity RISCV + ALU. The inputs of it are instruction, clk, z for the zero flag, alu res and dout for the tests. All other needed ports for entities are realized by signals.

1. The RISCV entity.

- Uses the clk.
- The we which is connected to the rw from the Instruction Controller entity
- Address 1 and 2 and write address, by the signals which are set in the process using the instruction
- Dout 1 and 2 as the value of first and second register address
- Data input that is the result of the ALU

2. The ALU entity itself
- Always takes dout of the first reg address as the first argument, and second argument is the output from the ALU mux
- Alu op is the output of the Instruction Controller file
- Z for the zero flag
- The res goes to data signal, for the riscv data input

3. The rtype entity, i.e Instruction Controller
- Takes the instruction as the input
- Sets the rw flag if the instruction was valid and action should be made
- The ALU opcode and the src, the opcode then goes to the alu itself, the src goes to the mux

4. Mux entity 
- Takes the data output of the second register address
- Takes the converted IMM with extender
- Takes alu src from the instruction controller
- Gives final data which goes to alu entity ad the second argument

5. Extender
- Well, just for the extraction of the imm from the instruction

Finally, the main progress which takes the addresses from the instruction.

```vhdl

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

```

The testbench for the final program for every instruction. It checks the result of the ALU and also the reading of the first reg address.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity riscvalu_tb is
end entity riscvalu_tb;

architecture sim of riscvalu_tb is
    signal clk : STD_LOGIC := '0'; 
    signal instr : std_logic_vector(31 downto 0) := (others => '0');
    signal z : std_logic := '0';
    signal rs1_val : std_logic_vector(31 downto 0);
    signal alu_res : std_logic_vector(31 downto 0);
begin
    dut : entity work.riscvalu
        port map(
            clk   => clk,
            instr => instr,
            z     => z,
            dout => rs1_val,
            alu_res => alu_res
        );

    clk <= not clk after 10 ns;
    stimulus : process
    begin
        -- addi x6, x0, 5     x6 = 5
        instr <= x"00500313";
        wait for 5 ns;
        assert alu_res = x"00000005" report "addi x6, x0, 5: alu_res fail" severity error;
        wait for 15 ns;
 
        -- addi x7, x6, -2    x7 = 5 + (-2) = 3; rs1_val = 5 proves x6 was written
        instr <= x"FFE30393";
        wait for 5 ns;
        assert alu_res = x"00000003" report "addi x7, x6, -2: alu_res fail" severity error;
        assert rs1_val = x"00000005" report "addi x7, x6, -2: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- addi x8, x0, -8    x8 = -8
        instr <= x"FF800413";
        wait for 5 ns;
        assert alu_res = x"FFFFFFF8" report "addi x8, x0, -8: alu_res fail" severity error;
        wait for 15 ns;
 
        -- add  x10, x6, x7   5 + 3
        instr <= x"00730533";
        wait for 5 ns;
        assert alu_res = x"00000008" report "add x10, x6, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- sub  x11, x6, x7   5 - 3
        instr <= x"407305B3";
        wait for 5 ns;
        assert alu_res = x"00000002" report "sub x11, x6, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- sll  x12, x6, x7   5 << 3 = 40
        instr <= x"00731633";
        wait for 5 ns;
        assert alu_res = x"00000028" report "sll x12, x6, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- slt  x13, x6, x7   5 < 3 ? no
        instr <= x"007326B3";
        wait for 5 ns;
        assert alu_res = x"00000000" report "slt x13, x6, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- slt  x14, x8, x7   -8 < 3 ? yes (signed)
        instr <= x"00742733";
        wait for 5 ns;
        assert alu_res = x"00000001" report "slt x14, x8, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- sltu x15, x8, x7   0xFFFFFFF8 < 3 ? no (unsigned)
        instr <= x"007437B3";
        wait for 5 ns;
        assert alu_res = x"00000000" report "sltu x15, x8, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- xor  x16, x6, x7   0101 ^ 0011 = 0110
        instr <= x"00734833";
        wait for 5 ns;
        assert alu_res = x"00000006" report "xor x16, x6, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- srl  x17, x8, x7   -8 >> 3, fills with 0
        instr <= x"007458B3";
        wait for 5 ns;
        assert alu_res = x"1FFFFFFF" report "srl x17, x8, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- sra  x18, x8, x7   -8 >> 3 = -1, fills with sign bit
        instr <= x"40745933";
        wait for 5 ns;
        assert alu_res = x"FFFFFFFF" report "sra x18, x8, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- or   x19, x6, x7   0101 | 0011 = 0111
        instr <= x"007369B3";
        wait for 5 ns;
        assert alu_res = x"00000007" report "or x19, x6, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- and  x20, x6, x7   0101 & 0011 = 0001
        instr <= x"00737A33";
        wait for 5 ns;
        assert alu_res = x"00000001" report "and x20, x6, x7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- addi x21, x6, -3   5 + (-3)
        instr <= x"FFD30A93";
        wait for 5 ns;
        assert alu_res = x"00000002" report "addi x21, x6, -3: alu_res fail" severity error;
        wait for 15 ns;
 
        -- sub  x22, x6, x6   5 - 5 = 0, z must be '1'
        instr <= x"40630B33";
        wait for 5 ns;
        assert alu_res = x"00000000" report "sub x22, x6, x6: alu_res fail" severity error;
        assert z = '1' report "sub x22, x6, x6: z fail" severity error;
        wait for 15 ns;
 
        -- addi x0, x0, 7     ALU computes 7, but x0 must NOT be written
        instr <= x"00700013";
        wait for 5 ns;
        assert alu_res = x"00000007" report "addi x0, x0, 7: alu_res fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x7, x0    x7 should hold 3
        instr <= x"00038033";
        wait for 5 ns;
        assert rs1_val = x"00000003" report "add x0, x7, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x8, x0    x8 should hold -8
        instr <= x"00040033";
        wait for 5 ns;
        assert rs1_val = x"FFFFFFF8" report "add x0, x8, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x10, x0   x10 should hold 8
        instr <= x"00050033";
        wait for 5 ns;
        assert rs1_val = x"00000008" report "add x0, x10, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x11, x0   x11 should hold 2
        instr <= x"00058033";
        wait for 5 ns;
        assert rs1_val = x"00000002" report "add x0, x11, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x12, x0   x12 should hold 40
        instr <= x"00060033";
        wait for 5 ns;
        assert rs1_val = x"00000028" report "add x0, x12, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x13, x0   x13 should hold 0
        instr <= x"00068033";
        wait for 5 ns;
        assert rs1_val = x"00000000" report "add x0, x13, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x14, x0   x14 should hold 1
        instr <= x"00070033";
        wait for 5 ns;
        assert rs1_val = x"00000001" report "add x0, x14, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x15, x0   x15 should hold 0
        instr <= x"00078033";
        wait for 5 ns;
        assert rs1_val = x"00000000" report "add x0, x15, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x16, x0   x16 should hold 6
        instr <= x"00080033";
        wait for 5 ns;
        assert rs1_val = x"00000006" report "add x0, x16, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x17, x0   x17 should hold 536870911
        instr <= x"00088033";
        wait for 5 ns;
        assert rs1_val = x"1FFFFFFF" report "add x0, x17, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x18, x0   x18 should hold -1
        instr <= x"00090033";
        wait for 5 ns;
        assert rs1_val = x"FFFFFFFF" report "add x0, x18, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x19, x0   x19 should hold 7
        instr <= x"00098033";
        wait for 5 ns;
        assert rs1_val = x"00000007" report "add x0, x19, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x20, x0   x20 should hold 1
        instr <= x"000A0033";
        wait for 5 ns;
        assert rs1_val = x"00000001" report "add x0, x20, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x21, x0   x21 should hold 2
        instr <= x"000A8033";
        wait for 5 ns;
        assert rs1_val = x"00000002" report "add x0, x21, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x22, x0   x22 should hold 0
        instr <= x"000B0033";
        wait for 5 ns;
        assert rs1_val = x"00000000" report "add x0, x22, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        -- add  x0, x0, x0    x0 must still be 0
        instr <= x"00000033";
        wait for 5 ns;
        assert rs1_val = x"00000000" report "add x0, x0, x0: rs1_val fail" severity error;
        wait for 15 ns;
 
        report "all tests done";
        std.env.stop;
    end process stimulus;
end architecture sim;

```

The screenshot for the tests from GTKWAVE.

![](images/screenshot_2026-11-17_19-17-39.png)

# Week 5

In this week the PC was implemented together with instruction memory block and the beq instruction

First, let's look at the instruction memory block. It is an memory block which stores 64 32 bit instructions. The array is being initialized with the impure function init_rom, it is impure because it works with variables and things outside of its scope. Its work is to basically read the file with instructions and put it into mem array which will be returned in the end, the program file is the file where each line is one instruction. Also, the adr input is divided by 4, in the end, because the inputs from the pc count each instruction as 4 bytes. Dividing is shifting the value right by 2.

For now, the file is prog.hex in the same directory as the project.

```vhdl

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

    signal mem : mem_array := init_rom("prog.hex");
begin
	instr_out <= mem(TO_INTEGER(SHIFT_RIGHT(UNSIGNED(adr), 2)(5 downto 0)));
end;

```

The next step is program counter itself, its job is to change pc out on the clk, it is connected with PcPlus4 the block which just adds 4 to the pc input, which then goes to the pc next in the pc counter. However for the beq instructions, the next pc and pc target entities also needed, to count the the next pc index from the imm. Also, the controlUnit block updated, the case for the beq instruction was added, also new output for the immSrc appeared, it is needed for the imm extender, since the bits of imm are in different position in the beq instruction, the alu control is just the substuction and if zero flag is set then the condition is true for the branching. And also, the project naming changed, for better architecture.

Here is updated controlUnit block.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity controlUnit is
    port(
        instr : in std_logic_vector(31 downto 0);
        rw : out std_logic;
        alu_op : out std_logic_vector(3 downto 0);
        alu_src : out std_logic;
        immSrc : out STD_LOGIC_VECTOR(1 downto 0)
    );
end entity controlUnit;

architecture RTL of controlUnit is

begin
    process(instr)
        begin
            rw <= '0';
            alu_op <= "0000";
            alu_src <= '0';

            case instr(6 downto 0) is
                when "0110011" =>
                    case instr(31 downto 25) is
                        when "0000000" =>
                            case instr(14 downto 12) is
                                when "000" => alu_op <= "0000"; rw <= '1'; alu_src <= '0'; immSrc <= "00"; --add
                                when "001" => alu_op <= "0001"; rw <= '1'; alu_src <= '0'; immSrc <= "00";--sll
                                when "010" => alu_op <= "0010"; rw <= '1'; alu_src <= '0'; immSrc <= "00";--slt
                                when "011" => alu_op <= "0011"; rw <= '1'; alu_src <= '0'; immSrc <= "00";--sltu
                                when "100" => alu_op <= "0100"; rw <= '1'; alu_src <= '0'; immSrc <= "00";--xor
                                when "101" => alu_op <= "0101"; rw <= '1'; alu_src <= '0'; immSrc <= "00";--srl
                                when "110" => alu_op <= "0110"; rw <= '1'; alu_src <= '0'; immSrc <= "00";--or
                                when "111" => alu_op <= "0111"; rw <= '1'; alu_src <= '0'; immSrc <= "00";--and
                                when others => 
                                    alu_op <= "0000";
                                    rw <= '0';
                                    alu_src <= '0';
                                    immSrc <= "00";
                            end case;
                
                        when "0100000" =>
                            case instr(14 downto 12) is
                                when "000" => alu_op <= "1000"; rw <= '1'; alu_src <= '0'; immSrc <= "00"; --sub
                                when "101" => alu_op <= "1101"; rw <= '1'; alu_src <= '0'; immSrc <= "00"; --sra

                                when others => 
                                    alu_op <= "0000";
                                    rw <= '0';
                                    alu_src <= '0';
                                    immSrc <= "00";
                            end case;

                        when others => 
                            alu_op <= "0000"; 
                            rw <= '0';
                            alu_src <= '0';
                            immSrc <= "00";
                    end case;
                
                when "0010011" =>
                    case instr(14 downto 12) is
                        when "000" => alu_op <= "0000"; rw <= '1'; alu_src <= '1'; immSrc <= "00"; --add
                        when "001" => alu_op <= "0001"; rw <= '1'; alu_src <= '1'; immSrc <= "00"; --sll
                        when "010" => alu_op <= "0010"; rw <= '1'; alu_src <= '1'; immSrc <= "00"; --slt
                        when "011" => alu_op <= "0011"; rw <= '1'; alu_src <= '1'; immSrc <= "00"; --sltu
                        when "100" => alu_op <= "0100"; rw <= '1'; alu_src <= '1'; immSrc <= "00"; --xori
                        when "101" => alu_op <= "0101"; rw <= '1'; alu_src <= '1'; immSrc <= "00"; --srl
                        when "110" => alu_op <= "0110"; rw <= '1'; alu_src <= '1'; immSrc <= "00"; --or
                        when "111" => alu_op <= "0111"; rw <= '1'; alu_src <= '1'; immSrc <= "00"; --and
                        when others => 
                            alu_op <= "0000";
                            rw <= '0';
                            alu_src <= '0';
                            immSrc <= "00";
                        end case;

                when "1100011" =>
                    case instr(14 downto 12) is
                        when "000" => 
                            alu_op <= "1000"; 
                            rw <= '0';
                            alu_src <= '0';
                            immSrc <= "10";
                        when others =>
                            alu_op <= "0000";
                            rw <= '0';
                            alu_src <= '0';
                            immSrc <= "00";
                        end case;

                when others => 
                    alu_op <= "0000";
                    rw <= '0';
                    alu_src <= '0';
                    immSrc <= "00";
            end case;
    end process ;
end architecture RTL;

```

The updated imm extender to cover the format of beq instruction:

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity extender is
    port(
        instr : in std_logic_vector(31 downto 0);
        imm : out std_logic_vector(31 downto 0);
        immSrc : in std_logic_vector(1 downto 0)
    );
end entity extender;

architecture RTL of extender is
begin
    process(instr, immSrc)
    begin
        case immSrc is
            when "00" => 
                imm <= STD_LOGIC_VECTOR(TO_SIGNED(TO_INTEGER(SIGNED(instr(31 downto 20))), 32));
            when "10" =>
                imm <= STD_LOGIC_VECTOR(TO_SIGNED(TO_INTEGER(SIGNED(instr(31) & instr(7) & instr(30 downto 25) & instr(11 downto 8) & '0')), 32));
            when others => 
                imm <= (others => '0');
        end case;
    end process ;
    
end architecture RTL;

```

The next step is the program counter itself. It contains main pc entity, pcnext, pcplus4, pctarget.

First let's look at the pctarget entity. It is used for calculating next pc, after the imm + pc. Then just sets it to the output.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pctarget is
    port(
        pc : in std_logic_vector(31 downto 0);
        immExt : in std_logic_vector(31 downto 0);
        pcTarget : out std_logic_vector(31 downto 0)
    );
end entity pctarget;

architecture RTL of pctarget is
begin
    pcTarget <= STD_LOGIC_VECTOR(UNSIGNED(pc) + UNSIGNED(immExt));
end architecture RTL;

```

Next entity is psplus4, which just adds 4 to the pc, to get next instruction index.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pcplus4 is
    port(
        pc : in std_logic_vector(31 downto 0);
        pcp4 : out std_logic_vector(31 downto 0) 
    );
end entity pcplus4;

architecture RTL of pcplus4 is
begin
    pcp4 <= STD_LOGIC_VECTOR(UNSIGNED(pc) + 4);
end architecture RTL;

```

And finally all these outputs go to the pc next mux. The pcSrc decides what goes to final pc next. The pcSrc is being set in the main Control Block, it will be shown later. If pcSrc is 0 then the pc next from pcplus4 goes to final pc next, else the pc from pc target goes.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pcnext is
    port(
        pcTarget : in std_logic_vector(31 downto 0);
        pcplus4 : in std_logic_vector(31 downto 0);
        pcSrc : in std_logic;
        pcNext : out std_logic_vector(31 downto 0)
    );
end entity pcnext;

architecture RTL of pcnext is
begin
    pcNext <= pcplus4 when pcSrc = '0' else pcTarget;
end architecture RTL;

```

And finally, the main pc, which just puts new index on the clk and the resets if needed.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pc is
    port(
        clk : in std_logic;
        pc_next : in std_logic_vector(31 downto 0);
        pc_out : out std_logic_vector(31 downto 0);
        rst : in std_logic
    );
end entity pc;

architecture RTL of pc is
begin
    process(clk)
    begin        
        if(rising_edge(clk)) then
            if(rst = '1') then
                pc_out <= (others => '0');
            else
                pc_out <= pc_next;
            end if;
        end if;
    end process;
end architecture RTL;

```

The main entity control block consists clk, reset as inputs to run whole architecture, the res is the result of alu to see in the waveform if the result is correct. It contains al the entities that was explained before, the pcSrc state is decided in it, it checks if the immSrc is correct for the beq and if the zero flag is set, which means that pc next should be the one from pc target.

```vhdl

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
    signal alu_res : std_logic_vector(31 downto 0) := (others => '0');
    signal dout1 : std_logic_vector(31 downto 0) := (others => '0');
    signal dout2 : std_logic_vector(31 downto 0) := (others => '0');
    signal rw : std_logic := '0';
    signal alu_op : std_logic_vector(3 downto 0) := (others => '0');
    signal alu_src : std_logic := '0';
    signal adr_we : std_logic_vector(4 downto 0) := (others => '0');
    signal adr_re1 : std_logic_vector(4 downto 0) := (others => '0');
    signal adr_re2 : std_logic_vector(4 downto 0) := (others => '0');
    signal imm : std_logic_vector(31 downto 0) := (others => '0');
    signal final_alu_b : std_logic_vector(31 downto 0) := (others => '0');
    signal immSrc : std_logic_vector(1 downto 0);
    signal zero : STD_LOGIC;
    signal pcSrc : STD_LOGIC;
    signal pc : std_logic_vector(31 downto 0);
    signal pcp4 : std_logic_vector(31 downto 0);
    signal pc_next : std_logic_vector(31 downto 0);
    signal pc_out : std_logic_vector(31 downto 0);
    signal pcTarget : std_logic_vector(31 downto 0);
    signal instr : std_logic_vector(31 downto 0);
begin
    controlUnit_inst : entity work.controlUnit
        port map(
            instr   => instr,
            rw      => rw,
            alu_op  => alu_op,
            alu_src => alu_src,
            immSrc  => immSrc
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
            din     => alu_res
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

    adr_we <= instr(11 downto 7);
    adr_re1 <= instr(19 downto 15);
    adr_re2 <= instr(24 downto 20);
    res <= alu_res;
    pcSrc <= '1' when immSrc = "10" and zero = '1' else '0';
end architecture RTL;

```

The entity for the test benches, which just sets the clk for the controlBlock, together with reset which is needed in the beginning of every program to clear the pc counter, and the res to check alu results on the waveform. It stops when counter reaches 10000.

```vhdl

library ieee;
use ieee.std_logic_1164.all;

entity tb is
end entity;

architecture sim of tb is
    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal res : std_logic_vector(31 downto 0); 
begin
    dut : entity work.controlBlock port map(
        clk => clk, 
        rst => rst,
        res => res
    );

    clk <= not clk after 5 ns; 
    rst <= '0' after 20 ns;
    sim : process is
        variable count : integer := 0;
    begin
        wait until rising_edge(clk);
        if rst = '0' then
            count := count + 1;
        end if;

        if count = 10000 then
            std.env.stop;
        end if;
    end process sim;       
end architecture;

```

Finally, to test that all this architecture is correct, the assembly program was written, the Fibonacci as the example.

The starting values are stored in x1 and x2, they are 0 and 1 at the start. The register for calculating their sum is x4. The register to store maximum count to check loop condition is x3, the counter is x5. The counter should go till 100 to get 100th value as asked in the brightspace. Loop is just adding x1 and x2 and store in the x4, then the x1 should store x2 and x2 should store new value x4. Then the counter increments, the beq instructions to check if loop ended , the condition is that counter equals to its maximum(100 in this case), then beq x0, x0, loop_start is always true, so it's looping, the loop end needed for hanging after the loop ended.

```riscv

.global _start

.text

_start:
addi x1, x0, 0
addi x2, x0, 1
addi x3, x0, 100
addi x4, x0, 0
addi x5, x0, 1

loop_start:
add x4, x1, x2
add x1, x2, x0
add x2, x4, x0
addi x5, x5, 1
beq x5, x3, loop_end
beq x0, x0, loop_start

loop_end:
beq x0, x0, loop_end

```

To run this the assembly file needs to be compiled to the hex, where every line is one instruction, to do this following commands were used.

```bash
clang --target=riscv32 -march=rv32i -mno-relax -c test.s -o test.o
llvm-objcopy -O binary -j .text test.o test.bin
od -An -v -tx4 -w4 test.bin | tr -d ' ' > prog.hex
```

Then the testbench can be tested with ghdl. The waveform should be used to verify the result is correct.

Also, the 100th number of Fibonacci sequence is 354,224,848,179,261,915,075. This number overflows the register, because it is 32 bits, its maximum is 4,294,967,296. So in the end 3,314,859,971 stored in the register.

![](images/screenshot_2026-12-07_11-25-06.png)

So, the waveform shows that everything is correct.

- add x4, x1, x2 the first 0x00001A6D is the 20th value 6765
- add x1, x2, x0 stores 99th in the x1
- add x2, x4, x0 stores 100th value in the x2
- addi x5, x5, 1 increments the counter, it becomes 100 and the 0x00000064
- beq x5, x3, loop_end checks if equal, gives true then goes to loop end
- beq x0, x0, loop_start

The RTL viewer from quartus.

![](images/screenshot_2026-11-29_19-51-03.png)

# Week 6

For the week 6 the data memory block was implemented, together with lw and sw instructions.

First, the imm extender had to be changed, since the sw instruction has different format for the position of imm.

Here is the updated version.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity extender is
    port(
        instr : in std_logic_vector(31 downto 0);
        imm : out std_logic_vector(31 downto 0);
        immSrc : in std_logic_vector(1 downto 0)
    );
end entity extender;

architecture RTL of extender is
begin
    process(instr, immSrc)
    begin
        case immSrc is
            when "00" => 
                imm <= STD_LOGIC_VECTOR(TO_SIGNED(TO_INTEGER(SIGNED(instr(31 downto 20))), 32));
            when "10" =>
                imm <= STD_LOGIC_VECTOR(TO_SIGNED(TO_INTEGER(SIGNED(instr(31) & instr(7) & instr(30 downto 25) & instr(11 downto 8) & '0')), 32));
            when "01" => 
                imm <= STD_LOGIC_VECTOR(TO_SIGNED(TO_INTEGER(SIGNED(instr(31 downto 25) & instr(11 downto 7))), 32));
            when others =>
                imm <= (others => '0');
        end case;
    end process ;
    
end architecture RTL;

```

Then the control unit block also changed to handle the lw and sw instructions. Also the result src and mem write outputs has to be added to control the data memory block memory enabled flag and the mux for the register file write data input. The alu control is adding because the lw and sw operations add register value with the imm to get the address of the word in the memory.

This block was added to it.

```vhdl

when "0000011" => --lw
  case instr(14 downto 12) is
  when "010" =>
    alu_op <= "0000";
    rw <= '1';
    alu_src <= '1';
    immSrc <= "00";
    res_src <= "01";
  when others =>
      rw <= '0';
  end case;

when "0100011" => --sw
  case instr(14 downto 12) is
    when "010" =>
      alu_op <= "0000";
      rw <= '0';
      alu_src <= '1';
      immSrc <= "01";
      mem_write <= '1';
    when others =>
      rw <= '0';
  end case;

```

So here is the mux for the res src. It takes alu result if the instructions uses alu result to store it in the register file, the data output from the data memory if the instruction is for example lw, to load the data from the memory to the register.

```vhdl 

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ressrcmux is
    port(
        res_src : in std_logic_vector(1 downto 0);
        alu_res : in std_logic_vector(31 downto 0);
        rd : in std_logic_vector(31 downto 0); 
        pc4 : in std_logic_vector(31 downto 0);
        wd : out std_logic_vector(31 downto 0)
    );
end entity ressrcmux;

architecture RTL of ressrcmux is
begin
    process(res_src, alu_res, rd, pc4)
        begin
            case res_src is
                when "00" =>
                    wd <= alu_res;
                when "10" =>
                    wd <= pc4; 
                when "01" =>
                    wd <= rd;        
                when others =>
                    wd <= (others => '0');
            end case;
    end process;
end architecture RTL;

```

And the data memory itself was implemented. It is 62 on 32 ram, with async read and sync write. The adr input also has to be divided by four since the design uses byte addressing.

```vhdl

library IEEE; 
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use ieee.std_logic_textio.all;
use std.textio.all;

entity datapath is
    port(
        clk : in std_logic;
        we : in STD_LOGIC;
        adr : in STD_LOGIC_VECTOR(31 downto 0);
        write_data : in STD_LOGIC_VECTOR(31 downto 0);
        read_data : out std_logic_vector(31 downto 0)
    );
end entity datapath;

architecture RTL of datapath is
    type mem_array is array (63 downto 0) of STD_LOGIC_VECTOR(31 downto 0);
    signal mem : mem_array := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                mem(TO_INTEGER(UNSIGNED(adr(7 downto 2)))) <= write_data;
            end if;
        end if;
    end process;

    read_data <= mem(TO_INTEGER(UNSIGNED(adr(7 downto 2))));
end architecture RTL;

```

So finally new updated control block includes all new entities. The register file data input is now the output of res src mux, and the now the res output is the output of res src mux to see it on the waveform for the tests.

```vhdl 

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

```

For the tests, the same program for finding 20th value of Fibonacci sequence was used, but now the lw is used to store the register value of x2(second number) in word with index 1 (6 + 0 = 6 / 4 = 1) and in the end loop it loads it to the x6 register.

```asm

.global _start

.text

_start:
addi x1, x0, 0
addi x2, x0, 1
addi x3, x0, 20
addi x4, x0, 0
addi x5, x0, 1

loop_start:
add x4, x1, x2
add x1, x2, x0
add x2, x4, x0
addi x5, x5, 1
sw x2, 6(x0)
beq x5, x3, loop_end
beq x0, x0, loop_start

loop_end:
lw x6, 6(x0) 
beq x6, x6, loop_end

```

The waveform after running this program:

Here the second signal is the register x6 value, so it can be seen how it was to the 6765(20th number of Fibonacci) with the lw in the loop_end. The third signal is the value of first word in the data memory, it can be seen how it was being set, 18th, 19th and 20th values of Fibonacci. So with this results it can be concluded that lw and sw instructions work.

![](images/screenshot_2026-12-04_16-11-24.png)


# Final assignment

First all the b type instructions were added, also the branch flag was added for better handling in control block when deciding on pc Src.

The block with all b type instr that was added to control unit:

```vhdl

when "1100011" => 
  case instr(14 downto 12) is
      when "000" => --beq
          alu_op <= "1000"; 
          rw <= '0';
          alu_src <= '0';
          immSrc <= "10";
          branch <= '1';

      when "001" => --bne
          alu_op <= "1000"; 
          rw <= '0';
          alu_src <= '0';
          immSrc <= "10";
          branch <= '1';

      when "100" => --blt
          alu_op <= "0010";
          rw <= '0';
          alu_src <= '0';
          immSrc <= "10";
          branch <= '1';

      when "101" => --bge
          alu_op <= "0010";
          rw <= '0';
          alu_src <= '0';
          immSrc <= "10";
          branch <= '1';

      when "110" => --bltu
          alu_op <= "0011";
          rw <= '0';
          alu_src <= '0';
          immSrc <= "10";
          branch <= '1';

      when "111" => --bgeu
          alu_op <= "0011";
          rw <= '0';
          alu_src <= '0';
          immSrc <= "10";
          branch <= '1';
    
      when others => null;
  end case;

```

The handling for these in control block:

```vhdl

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
        ))
    else '0';

```

It was tested via running assembly program.

```asm 

addi x1,  x0, 5
addi x2,  x0, 3
addi x3,  x0, -1
beq  x1, x1, L1
addi x10, x0, 1

L1:     bne  x1, x2, L2
        addi x10, x0, 2

L2:     blt  x2, x1, L3
        addi x10, x0, 3

L3:     bge  x1, x2, L4
        addi x10, x0, 4

L4:     bltu x1, x3, L5
        addi x10, x0, 5

L5:     bgeu x3, x1, L6
        addi x10, x0, 6

L6:     addi x11, x0, 1

done:   beq  x0, x0, done

```

The prove that test passed is the waveform of the pc.

First set up instructions just add 4, then each b instruction adds 8, and in the end l5 instuctions goes to l6 which increments counter by 4, then it loops on done loop, where pc is 64

![](images/screenshot_2026-12-04_18-43-30.png)

# L and S instructions

At this step, sb, sh, lb, lh, lbu and lhu instructions were implemented.

For these the loadextender and storeunit are needed.

Load extender is the extender which takes read data, alu res and func3 to decide on which part of the word from data memory needs to go to reg file data input.

Alu result tells which byte or which half of the word should be taken, and func3 is needed to know which instruction is happening.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity loadextender is
    port(
        func3 : in std_logic_vector(2 downto 0);
        alu_res : in std_logic_vector(31 downto 0);
        read_data : in std_logic_vector(31 downto 0);
        data_out : out std_logic_vector(31 downto 0)
    );
end entity loadextender;

architecture RTL of loadextender is

begin
    process(func3, alu_res, read_data)
    begin
        data_out <= (others => '0');

        case func3 is
            when "000" => --lb
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(7 downto 0)), 32));
                    when "01" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(15 downto 8)), 32));
                    when "10" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(23 downto 16)), 32));
                    when "11" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(31 downto 24)), 32));
                    when others => null;
                end case;

            when "010" => --lw
                data_out <= read_data;
            
            when "001" => --lh
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(15 downto 0)), 32));
                    when "10" =>
                        data_out <= std_logic_vector(resize(SIGNED(read_data(31 downto 16)), 32));
                    when others => null;
                end case;
            
            when "100" => --lbu
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(7 downto 0)), 32));
                    when "01" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(15 downto 8)), 32));
                    when "10" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(23 downto 16)), 32));
                    when "11" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(31 downto 24)), 32));
                    when others => null;
                end case;

            when "101" => --lhu
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(15 downto 0)), 32));
                    when "10" =>
                        data_out <= std_logic_vector(resize(UNSIGNED(read_data(31 downto 16)), 32));
                    when others => null;
                end case;
            
            when others => null;
        end case;
    end process;
end architecture RTL;

```

For the store unit things are a bit more complicated, since the system starts to need byte enabled, to be able to store not the whole word, but parts of it.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity storeunit is
    port(
        wd : in std_logic_vector(31 downto 0);
        alu_res : in std_logic_vector(31 downto 0);
        func3 : in std_logic_vector(2 downto 0);
        data_out : out std_logic_vector(31 downto 0);
        byte_en : out STD_LOGIC_VECTOR(3 downto 0)
    );
end entity storeunit;

architecture RTL of storeunit is
begin
    process(wd, alu_res, func3)
        begin
            data_out <= (others => '0');
            byte_en <= (others => '0');

        case func3 is
            when "000" => --sb
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out(7 downto 0) <= wd(7 downto 0);
                        byte_en(0) <= '1';
                    when "01" =>
                        data_out(15 downto 8) <= wd(7 downto 0);
                        byte_en(1) <= '1';
                    when "10" =>
                        data_out(23 downto 16) <= wd(7 downto 0);
                        byte_en(2) <= '1';
                    when "11" =>
                        data_out(31 downto 24) <= wd(7 downto 0);
                        byte_en(3) <= '1';
                    when others => null;
                end case;

            when "010" => --sw
                data_out <= wd;
                byte_en <= "1111";
            
            when "001" => --sh
                case alu_res(1 downto 0) is
                    when "00" =>
                        data_out(15 downto 0) <= wd(15 downto 0);
                        byte_en <= "0011";
                    when "10" =>
                        data_out(31 downto 16) <= wd(15 downto 0);
                        byte_en <= "1100";
                    when others => null;
                end case;
            
            when others => null;
        end case;  
    end process;  
end architecture RTL;
 
```

So, the byte enabled has to go to data memory. Now the loop goes trought the byte enabled vector and changes bytes which are set to 1, it takes corresponding byte from the input data.

```vhdl

library IEEE; 
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;
use ieee.std_logic_textio.all;
use std.textio.all;

entity datamemory is
    port(
        clk : in std_logic;
        we : in STD_LOGIC;
        adr : in STD_LOGIC_VECTOR(31 downto 0);
        write_data : in STD_LOGIC_VECTOR(31 downto 0);
        read_data : out std_logic_vector(31 downto 0);
        byte_en : in std_logic_vector(3 downto 0)
    );
end entity datamemory;

architecture RTL of datamemory is
    type mem_array is array (63 downto 0) of STD_LOGIC_VECTOR(31 downto 0);
    signal mem : mem_array := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                for i in 3 downto 0 loop
                    if byte_en(i) = '1' then
                        mem(TO_INTEGER(UNSIGNED(adr(7 downto 2))))((i * 8 + 7) downto (i * 8)) <= write_data((i * 8 + 7) downto (i * 8));
                    end if;
                end loop;
            end if;
        end if;
    end process;

    read_data <= mem(TO_INTEGER(UNSIGNED(adr(7 downto 2))));
end architecture RTL;

```

Also, the project needed refactoring since it became bigger.

For the encapsulation purpose and better architecture, the controlBlock was removed, instead the datapath, core and top cpu entities were created.

The biggest one is datapath, it holds all the logic without contoller unit and memory.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity datapath is
    port(
        clk : in std_logic;
        instr : in std_logic_vector(31 downto 0);
        alu_control : in std_logic_vector(3 downto 0);
        immSrc : in std_logic_vector(1 downto 0);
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
        regfile_we : in std_logic
    );
end entity datapath;

architecture RTL of datapath is
    signal dout1   : std_logic_vector(31 downto 0);
    signal dout2   : std_logic_vector(31 downto 0);
    signal res_src_out    : std_logic_vector(31 downto 0);

    signal alu_mux_out       : std_logic_vector(31 downto 0);

    signal imm     : std_logic_vector(31 downto 0);
    signal data_out : std_logic_vector(31 downto 0);

    signal pc_datapath : STD_LOGIC_VECTOR(31 downto 0);
    signal pcp4 : std_logic_vector(31 downto 0);
    signal pcTarget : std_logic_vector(31 downto 0);
    signal pcNext : std_logic_vector(31 downto 0);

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
            a           => dout1,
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
            pc       => pc_datapath,
            immExt   => imm,
            pcTarget => pcTarget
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
    
    alu_res <= alu_out;
    pc <= pc_datapath;

end architecture RTL;

```

The core entity connects it with the controller unit.

```vhdl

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
        datamemory_out : in std_logic_vector(31 downto 0);
        pc : out std_logic_vector(31 downto 0);
        pc_rst : in STD_LOGIC;
        mw : out STD_LOGIC
    );
end entity core;

architecture RTL of core is
    signal rw : STD_LOGIC;
    signal alu_op : std_logic_vector(3 downto 0);
    signal alu_src : STD_LOGIC;
    signal imm_src : STD_LOGIC_VECTOR(1 downto 0);
    signal res_src : STD_LOGIC_VECTOR(1 downto 0);
    signal pcSrc : STD_LOGIC;
    signal zero : STD_LOGIC;
begin
    controller_inst : entity work.controller
        port map(
            instr     => instr,
            zero      => zero,
            rw        => rw,
            alu_op    => alu_op,
            alu_src   => alu_src,
            immSrc    => imm_src,
            res_src   => res_src,
            mem_write => mw,
            pcSrc     => pcSrc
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
            datamemory_out => datamemory_out,
            res_src        => res_src,
            pc             => pc,
            pcSrc          => pcSrc,
            pc_rst         => pc_rst,
            regfile_we     => rw
        );
end architecture RTL;

```

And top entity cpu which connects it with memory for instructions and data. It only takes rst and clk as inputs.

```vhdl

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

```

It was tested with assembly program. Just previous Fibonacci, but now first store the values and then load them and check memory and registers on the waveform.

```asm

.global _start

.text

_start:
addi x1, x0, 0
addi x2, x0, 1
addi x3, x0, 20
addi x4, x0, 0
addi x5, x0, 1

loop_start:
add x4, x1, x2
add x1, x2, x0
add x2, x4, x0
addi x5, x5, 1
sw x2, 2(x0)
sh x2, 6(x0)
sb x2, 10(x0)
beq x5, x3, loop_end
beq x0, x0, loop_start

loop_end:
lw x6, 2(x0) 
lh x7, 6(x0)
lb x8, 10(x0)
lhu x9, 6(x0)
lbu x10, 10(x0)

beq x6, x6, loop_end

```

Here it can be seen, how the values are stored and loaded. 

- mem[0] is the sw x2, 2(x0) it just set with 20th fibonacci number
- mem[1] is the sh x2, 6(x0) it takes lower half of x2 and put in the upper half of word 1
- mem[2] is the sb x2, 10(x0) it takes first byte of x2 and puts it in second byte of mem[2], since 10 is 0b1010
- mem[6] is lw x6, 2(x0) it loads word 1 to x6
- mem[7] is lh x7, 6(x0) it loads upper half of word one, since 6 is 0b0110
- mem[8] is lb x8, 10(x0) it loads byte 2 of the word 2 in the x8

![](images/screenshot_2026-12-05_19-36-37.png)

# Implementing jal and jalr

So to implement jal and jalr instructions first the control unit block had to be updated.

This block was added, also new output for the jalr_src appeared, since it is needed for the mux for the pc input in pc target.

```vhdl

when "1101111" => --jal
  alu_op <= "0000";
  rw <= '1';
  alu_src <= '1';
  immSrc <= "11";
  mem_write <= '0';
  branch <= '1';
  res_src <= "10";

when "1100111" => --jalr
  case instr(14 downto 12) is
    when "000" =>
      alu_op <= "0000";
      rw <= '1';
      alu_src <= '1';
      immSrc <= "00";
      mem_write <= '0';
      branch <= '1';
      res_src <= "10";
      jalr_src <= '1';
                            
```

Also, immextender has to be updated for the format of jal instruction.

Here is the updated version.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity immextender is
    port(
        instr : in std_logic_vector(31 downto 0);
        imm : out std_logic_vector(31 downto 0);
        immSrc : in std_logic_vector(1 downto 0)
    );
end entity immextender;

architecture RTL of immextender is
begin
    process(instr, immSrc)
    begin
        case immSrc is
            when "00" => 
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31 downto 20)), 32));
            when "10" =>
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31) & instr(7) & instr(30 downto 25) & instr(11 downto 8) & '0'), 32));
            when "01" => 
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31 downto 25) & instr(11 downto 7)), 32));
            when "11" =>
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31) & instr(19 downto 12) & instr(20) & instr(30 downto 21) & '0'), 32));
            when others =>
                imm <= (others => '0');
        end case;
    end process ;
    
end architecture RTL;

```

So now, the next pc has to be calculated in pc target, but the needed pc input should be either pc or rd1, for the jalr instruction. It takes pc, rd1 and jalr_src as input and outputs jalr flag which is needed for the pc target and pc_final, which gives it to pc input.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity jalrmux is
    port(
        pc : in std_logic_vector(31 downto 0);
        rd1 : in std_logic_vector(31 downto 0);
        jalr_src : in STD_LOGIC;
        jalr_flag : out std_logic;
        pc_final : out std_logic_vector(31 downto 0)
    );
end entity jalrmux;

architecture RTL of jalrmux is
begin
   process(pc, rd1, jalr_src)
    begin
        if jalr_src = '0' then
            jalr_flag <= '0';
            pc_final <= pc;
        else
            jalr_flag <= '1';
            pc_final <= rd1;
        end if;
    end process;
end architecture RTL;

```

The pc target block also changed, since jalr clears 0 bit.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pctarget is
    port(
        pc : in std_logic_vector(31 downto 0);
        immExt : in std_logic_vector(31 downto 0);
        pcTarget : out std_logic_vector(31 downto 0);
        jalr_flag : in std_logic
    );
end entity pctarget;

architecture RTL of pctarget is
    signal res : std_logic_vector(31 downto 0);
begin
    res <= STD_LOGIC_VECTOR(UNSIGNED(pc) + UNSIGNED(immExt));

    process(pc, immExt, jalr_flag, res)
        begin
            if jalr_flag = '0' then
                pcTarget <= res;
            else
                pcTarget <= res(31 downto 1) & '0';
            end if;
    end process;
end architecture RTL;

```

Then mux was added to datapath and the block to set pcSrc in controller for jal and jalr.

```vhdl

or(
instr(6 downto 0) = "1101111" --jal
)

or(
instr(6 downto 0) = "1100111" --jalr
and instr(14 downto 12) = "000"
))

```

To test jal and jalr the c program was written, the for finding Fibonacci 20th number, but using function to calculate the numbers.

Also it was needed to add assembly code in the beginning, to add stack pointer for the function to work and init it to the last byte address 256 in this project since data memory is 64x32, and then jump to main, and loop after it returns.

```c

__attribute__((naked)) void _start(void) {
    __asm__("li sp, 256\n"
            "jal main\n"
            "1: j 1b");
}

int calculate_fib(int *a, int *b){
  return *a + *b;
}

int main(void){
  int a = 0;
  int b = 1;
  int temp;
  
  for(int i = 1; i < 20; i++){
    temp = a;
    a = b;
    b = calculate_fib(&temp, &b);
  }

  return b;
}

```

The command that was used for building hex file and disasm.txt

```bash
clang --target=riscv32 -march=rv32i -mabi=ilp32 -O1 -fno-inline -S test_c.c -o body.s && sed -E 's/^\s*call\s+/\tjal\t/; /^\s*\.globl/d' body.s > test_c.s && clang --target=riscv32 -march=rv32i -mno-relax -c test_c.s -o test_c.o && llvm-objcopy -O binary -j .text test_c.o test_c.bin && od -An -v -tx4 -w4 test_c.bin | tr -d ' ' > prog.hex && llvm-objdump -d test_c.o > disasm.txt
```

To check if it worked, the waveform can be checked. The result can be seen by checking 60th index in data memory. Since the sp in the beginning of main is 224, then sw a0, 16(sp) stores it at address 240 and 240 / 4(size of a word) = 60

On the waveform it can seen that 6765(20th number) is stored in memory.

![](images/screenshot_2026-12-06_20-12-07.png)


And the RTL viewer from quartus.

![](images/screenshot_2026-12-07_11-34-30.png)

# lui and auipc

In this block lui and auipc instructions were realized.

To start with, the control unit had to be updated to support these instructions.

This block was added. Also, new signal src_a appeared, it is the input for the alu a input, needed to be able to pass the alu result to the resSrcMux, for the lui it is needed to pass a zero to alu, so the alu result becomes imm which will be stored in the rd, for the auipc the pc should go to alu a, to calculate pc + imm which also be stored in rd. 

```vhdl

when "0110111" => --lui
  alu_op <= "0000";
  rw <= '1';
  alu_src <= '1';
  immSrc <= "100";
  res_src <= "00";
  src_a <= "01";

when "0010111" => --auipc
  alu_op <= "0000";
  rw <= '1';
  alu_src <= '1';
  immSrc <= "100";
  res_src <= "00";
  src_a <= "10";

```

Also these instructions have different positions for imm, for them it is 20 bits, instead of 12 or 13.

So, this is updated immextender, the immSrc also had to become bigger to support this type of imm position. The other thing, is that imm for these instructions stored in the msb for the final imm, not lsb like the other instructions, which allows to set msb for the imm.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity immextender is
    port(
        instr : in std_logic_vector(31 downto 0);
        imm : out std_logic_vector(31 downto 0);
        immSrc : in std_logic_vector(2 downto 0)
    );
end entity immextender;

architecture RTL of immextender is
begin
    process(instr, immSrc)
    begin
        case immSrc is
            when "000" => 
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31 downto 20)), 32));
            when "010" =>
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31) & instr(7) & instr(30 downto 25) & instr(11 downto 8) & '0'), 32));
            when "001" => 
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31 downto 25) & instr(11 downto 7)), 32));
            when "011" =>
                imm <= STD_LOGIC_VECTOR(resize(SIGNED(instr(31) & instr(19 downto 12) & instr(20) & instr(30 downto 21) & '0'), 32));
            when "100" =>
                imm <= instr(31 downto 12) & "000000000000";
            when others =>
                imm <= (others => '0');
        end case;
    end process ;
    
end architecture RTL;

```

The mux for the a input alu

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity auipcmux is
    port(
        src_a : in std_logic_vector(1 downto 0);
        rd1 : in std_logic_vector(31 downto 0);
        pc_auipc_in : in STD_LOGIC_VECTOR(31 downto 0);
        final_a : out std_logic_vector(31 downto 0)
    );
end entity auipcmux;

architecture RTL of auipcmux is
begin
    process(src_a, rd1, pc_auipc_in)
    begin
        if src_a = "00" then
            final_a <= rd1;
        elsif src_a = "01" then
            final_a <= (others => '0');
        elsif src_a = "10" then
            final_a <= pc_auipc_in;
        end if;
    end process;
end architecture RTL;

```

The mux was added to datapath together with src_a as input, the controller also now outputs src_a, and core connects all these.

The instructions were tested with assembly program.

```asm

.global _start

.text

_start:
lui x15, 1048575
auipc x16, 1048575

loop_end:
beq x6, x6, loop_end

```

The results are visible on the waveform.

The x15 is now 0xFFFFF000 because it moved 0xFFFFF to the msbs, and x16 is 0xFFFFF004 because it made PC(4) + 0xFFFFF000

![](images/screenshot_2026-12-07_16-30-46.png)