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

