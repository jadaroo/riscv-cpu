### title: Logbook Computer Architecture & Synthesis
### author: Dilmukhammed Bergenev, 583528

# Week 1

**3-bit Adder**

This is the implementation of the 3-bit adder. It uses the full adder provided on Brightspace. The 3-bit adder entity contains three full adders connected through their carry signals. Two signals are used for this: cout0 connects the Cout of the first full adder to the Cin of the second one, and cout1 connects the Cout of the second full adder to the Cin of the last one. The Cout of the last full adder is the Cout of the whole 3-bit adder.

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

Next, a testbench was written for this design. It has two nested loops that check every possible pair of A and B inputs, and the assert checks that the result of the adder matches the sum of the loop values.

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

Here is the simulation in GTKWave.

![](images/screenshot_2026-11-09_19-37-51.png)

A photo of the FPGA with the LED toggle, before button KEY0 is pressed:

![](images/led1.jpg)

And a photo after the button was pressed, showing the toggled LED. The clk pin is assigned to push button KEY0, with the I/O standard set to 3.3 V SCHMITT TRIGGER.

![](images/led2.jpg)

A photo of the FPGA with the full adder. The switches for bit 0 and for Cin are both set to 1, so the output is 0 for the sum and 1 for Cout.

![](images/fulladder.jpg)

The 3-bit adder on the FPGA. Here A is 7 and B is 7, so the output is E in hex.

![](images/3bitadder.jpg)

**2-to-4 decoder**

Tests were written for the decoder code provided on Brightspace, and the decoder works. Here is the test code:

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

And the simulation in GTKWave:

![](images/screenshot_2026-11-09_19-51-19.png)

And a picture of the decoder on the FPGA. The input bits are set to 11, so the output is 1000.

![](images/4to2.jpg)

**4-to-1 multiplexer**

The 4-to-1 multiplexer uses a case statement that covers every value of the select bits and outputs the corresponding data input.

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

Here is the testbench for it. It loops over all possible data inputs, and for each one an inner loop goes over the select input and checks that the output equals the selected data bit.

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

And here is the screenshot from GTKWave:

![](images/screenshot_2026-11-09_20-53-30.png)

The mux on the FPGA. The data is 1000 (SW5 is on) and the select is 11, so the output is 1.

![](images/mux.jpg)

**7-segment decoder**

For the 7-segment decoder, an entity was created that decodes a 4-bit input into an 8-bit output for the 7-segment display. The output includes the decimal point, so it is 8 bits wide. The cases cover 0 to F.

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

The next step is to create the entity for the 7-segment decoder itself. It uses the 3-bit adder entity created earlier and feeds its result into the 4-to-8-bit decoder shown above.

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

The waveform from GTKWave:

![](images/screenshot_2026-11-10_15-57-03.png)


Its use on the FPGA is shown above in the 3-bit adder picture.

# Week 2

1. Sequential circuit example:

**This design is synchronous** because it uses the CLK line and acts on rising edges.

**This circuit is sequential** because it stores led_state, which is used to decide the next state.

**The state signal** is needed to store the LED state, so that the LED can be toggled on each rising clock edge.

2. **4-bit counter**

The 4-bit counter checks for a rising clock edge and then acts based on the reset and enable "flags". The counter value is stored in a signal of type unsigned, and after every edge the count output is updated from this counter state.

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

The tests for this design.
The test uses a basic loop. The counter is reset when its value reaches 10, by setting the reset flag to 1. To test the enable switch, the enable signal is set to 0 when the loop reaches 1000 and set back to 1 at 1050. The effect of all this is visible in the GTKWave waveform.

![](images/screenshot_2026-11-10_19-21-38.png)

Here it can be seen that when enable is low the count outputs 0, and when enable returns to 1 the counting continues. The effect of the reset switch can also be seen here.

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

Photos of the counter on the FPGA. In the first picture the 7-segment display shows 4. After the push button was pressed, the output is 7 while the switches did not change, so the counter works. The 7-segment decoder implemented earlier is also used here.

![](images/counter1.jpg)

![](images/counter2.jpg)

**ROM and RAM module**

Question a: the difference between type 1 and type 2 is that type 1 uses a signal to store the register data, while type 2 uses a variable. With a signal, the value read at the rising edge is the old value, and a newly assigned value only becomes visible at the next edge. A variable uses blocking assignment, so the new value is visible immediately.

Question b: types 1 and 2 use memory bits and logic elements, while type 3 uses only logic elements. This is because the memory blocks on this FPGA have a register on the read address input, which only works on a clock edge, so the read has to be synchronous to capture the address. Types 1 and 2 work this way: they take the read address on the clock edge. In type 3 the memory blocks cannot be used, because the address goes straight to the output asynchronously, so the memory is built from flip-flops whose outputs are available without a clock.

Type 1 build:

![](images/screenshot_2026-11-19_14-19-34.png)

Type 2 build:

![](images/screenshot_2026-11-19_14-22-37.png)

Type 3 build:

![](images/screenshot_2026-11-19_14-25-12.png)

A simulation of the ROM example given on Brightspace. To check how the simulation works, values were set in the memory array of the example code.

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

Now the simulation can be run. Here is the testbench code and the screenshot from GTKWave. The testbench loops over all possible adr values, so each address shows its data from the mem array.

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

Here it can be seen that each data element of the array is shown for its adr. The first dout is empty because no adr is set before the first rising clock edge; after that the output is correct.



The RAM module adds a write enable port and a data input. On each rising clock edge it checks whether re = 1 and we = 0, or the opposite. If we = 1 and re = 0, it writes the data on din to the current address.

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

The tests for this module. First the testbench goes through the whole memory array and writes data to it, then it loops again and checks that the RAM output matches the value calculated in the loop. In the GTKWave waveform it can be seen that the data output under each address belongs to the previous address. This happens because the RAM only samples the changed address at the next rising edge and outputs its data on the edge after that.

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

The RISC-V register file uses a 32x32 memory array, as described in the task on Brightspace. Writing depends on the clock and on the write enable signal. Register x0 is hardwired to zero, so a write only happens when the write address is not 0. Reading does not depend on the clock.
 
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

For the tests, all signals are set to 0 by default. Register x0 is tested by writing 1 to it at the beginning, waiting for the first rising clock edge so that the write completes, then reading x0 and asserting that it is 0. Writing to all registers is done in a loop that waits for the rising clock edge, because writing is synchronous. Reading does not need the clock, so the second loop does not wait for clock edges and asserts that each register holds the data written in the first loop.

Screenshots from GTKWave. The x0 test can be seen at the beginning, then the values are written to the registers.

![](images/screenshot_2026-11-11_18-35-14.png)

Here is the reading of the registers:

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

The RISC-V ALU uses VHDL functions for its operations, and alu_control follows the RISC-V format. The zero flag and sll, srl, sra and slt are also implemented.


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

The more important part is the tests. Random values are generated with UNIFORM. The for loop runs 100,000 times over all instructions and asserts that the ALU result matches the result calculated in the testbench itself. At the end, the zero flag is also checked.

The screenshot from GTKWave:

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

This is the decoder for R-type and I-type instructions, which outputs the register write and ALU control signals. alu_src is set to 1 for I-type instructions.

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

Since the immediate (IMM) in the instruction is 12 bits, it has to be extended to 32 bits, the width of the register file. The extender takes the instruction and outputs the 32-bit IMM.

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

The next step is the ALU mux, which allows both R-type and I-type instructions. It takes the register value, the IMM extended to 32 bits, and the ALU src signal generated by the instruction controller. The output is the register value or the IMM, depending on ALU src: 0 selects the register and 1 selects the IMM.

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

The final step is to combine all of this in the main RISCV + ALU entity. Its ports are the instruction, clk, z for the zero flag, and the ALU result and dout for the tests. All other ports needed by the entities are connected through signals.

1. The RISCV entity.

- Uses the clk.
- we is connected to rw from the instruction controller entity
- Read addresses 1 and 2 and the write address come from signals that are set from the instruction in the process
- Dout 1 and 2 are the values of the first and second read registers
- The data input is the result of the ALU

2. The ALU entity itself
- Always takes dout of the first register as the first operand; the second operand is the output of the ALU mux
- alu_op is the output of the instruction controller
- Z for the zero flag
- res goes to the data signal, which is the register file data input

3. The rtype entity, i.e. the instruction controller
- Takes the instruction as input
- Sets the rw flag if the instruction is valid and a register write should happen
- Outputs the ALU opcode and alu_src: the opcode goes to the ALU, and alu_src goes to the mux

4. Mux entity 
- Takes the data output of the second read register
- Takes the IMM extended by the extender
- Takes alu src from the instruction controller
- Outputs the final data, which goes to the ALU entity as the second operand

5. Extender
- Extracts the IMM from the instruction and extends it

Finally, the main process, which takes the register addresses from the instruction.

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

The testbench for the final design covers every instruction. It checks the ALU result and also the value read from the first register.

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

The screenshot of the tests from GTKWave.

![](images/screenshot_2026-11-17_19-17-39.png)

# Week 5

This week the PC was implemented, together with the instruction memory block and the beq instruction.

First, the instruction memory block. It is a memory block that stores 64 32-bit instructions. The array is initialized with the impure function init_rom; it is impure because it accesses things outside its own scope (the file). The function reads the file with instructions and puts them into the mem array, which is returned at the end. In the program file, each line is one instruction. The adr input is divided by 4, because the PC counts each instruction as 4 bytes. Dividing by 4 is the same as shifting the value right by 2.

For now, the file is prog.hex in the project directory.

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

The next step is the program counter. Its job is to update pc_out on the clock edge. It is connected to PcPlus4, a block that adds 4 to the pc input; this result then goes to pc next in the program counter. For the beq instruction, the pc next and pc target entities are also needed, to calculate the next pc from the IMM. The controlUnit block was also updated: a case for the beq instruction was added, together with a new immSrc output. immSrc is needed by the IMM extender, because the IMM bits are in different positions in the beq instruction. The ALU control for beq is subtraction, and if the zero flag is set, the branch condition is true. The naming in the project was also changed for a cleaner architecture.

Here is the updated controlUnit block.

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

The updated IMM extender, which covers the beq instruction format:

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

The program counter consists of the main pc entity, pcnext, pcplus4 and pctarget.

First, the pctarget entity. It calculates the branch target as pc + imm and sets it on the output.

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

The next entity is pcplus4, which adds 4 to the pc to get the address of the next instruction.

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

All these outputs go to the pc next mux, and pcSrc decides which one becomes the final pc next. pcSrc is set in the main control block, which is shown later. If pcSrc is 0, the value from pcplus4 becomes the final pc next; otherwise the value from pc target is used.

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

And finally, the main pc, which loads the new address on the clock edge and resets when needed.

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

The main control block entity has clk and reset as inputs to run the whole architecture, and res, the ALU result, to check in the waveform that the result is correct. It contains all the entities explained before. pcSrc is decided here: it checks whether immSrc matches beq and whether the zero flag is set, which means that pc next should come from pc target.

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

The testbench entity drives the clk of controlBlock, together with reset, which is needed at the beginning of every program to clear the program counter. res is used to check the ALU results in the waveform. The simulation stops when the counter reaches 10000.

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

Finally, to test that the whole architecture is correct, an assembly program was written, using Fibonacci as the example.

The starting values are stored in x1 and x2; they are 0 and 1 at the start. The sum is calculated in x4. x3 stores the maximum count for the loop condition, and x5 is the counter. The counter goes up to 100 to get the 100th value, as asked on Brightspace. The loop adds x1 and x2 and stores the result in x4, then x1 gets the value of x2 and x2 gets the new value from x4. Then the counter is incremented, and a beq instruction checks whether the loop has ended; the condition is that the counter equals its maximum (100 in this case). After that, beq x0, x0, loop_start is always true, so the program loops. loop_end is needed to hang after the loop has ended.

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

To run this, the assembly file has to be compiled to hex, where every line is one instruction. The following commands were used for this:

```bash
clang --target=riscv32 -march=rv32i -mno-relax -c test.s -o test.o
llvm-objcopy -O binary -j .text test.o test.bin
od -An -v -tx4 -w4 test.bin | tr -d ' ' > prog.hex
```

Then the testbench can be run with GHDL. The waveform is used to verify that the result is correct.

The 100th number of the Fibonacci sequence is 354,224,848,179,261,915,075. This number overflows the register: the register is 32 bits wide, so its maximum value is 4,294,967,295. As a result, 3,314,859,971 is stored in the register at the end.

![](images/screenshot_2026-12-07_11-25-06.png)

The waveform shows that everything is correct. mem[2] and mem[5] are registers x2 and x5 in the register file:

- mem[2] is x2: after each loop iteration, add x2, x4, x0 stores the newest Fibonacci value in x2. At the end it holds the 100th value, which is 3,314,859,971 after the overflow
- mem[5] is x5: addi x5, x5, 1 increments the counter in every iteration until it becomes 100
- when x5 reaches 100, beq x5, x3, loop_end is true, so the program jumps to loop_end and stays there

The RTL viewer from Quartus.

![](images/screenshot_2026-11-29_19-51-03.png)

# Week 6

In week 6 the data memory block was implemented, together with the lw and sw instructions.

First, the IMM extender had to be changed, because the sw instruction stores the IMM in different bit positions.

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

Then the control unit block was also changed to handle the lw and sw instructions. The result src and mem write outputs had to be added, to control the write enable of the data memory block and the mux for the register file write data input. The ALU control is addition, because lw and sw add the register value to the IMM to get the address of the word in memory.

This block was added to it:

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

Here is the mux for result src. It selects the ALU result if the instruction stores the ALU result in the register file, or the data output of the data memory if the instruction is, for example, lw, which loads data from memory into a register.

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

Then the data memory itself was implemented. It is a 64x32 RAM with asynchronous read and synchronous write. The adr input also has to be divided by four, because the design uses byte addressing.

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

Finally, the updated control block includes all the new entities. The register file data input is now the output of the result src mux, and the res output is now also the output of that mux, so that it can be seen in the waveform for the tests.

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

For the tests, the same program for finding the 20th Fibonacci value was used, but now sw stores the value of x2 (the second number) in the word with index 1 (6 + 0 = 6, 6 / 4 = 1), and in loop_end lw loads it into register x6.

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

Here the second signal is the value of register x6, and it can be seen how it changes to 6765 (the 20th Fibonacci number) with the lw in loop_end. The third signal is the value of the first word in the data memory, and it can be seen being set to the 18th, 19th and 20th Fibonacci values. These results show that the lw and sw instructions work.

![](images/screenshot_2026-12-04_16-11-24.png)


# Final assignment

First, all B-type instructions were added. A branch flag was also added, to make it easier for the control block to decide on pcSrc.

The block with all B-type instructions that was added to the control unit:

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

The handling of these in the control block:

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

It was tested by running an assembly program.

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

The proof that the test passed is the waveform of the pc.

The first setup instructions just add 4, then each B-type instruction adds 8. At the end, the l5 instruction jumps to l6, which increments the counter by 4, and then the program loops in the done loop, where pc is 64.

![](images/screenshot_2026-12-04_18-43-30.png)

# L and S instructions

In this step, the sb, sh, lb, lh, lbu and lhu instructions were implemented.

These need a load extender and a store unit.

The load extender takes the read data, the ALU result and funct3, and decides which part of the word from the data memory goes to the register file data input.

The ALU result tells which byte or which half of the word should be taken, and funct3 tells which instruction is being executed.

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

The store unit is a bit more complicated, because the system now needs byte enables to store parts of a word instead of the whole word.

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

So the byte enable signal has to go to the data memory. A loop now goes through the byte enable vector and updates the bytes that are set to 1, taking the corresponding byte from the input data.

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

The project also needed refactoring, since it had become bigger.

For encapsulation and a cleaner architecture, controlBlock was removed, and the datapath, core and top-level cpu entities were created instead.

The biggest one is datapath. It holds all the logic except the control unit and the memories.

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

The core entity connects it to the control unit.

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

And the top-level cpu entity connects it to the instruction and data memories. It only takes rst and clk as inputs.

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

It was tested with an assembly program: the previous Fibonacci program, but now it first stores the values and then loads them, and the memory and registers are checked in the waveform.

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

Here it can be seen how the values are stored and loaded. mem[0] to mem[2] are words of the data memory, and mem[6] to mem[10] are registers x6 to x10 in the register file. The memory address is divided by 4 to get the word index, and the two lowest bits select the byte inside the word:

- mem[0] is word 0, written by sw x2, 2(x0) (2 / 4 = 0): it is set to the 20th Fibonacci number, 0x00001A6D
- mem[1] is word 1, written by sh x2, 6(x0): it takes the lower half of x2 and puts it in the upper half of word 1, since 6 is 0b0110
- mem[2] is word 2, written by sb x2, 10(x0): it takes the lowest byte of x2 and puts it in byte 2 of word 2, since 10 is 0b1010
- mem[6] is x6, loaded by lw x6, 2(x0): it loads word 0 into x6
- mem[7] is x7, loaded by lh x7, 6(x0): it loads the upper half of word 1 with sign extension
- mem[8] is x8, loaded by lb x8, 10(x0): it loads byte 2 of word 2 with sign extension
- mem[9] is x9, loaded by lhu x9, 6(x0): the same half as lh, but with zero extension
- mem[10] is x10, loaded by lbu x10, 10(x0): the same byte as lb, but with zero extension

![](images/screenshot_2026-12-05_19-36-37.png)

# Implementing jal and jalr

To implement the jal and jalr instructions, the control unit block had to be updated first.

This block was added. A new output, jalr_src, was also added, because it is needed for the mux that selects the pc input of pc target.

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

The IMM extender also had to be updated for the jal instruction format.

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

Now the next pc is calculated in pc target, but its pc input has to be either pc or rd1 (for the jalr instruction). The new mux takes pc, rd1 and jalr_src as inputs, and outputs the jalr flag, which is needed by pc target, and pc_final, which goes to the pc input.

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

The pc target block also changed, because jalr clears bit 0.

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

Then the mux was added to datapath, and the logic that sets pcSrc for jal and jalr was added to the controller.

```vhdl

or(
instr(6 downto 0) = "1101111" --jal
)

or(
instr(6 downto 0) = "1100111" --jalr
and instr(14 downto 12) = "000"
))

```

To test jal and jalr, a C program was written that finds the 20th Fibonacci number, using a function to calculate the numbers.

Some assembly code also had to be added at the beginning, to set up the stack pointer for the function to work. It initializes the stack pointer to the last byte address (256 in this project, since the data memory is 64x32), then jumps to main, and loops after main returns.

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

The command used to build the hex file and disasm.txt:

```bash
clang --target=riscv32 -march=rv32i -mabi=ilp32 -O1 -fno-inline -S test_c.c -o body.s && sed -E 's/^\s*call\s+/\tjal\t/; /^\s*\.globl/d' body.s > test_c.s && clang --target=riscv32 -march=rv32i -mno-relax -c test_c.s -o test_c.o && llvm-objcopy -O binary -j .text test_c.o test_c.bin && od -An -v -tx4 -w4 test_c.bin | tr -d ' ' > prog.hex && llvm-objdump -d test_c.o > disasm.txt
```

To check that it worked, the waveform can be inspected. The result is at index 60 of the data memory: sp at the beginning of main is 224, so sw a0, 16(sp) stores the result at address 240, and 240 / 4 (the size of a word) = 60.

The waveform shows that 6765 (the 20th number) is stored in memory.

![](images/screenshot_2026-12-06_20-12-07.png)


And the RTL viewer from Quartus.

![](images/screenshot_2026-12-07_11-34-30.png)

# lui and auipc

In this block, the lui and auipc instructions were implemented.

First, the control unit had to be updated to support these instructions.

This block was added. A new signal, src_a, was also added. It selects the ALU a input, which makes it possible to pass the needed value through the ALU to resSrcMux. For lui, a zero is passed to ALU input a, so the ALU result equals imm, which is stored in rd. For auipc, the pc goes to ALU input a to calculate pc + imm, which is also stored in rd.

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

These instructions also have the IMM in different positions: it is 20 bits instead of 12 or 13.

Here is the updated IMM extender. immSrc also had to become wider to support this IMM format. Another difference is that for these instructions the IMM is placed in the upper bits of the final imm, not in the lower bits like for the other instructions, which makes it possible to set the upper bits of a register.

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

The mux for the ALU a input:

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

The mux was added to datapath with src_a as an input, the controller now also outputs src_a, and core connects all of these.

The instructions were tested with an assembly program.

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

x15 is now 0xFFFFF000 because lui moved 0xFFFFF into the upper bits, and x16 is 0xFFFFF004 because auipc calculated PC (4) + 0xFFFFF000.

![](images/screenshot_2026-12-07_16-30-46.png)

# MMIO and GPIO

At this stage MMIO support and later GPIO were added. The base for the uart block has been added, however the uart block will be implemented later.

For the mmio implementation the address decoder and rdSelMux were added.

Address decoder based on the address passed by core decides on where write data should go. 0xFFFFF8 are reserved for the peripheral devices, then based on adr(10 downto 8) it is decided which of them should be used, then it sends the adr(3 downto 2) to the gpio block as a command, where it is decided on what exact gpio action should be made (GPIO_IN, GPIO_OUT, GPIO_DIR). Also, the rdSel src is controlled.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adrDecoder is
    port(
        mem_write : in std_logic;
        adr_decoder_in : in std_logic_vector(31 downto 0);
        res_src : in std_logic_vector(1 downto 0);
        we_datamem : out std_logic;
        we_mmio_gpio : out std_logic;
        we_mmio_uart : out std_logic;
        re_uart : out std_logic;
        rdSel : out std_logic_vector(1 downto 0);
        gpio_cmd : out std_logic_vector(1 downto 0);
        uart_cmd : out std_logic_vector(1 downto 0)
    );
end entity adrDecoder;

architecture RTL of adrDecoder is
    
begin
    process(mem_write, adr_decoder_in, res_src)
        begin
            we_datamem <= '0';
            we_mmio_gpio <= '0';
            we_mmio_uart <= '0';
            rdSel <= "00";
            re_uart <= '0';
            gpio_cmd <= (others => '0');
            uart_cmd <= (others => '0');

            case adr_decoder_in(31 downto 11) is
                when x"FFFFF" & '1' =>
                    case adr_decoder_in(10 downto 8) is
                        when "111" => --gpio
                            rdSel <= "01";
                            if mem_write = '1' then
                                we_mmio_gpio <= '1';
                            end if;
                            gpio_cmd <= adr_decoder_in(3 downto 2);

                        when "101" => --uart
                            uart_cmd <= adr_decoder_in(3 downto 2);
                            rdSel <= "10";
                            if mem_write = '1' then
                                we_mmio_uart <= '1';
                            end if;

                            if res_src = "01" then --lw
                                re_uart <= '1';
                            end if;
                            
                        when others => null;
                    end case;
                        
                when others => 
                    if mem_write = '1' then
                        we_datamem <= '1';
                    end if;
            end case;
            
    end process;
end architecture RTL;

```

The rdSelMux needed to send what device output should be send to core as write data.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rdSelMux is
    port(
        rdSel : in std_logic_vector(1 downto 0);
        datamemory_out : in std_logic_vector(31 downto 0);
        gpio_out : in std_logic_vector(31 downto 0);
        uart_out : in std_logic_vector(31 downto 0);
        rdSelMuxOut : out std_logic_vector(31 downto 0)
    );
end entity rdSelMux;

architecture RTL of rdSelMux is
begin
    process(rdSel, datamemory_out, gpio_out, uart_out)
    begin
        rdSelMuxOut <= (others => '0');
        case rdSel is
            when "00" => rdSelMuxOut <= datamemory_out;
            when "01" => rdSelMuxOut <= gpio_out;
            when "10" => rdSelMuxOut <= uart_out;
            when others => null;
        end case;
    end process;
end architecture RTL;

```

The gpio block itself. It contains output and direction registers. Based on the command from address decoder it decides which of them should be set, if write is enabled.

The other thing is synchronizing pins. The synchronization is needed because pin values can change in the aperture time of the flip flop that samples it and the flip flop can become metastable. To solve this problem first pin values are assigned to the sync signal and on the next clk rising edge if metastability occurred it has one clk cycle to settle, and then this signal is set to the final one (sync_pins), which is used for setting gpio_rd.

Block contains 3 processes, first one for setting registers on the clk rising edge, second one for setting gpio_rd based on the command. The third one for setting pins based on their value in the direction register, if it is set as input then corresponding pin is driven as high impedance for the external device be able to control it and if it is set as output then pin is set with the value from output register.

```vhdl

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gpio is
    port(
        clk : in std_logic;
        gpio_we : in std_logic;
        write_data : in std_logic_vector(31 downto 0);
        gpio_cmd : in std_logic_vector(1 downto 0);
        pins : inout std_logic_vector(31 downto 0);
        gpio_rd : out std_logic_vector(31 downto 0)
    );
end entity gpio;

architecture RTL of gpio is
    signal out_reg : std_logic_vector(31 downto 0) := (others => '0');
    signal dir_reg : std_logic_vector(31 downto 0) := (others => '0');
    signal sync : std_logic_vector(31 downto 0) := (others => '0');
    signal sync_pins : std_logic_vector(31 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            sync <= pins;
            sync_pins <= sync;

            if gpio_we = '1' then
                case gpio_cmd is
                    when "01" => --gpio out
                        out_reg <= write_data;
                    when "10" => --gpio dir
                        dir_reg <= write_data;
                    when others => null;
                end case;
            end if;
        end if;
    end process;

    process(all)
    begin
        case gpio_cmd is
            when "01" =>
                gpio_rd <= out_reg;
            when "10" =>
                gpio_rd <= dir_reg;
            when "00" =>
                gpio_rd <= sync_pins;
            when others => gpio_rd <= (others => '0');
        end case;
    end process;

    process(all)
    begin
        for i in 0 to 31 loop
            if dir_reg(i) = '1' then
                pins(i) <= out_reg(i);
            else
                pins(i) <= 'Z';
            end if;
        end loop;
    end process;

end architecture RTL;

```

The tests include asm program and testbench.

The assembly program first computes the GPIO base address 0xFFFFFF00 into t2. It then loads 0b1111111111 into t0 and stores it to the GPIO DIR register (base + 0x8), so that pins 9 to 0 become outputs. In the loop, it loads GPIO_IN (base + 0x0) into t1 and shifts it right by 10, so that bits 9 to 0 get the values of bits 19 to 10 (the switches). It then stores t1 to GPIO_OUT (base + 0x4), so each bit from 9 to 0 shows the states of bits from 19 to 10.

```asm
li   t2, 0xFFFFFF00     # GPIO base address
li   t0, 0x3FF
sw   t0, 0x8(t2)        # DIR
loop:
lw   t1, 0x0(t2)        # IN
srli t1, t1, 0xA
sw   t1, 0x4(t2)        # OUT
beq  x0, x0, loop
```

The testbench first resets cpu, then sets pins(19 downto 10) to all 1, then waits for 600 ns, then checks if pins(9 downto 0) are copied from 19 downto 10, next the same repeated but with zeroes.

```vhdl
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity control_tb is
end entity control_tb;

architecture RTL of control_tb is
    signal pins : std_logic_vector(31 downto 0) := (others => 'Z');
    signal clk : STD_LOGIC := '0';
    signal rdSelMuxOut_cpu : std_logic_vector(31 downto 0);
    signal rst : std_logic;
begin
    cpu_inst : entity work.cpu
        port map(
            clk             => clk,
            rst             => rst,
            rdSelMuxOut_cpu => rdSelMuxOut_cpu,
            pins            => pins
        );

    clk <= not clk after 10 ns;

    sim : process
    begin
        rst <= '1';
        wait for 40 ns;
        rst <= '0';

        pins(19 downto 10) <= (others => '1');
        wait for 600 ns;
        assert pins(9 downto 0) = "1111111111" report "LEDs do not match switches" severity error;

        pins(19 downto 10) <= (others => '0');
        wait for 600 ns;
        assert pins(9 downto 0) = "0000000000" report "LEDs do not match switches" severity error;
        
        report "done";
        std.env.stop; 
    end process;
    
end architecture RTL;
```

The result of the program can be seen on the waveform, by checking pins signal.

It can be seen that pins(9 downto 0) copies the values of pins(19 downto 10).

![](images/screenshot_2026-12-13_18-46-09.png)
