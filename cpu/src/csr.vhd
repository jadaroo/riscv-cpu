library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity csr is
    port(
        clk      : in  std_logic;
        csr_op   : in  std_logic_vector(1 downto 0);
        csr_src  : in  std_logic;
        csr_we   : in  std_logic;
        rs1_data : in  std_logic_vector(31 downto 0);
        uimm     : in  std_logic_vector(4 downto 0);
        csr_out  : out std_logic_vector(31 downto 0);
        is_mret  : in  std_logic;
        csr_adr  : in  std_logic_vector(11 downto 0);
        pc_csr   : in  std_logic_vector(31 downto 0);
        meip     : in std_logic
    );
end entity csr;

architecture RTL of csr is
    signal csr_reg  : std_logic_vector(31 downto 0) := (others => '0');
    signal mstatus  : std_logic_vector(31 downto 0) := (others => '0');
    signal mie      : std_logic_vector(31 downto 0) := (others => '0');
    signal mtvec    : std_logic_vector(31 downto 0) := (others => '0');
    signal mepc     : std_logic_vector(31 downto 0) := (others => '0');
    signal mcause   : std_logic_vector(31 downto 0) := (others => '0');
    signal mip      : std_logic_vector(31 downto 0) := (others => '0');
    signal take_irq : STD_LOGIC                     := '0';
    signal ready    : std_logic_vector(31 downto 0) := (others => '0');
    signal n        : integer range 0 to 31         := 0;

    constant MEI_IDX : integer := 11;
    constant MTI_IDX : integer := 7;
    constant MSI_IDX : integer := 3;

    alias ready_msi : std_logic is ready(MSI_IDX);   -- machine software interrupt
    alias ready_mti : std_logic is ready(MTI_IDX);   -- machine timer interrupt
    alias ready_mei : std_logic is ready(MEI_IDX);  -- machine external interrupt
begin
    mip <= (11 => meip, others => '0');

    process(all)
    begin
        ready <= mie and mip;

        if mstatus(3) = '1' and ready /= x"00000000" then --irq is waiting
            take_irq <= '1';
            if ready_mei = '1' then
                n <= MEI_IDX;
            elsif ready_msi = '1' then
                n <= MSI_IDX;
            elsif ready_mti = '1' then
                n <= MTI_IDX;
            end if;
        end if;
    end process;

    process(clk)
    begin
        
    end process;

end architecture RTL;
