library ieee;
use ieee.std_logic_1164.all;

entity singleCycleProc is
    port(
        GClock         : in  std_logic;                     
        GResetBar         : in  std_logic;                      

        InstructionOut : out std_logic_vector(31 downto 0);  

        PCOut          : out std_logic_vector(31 downto 0); 
        ALUResultOut   : out std_logic_vector(31 downto 0);  
        ReadData1Out   : out std_logic_vector(31 downto 0);  
        ReadData2Out   : out std_logic_vector(31 downto 0);  
        WriteDataOut   : out std_logic_vector(31 downto 0);  

        RegDstOut      : out std_logic;                     
        JumpOut        : out std_logic;                     
        BranchOut      : out std_logic;                      
        BranchNEOut    : out std_logic;                      
        MemReadOut     : out std_logic;
        MemtoRegOut    : out std_logic;
        ALUOpOut       : out std_logic_vector(1  downto 0);
        ALUSrcOut      : out std_logic;
        MemWriteOut    : out std_logic;
        RegWriteOut    : out std_logic;
        ZeroOut        : out std_logic 
    );
end entity;

architecture structural of singleCycleProc is


    component PC is
        generic(n : integer := 32);
        port(
            i_clock    : in  std_logic;
            i_resetBar : in  std_logic;
            i_load     : in  std_logic;
            i_data     : in  std_logic_vector(n-1 downto 0);
            o_q        : out std_logic_vector(n-1 downto 0)
        );
    end component;

    component pc_inc_alu is
        port(
            pc_in  : in  std_logic_vector(31 downto 0);
            pc_out : out std_logic_vector(31 downto 0)
        );
    end component;

    component instructionmemory is
        port(
            address : in  std_logic_vector(7 downto 0);
            q       : out std_logic_vector(31 downto 0)
        );
    end component;

    component main_control is
        port(
            opcode   : in  std_logic_vector(5 downto 0);
            RegDst   : out std_logic;
            Jump     : out std_logic;
            Branch   : out std_logic;
            BranchNE : out std_logic;
            MemtoReg : out std_logic;
            ALUSrc   : out std_logic;
            MemRead  : out std_logic;
            MemWrite : out std_logic;
            RegWrite : out std_logic;
            ALUOp    : out std_logic_vector(1 downto 0)
        );
    end component;

    component register_file is
        port(
            clk       : in  std_logic;
            reset     : in  std_logic;
            RegWrite  : in  std_logic;
            ReadReg1  : in  std_logic_vector(2 downto 0);
            ReadReg2  : in  std_logic_vector(2 downto 0);
            WriteReg  : in  std_logic_vector(2 downto 0);
            WriteData : in  std_logic_vector(31 downto 0);
            ReadData1 : out std_logic_vector(31 downto 0);
            ReadData2 : out std_logic_vector(31 downto 0)
        );
    end component;

    component sign_ext is
        port(
            imm16 : in  std_logic_vector(15 downto 0);
            imm32 : out std_logic_vector(31 downto 0)
        );
    end component;

    component alu_control is
        port(
            ALUOp      : in  std_logic_vector(1 downto 0);
            instruction      : in  std_logic_vector(5 downto 0);
            ALUControl : out std_logic_vector(2 downto 0)
        );
    end component;

    component zeroALU is
        port(
            A          : in  std_logic_vector(31 downto 0);
            B          : in  std_logic_vector(31 downto 0);
            ALUControl : in  std_logic_vector(2 downto 0);
            Zero       : out std_logic;
            Result     : out std_logic_vector(31 downto 0)
        );
    end component;

    component data_memory is
        port(
            clk       : in  std_logic;
            MemRead   : in  std_logic;
            MemWrite  : in  std_logic;
            Address   : in  std_logic_vector(7 downto 0);
            WriteData : in  std_logic_vector(31 downto 0);
            ReadData  : out std_logic_vector(31 downto 0)
        );
    end component;

    component mux2to1_Generic is
        generic(N : integer := 32);
        port(
            A : in  std_logic_vector(N-1 downto 0);
            B : in  std_logic_vector(N-1 downto 0);
            S : in  std_logic;
            Y : out std_logic_vector(N-1 downto 0)
        );
    end component;

    component jump_address_calc is
        port(
            instr_25_0 : in  std_logic_vector(25 downto 0);
            pc_plus4   : in  std_logic_vector(31 downto 0);
            jump_addr  : out std_logic_vector(31 downto 0)
        );
    end component;

    component branch_target_adder is
        port(
            pc_plus4      : in  std_logic_vector(31 downto 0);
            offset        : in  std_logic_vector(31 downto 0);
            branch_target : out std_logic_vector(31 downto 0)
        );
    end component;

  
    signal w_pc               : std_logic_vector(31 downto 0);
    signal w_pc_plus4         : std_logic_vector(31 downto 0);
    signal w_pc_after_branch  : std_logic_vector(31 downto 0);
    signal w_pc_next          : std_logic_vector(31 downto 0);
    signal w_instruction      : std_logic_vector(31 downto 0);

    signal w_sign_ext         : std_logic_vector(31 downto 0);
    signal w_sign_ext_sl2     : std_logic_vector(31 downto 0);  
    signal w_branch_target    : std_logic_vector(31 downto 0);
    signal w_jump_addr        : std_logic_vector(31 downto 0);

    
    signal w_write_reg        : std_logic_vector(2 downto 0);
    signal w_read_data1       : std_logic_vector(31 downto 0);
    signal w_read_data2       : std_logic_vector(31 downto 0);
    signal w_reg_write_data   : std_logic_vector(31 downto 0);

    signal w_alu_b            : std_logic_vector(31 downto 0);
    signal w_alu_control      : std_logic_vector(2 downto 0);
    signal w_alu_result       : std_logic_vector(31 downto 0);
    signal w_alu_zero         : std_logic;

    signal w_mem_read_data    : std_logic_vector(31 downto 0);

    signal w_reg_dst          : std_logic;
    signal w_jump             : std_logic;
    signal w_branch           : std_logic;
    signal w_branch_ne        : std_logic; 
    signal w_mem_to_reg       : std_logic;
    signal w_alu_src          : std_logic;
    signal w_mem_read         : std_logic;
    signal w_mem_write        : std_logic;
    signal w_reg_write        : std_logic;
    signal w_alu_op           : std_logic_vector(1 downto 0);

    signal w_pc_src           : std_logic;

begin

    u_PC: PC
        generic map(n => 32)
        port map(
            i_clock    => GClock,
            i_resetBar => GResetBar,
            i_load     => '1',
            i_data     => w_pc_next,
            o_q        => w_pc
        );

    
    u_PC_INC: pc_inc_alu
        port map(
            pc_in  => w_pc,
            pc_out => w_pc_plus4
        );

   
    u_IMEM: instructionmemory
        port map(
            address => w_pc(7 downto 0),
            q       => w_instruction
        );

    InstructionOut <= w_instruction;


    u_CTRL: main_control
        port map(
            opcode   => w_instruction(31 downto 26),
            RegDst   => w_reg_dst,
            Jump     => w_jump,
            Branch   => w_branch,
            BranchNE => w_branch_ne,
            MemtoReg => w_mem_to_reg,
            ALUSrc   => w_alu_src,
            MemRead  => w_mem_read,
            MemWrite => w_mem_write,
            RegWrite => w_reg_write,
            ALUOp    => w_alu_op
        );

    BranchOut    <= w_branch;
    BranchNEOut  <= w_branch_ne;
    MemWriteOut  <= w_mem_write;
    RegWriteOut  <= w_reg_write;
    RegDstOut    <= w_reg_dst;
    JumpOut      <= w_jump;
    MemReadOut   <= w_mem_read;
    MemtoRegOut  <= w_mem_to_reg;
    ALUOpOut     <= w_alu_op;
    ALUSrcOut    <= w_alu_src;

    u_MUX_WREG: mux2to1_Generic
        generic map(N => 3)
        port map(
            A => w_instruction(18 downto 16),   
            B => w_instruction(13 downto 11),
            S => w_reg_dst,
            Y => w_write_reg
        );

    u_REGFILE: register_file
        port map(
            clk       => GClock,
            reset     => GResetBar,
            RegWrite  => w_reg_write,
            ReadReg1  => w_instruction(23 downto 21),
            ReadReg2  => w_instruction(18 downto 16),
            WriteReg  => w_write_reg,
            WriteData => w_reg_write_data,
            ReadData1 => w_read_data1,
            ReadData2 => w_read_data2
        );


    u_SIGNEXT: sign_ext
        port map(
            imm16 => w_instruction(15 downto 0),
            imm32 => w_sign_ext
        );

    w_sign_ext_sl2 <= w_sign_ext(29 downto 0) & "00";

   
    u_BTA: branch_target_adder
        port map(
            pc_plus4      => w_pc_plus4,
            offset        => w_sign_ext_sl2,
            branch_target => w_branch_target
        );


    u_JUMP_CALC: jump_address_calc
        port map(
            instr_25_0 => w_instruction(25 downto 0),
            pc_plus4   => w_pc_plus4,
            jump_addr  => w_jump_addr
        );

    u_MUX_ALUSRC: mux2to1_Generic
        generic map(N => 32)
        port map(
            A => w_read_data2,
            B => w_sign_ext,
            S => w_alu_src,
            Y => w_alu_b
        );

  
    u_ALUCTRL: alu_control
        port map(
            ALUOp      => w_alu_op,
            instruction      => w_instruction(5 downto 0),
            ALUControl => w_alu_control
        );

    u_ALU: zeroALU
        port map(
            A          => w_read_data1,
            B          => w_alu_b,
            ALUControl => w_alu_control,
            Zero       => w_alu_zero,
            Result     => w_alu_result
        );

    ZeroOut <= w_alu_zero;

    u_DMEM: data_memory
        port map(
            clk       => GClock,
            MemRead   => w_mem_read,
            MemWrite  => w_mem_write,
            Address   => w_alu_result(7 downto 0),
            WriteData => w_read_data2,
            ReadData  => w_mem_read_data
        );

    u_MUX_MEMTOREG: mux2to1_Generic
        generic map(N => 32)
        port map(
            A => w_alu_result,
            B => w_mem_read_data,
            S => w_mem_to_reg,
            Y => w_reg_write_data
        );

    w_pc_src <= (w_branch and w_alu_zero) or (w_branch_ne and (not w_alu_zero));

   
    u_MUX_BRANCH: mux2to1_Generic
        generic map(N => 32)
        port map(
            A => w_pc_plus4,
            B => w_branch_target,
            S => w_pc_src,
            Y => w_pc_after_branch
        );

  
    u_MUX_JUMP: mux2to1_Generic
        generic map(N => 32)
        port map(
            A => w_pc_after_branch,
            B => w_jump_addr,
            S => w_jump,
            Y => w_pc_next
        );


    PCOut        <= w_pc;
    ALUResultOut <= w_alu_result;
    ReadData1Out <= w_read_data1;
    ReadData2Out <= w_read_data2;
    WriteDataOut <= w_reg_write_data;

end architecture;