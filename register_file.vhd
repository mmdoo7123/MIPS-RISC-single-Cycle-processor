--------------------------------------------------------------------------------
-- register_file.vhd
-- 8-entry x 32-bit register file for the 32-bit single-cycle MIPS processor.
-- Register $0 is hardwired to 0 (writes are ignored).
--
-- Read ports  : asynchronous, implemented with thirtytwoBit8to1Mux
-- Write port  : synchronous (rising-edge clock, active-low async reset)
-- Addressing  : 3-bit (lower 3 bits of the 5-bit MIPS register field)
--
-- Structural implementation:
--   - 8 instances of genericRegister (32-bit wide, reg 0 never loaded)
--   - 2 instances of thirtytwoBit8to1Mux for the two asynchronous read ports
--   - Write-enable decoder (one AND gate per register)
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity register_file is
    port(
        clk        : in  std_logic;
        reset      : in  std_logic;                       -- Active-low async reset
        RegWrite   : in  std_logic;
        ReadReg1   : in  std_logic_vector(2 downto 0);   -- rs[2:0]
        ReadReg2   : in  std_logic_vector(2 downto 0);   -- rt[2:0]
        WriteReg   : in  std_logic_vector(2 downto 0);   -- destination[2:0]
        WriteData  : in  std_logic_vector(31 downto 0);  -- data to write
        ReadData1  : out std_logic_vector(31 downto 0);  -- first  read port
        ReadData2  : out std_logic_vector(31 downto 0)   -- second read port
    );
end entity;

architecture structural of register_file is

    component genericRegister is
        generic(n : integer := 8);
        port(
            i_clock    : in  std_logic;
            i_resetBar : in  std_logic;
            i_load     : in  std_logic;
            i_data     : in  std_logic_vector(n-1 downto 0);
            o_q        : out std_logic_vector(n-1 downto 0)
        );
    end component;

    component thirtytwoBit8to1Mux is
        port(
            data_in0  : in  std_logic_vector(31 downto 0);
            data_in1  : in  std_logic_vector(31 downto 0);
            data_in2  : in  std_logic_vector(31 downto 0);
            data_in3  : in  std_logic_vector(31 downto 0);
            data_in4  : in  std_logic_vector(31 downto 0);
            data_in5  : in  std_logic_vector(31 downto 0);
            data_in6  : in  std_logic_vector(31 downto 0);
            data_in7  : in  std_logic_vector(31 downto 0);
            select_in : in  std_logic_vector(2 downto 0);
            mux_out   : out std_logic_vector(31 downto 0)
        );
    end component;

    -- Outputs of the 8 storage elements
    type reg_array_t is array(0 to 7) of std_logic_vector(31 downto 0);
    signal w_reg_q : reg_array_t;

    -- Per-register write enables
    signal w_we : std_logic_vector(7 downto 0);

begin

    ---------------------------------------------------------------------------
    -- Write-enable one-hot decoder
    --   w_we(i) = RegWrite AND (WriteReg = i)
    --   Register 0 is never written (hardwired zero).
    ---------------------------------------------------------------------------
    gen_we: for i in 0 to 7 generate
        w_we(i) <= RegWrite when (unsigned(WriteReg) = to_unsigned(i, 3) and i /= 0)
                   else '0';
    end generate;

    ---------------------------------------------------------------------------
    -- Register 0: permanently zero — no storage needed
    ---------------------------------------------------------------------------
    w_reg_q(0) <= (others => '0');

    ---------------------------------------------------------------------------
    -- Registers 1..7: each a 32-bit genericRegister
    ---------------------------------------------------------------------------
    gen_regs: for i in 1 to 7 generate
        u_reg: genericRegister
            generic map(n => 32)
            port map(
                i_clock    => clk,
                i_resetBar => reset,
                i_load     => w_we(i),
                i_data     => WriteData,
                o_q        => w_reg_q(i)
            );
    end generate;

    ---------------------------------------------------------------------------
    -- Read port 1: asynchronous mux selecting one of 8 registers
    ---------------------------------------------------------------------------
    u_MUX_RD1: thirtytwoBit8to1Mux
        port map(
            data_in0  => w_reg_q(0),
            data_in1  => w_reg_q(1),
            data_in2  => w_reg_q(2),
            data_in3  => w_reg_q(3),
            data_in4  => w_reg_q(4),
            data_in5  => w_reg_q(5),
            data_in6  => w_reg_q(6),
            data_in7  => w_reg_q(7),
            select_in => ReadReg1,
            mux_out   => ReadData1
        );

    ---------------------------------------------------------------------------
    -- Read port 2: asynchronous mux selecting one of 8 registers
    ---------------------------------------------------------------------------
    u_MUX_RD2: thirtytwoBit8to1Mux
        port map(
            data_in0  => w_reg_q(0),
            data_in1  => w_reg_q(1),
            data_in2  => w_reg_q(2),
            data_in3  => w_reg_q(3),
            data_in4  => w_reg_q(4),
            data_in5  => w_reg_q(5),
            data_in6  => w_reg_q(6),
            data_in7  => w_reg_q(7),
            select_in => ReadReg2,
            mux_out   => ReadData2
        );

end architecture;