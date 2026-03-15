library ieee;
use ieee.std_logic_1164.all;

entity control_unit is
    port(
        opcode    : in  std_logic_vector(5 downto 0);

        RegDst    : out std_logic;
        ALUSrc    : out std_logic;
        MemtoReg  : out std_logic;
        RegWrite  : out std_logic;
        MemRead   : out std_logic;
        MemWrite  : out std_logic;
        Branch    : out std_logic;
        Jump      : out std_logic;
        ALUOp1    : out std_logic;
        ALUOp0    : out std_logic
    );
end entity;

architecture structural of control_unit is

    signal op5, op4, op3, op2, op1, op0 : std_logic;

    signal Rtype_s, LW_s, SW_s, BEQ_s, J_s : std_logic;

begin
    op5 <= opcode(5);
    op4 <= opcode(4);
    op3 <= opcode(3);
    op2 <= opcode(2);
    op1 <= opcode(1);
    op0 <= opcode(0);

    ----------------------------------------------------------------
    -- R-type = 000000
    ----------------------------------------------------------------
    Rtype_s <= (not op5) and (not op4) and (not op3) and
               (not op2) and (not op1) and (not op0);

    ----------------------------------------------------------------
    -- lw = 100011
    ----------------------------------------------------------------
    LW_s <= op5 and (not op4) and (not op3) and
            (not op2) and op1 and op0;

    ----------------------------------------------------------------
    -- sw = 101011
    ----------------------------------------------------------------
    SW_s <= op5 and (not op4) and op3 and
            (not op2) and op1 and op0;

    ----------------------------------------------------------------
    -- beq = 000100
    ----------------------------------------------------------------
    BEQ_s <= (not op5) and (not op4) and (not op3) and
             op2 and (not op1) and (not op0);

    ----------------------------------------------------------------
    -- j = 000010
    ----------------------------------------------------------------
    J_s <= (not op5) and (not op4) and (not op3) and
           (not op2) and op1 and (not op0);

    ----------------------------------------------------------------
    -- Control Signals (exactly as specified)
    ----------------------------------------------------------------

    RegDst   <= Rtype_s;

    ALUSrc   <= LW_s or SW_s;

    MemtoReg <= LW_s;

    RegWrite <= Rtype_s or LW_s;

    MemRead  <= LW_s;

    MemWrite <= SW_s;

    Branch   <= BEQ_s;

    Jump     <= J_s;

    ALUOp1   <= Rtype_s;

    ALUOp0   <= BEQ_s;

end architecture;