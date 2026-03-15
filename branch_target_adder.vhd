library ieee;
use ieee.std_logic_1164.all;

entity branch_target_adder is
    port(
        pc_plus4   : in  std_logic_vector(31 downto 0);
        offset     : in  std_logic_vector(31 downto 0);  
        branch_target : out std_logic_vector(31 downto 0) 
    );
end branch_target_adder;

architecture rtl of branch_target_adder is

    component full_adder is
        port(
            A    : in  std_logic;
            B    : in  std_logic;
            Cin  : in  std_logic;
            Sum  : out std_logic;
            Cout : out std_logic
        );
    end component;

    signal carry : std_logic_vector(32 downto 0);

begin

    carry(0) <= '0';

    gen_adder: for i in 0 to 31 generate
        bit_inst: full_adder
            port map(
                A    => pc_plus4(i),
                B    => offset(i),
                Cin  => carry(i),
                Sum  => branch_target(i),
                Cout => carry(i+1)
            );
    end generate;

end architecture;
