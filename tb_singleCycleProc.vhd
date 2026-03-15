library ieee;
use ieee.std_logic_1164.all;

entity tb_singleCycleProc is
end entity;

architecture sim of tb_singleCycleProc is

    component MIPSsinglecycleprocessor is
        port(
            GClock         : in  std_logic;
            GReset         : in  std_logic;
            ValueSelect    : in  std_logic_vector(2 downto 0);
            MuxOut         : out std_logic_vector(31 downto 0);
            InstructionOut : out std_logic_vector(31 downto 0);
            BranchOut      : out std_logic;
            ZeroOut        : out std_logic;
            MemWriteOut    : out std_logic;
            RegWriteOut    : out std_logic
        );
    end component;

    -- inputs
    signal GClock      : std_logic := '0';
    signal GReset      : std_logic := '0';
    signal ValueSelect : std_logic_vector(2 downto 0) := "000";

    -- outputs
    signal MuxOut         : std_logic_vector(31 downto 0);
    signal InstructionOut : std_logic_vector(31 downto 0);
    signal BranchOut      : std_logic;
    signal ZeroOut        : std_logic;
    signal MemWriteOut    : std_logic;
    signal RegWriteOut    : std_logic;

    -- clock period
    constant CLK_PERIOD : time := 20 ns;

begin

    -- instantiate processor
    DUT: MIPSsinglecycleprocessor
        port map(
            GClock         => GClock,
            GReset         => GReset,
            ValueSelect    => ValueSelect,
            MuxOut         => MuxOut,
            InstructionOut => InstructionOut,
            BranchOut      => BranchOut,
            ZeroOut        => ZeroOut,
            MemWriteOut    => MemWriteOut,
            RegWriteOut    => RegWriteOut
        );

    -- clock generation
    clk_process: process
    begin
        GClock <= '0';
        wait for CLK_PERIOD/2;
        GClock <= '1';
        wait for CLK_PERIOD/2;
    end process;

    -- stimulus process
    stim_process: process
    begin

        -- apply reset
        GReset <= '0';
        wait for CLK_PERIOD * 2;
        GReset <= '1';
        wait for CLK_PERIOD;
        GReset <= '0';  -- active low reset released
        -- Note: change to GReset <= '1' if your reset is active high

        -- let processor run through benchmark program
        -- lw $2, 0        → cycle 1
        -- lw $3, 1        → cycle 2
        -- sub $1, $2, $3  → cycle 3
        -- or $4, $1, $3   → cycle 4
        -- sw $4, 3        → cycle 5
        -- add $1, $2, $3  → cycle 6
        -- sw $1, 4        → cycle 7
        -- lw $2, 3        → cycle 8
        -- lw $3, 4        → cycle 9
        -- j 11            → cycle 10
        -- beq $1,$1,-44   → cycle 11
        -- beq $1,$2,-8    → cycle 12

        -- check PC value (ValueSelect = 000)
        ValueSelect <= "000";
        wait for CLK_PERIOD * 3;  -- after 3 instructions

        -- check ALU result (ValueSelect = 001)
        ValueSelect <= "001";
        wait for CLK_PERIOD;

        -- check ReadData1 (ValueSelect = 010)
        ValueSelect <= "010";
        wait for CLK_PERIOD;

        -- check ReadData2 (ValueSelect = 011)
        ValueSelect <= "011";
        wait for CLK_PERIOD;

        -- check WriteData (ValueSelect = 100)
        ValueSelect <= "100";
        wait for CLK_PERIOD;

        -- check control signals (ValueSelect = 101)
        ValueSelect <= "101";
        wait for CLK_PERIOD;

        -- run enough cycles to complete benchmark
        -- j instruction loops back so run for many cycles
        ValueSelect <= "000";
        wait for CLK_PERIOD * 50;

        -- verify final state
        -- after benchmark: $1=$2=$3=FF, memory(03)=FF, memory(04)=FF
        -- check $1 via ReadData1
        ValueSelect <= "010";
        wait for CLK_PERIOD;
        assert MuxOut = x"000000FF"
            report "FAIL: $1 should be FF" severity error;

        -- check $2 via ReadData2
        ValueSelect <= "011";
        wait for CLK_PERIOD;
        assert MuxOut = x"000000FF"
            report "FAIL: $2 should be FF" severity error;

        -- check zero flag during beq $1,$2
        assert ZeroOut = '1'
            report "FAIL: Zero should be 1 when $1 = $2" severity error;

        report "SIMULATION COMPLETE" severity note;
        wait;

    end process;

end architecture;