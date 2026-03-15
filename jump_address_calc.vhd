library ieee;
use ieee.std_logic_1164.all;

entity jump_address_calc is
    port(
        instr_25_0  : in  std_logic_vector(25 downto 0);
        pc_plus4    : in  std_logic_vector(31 downto 0);
        jump_addr   : out std_logic_vector(31 downto 0)
    );
end jump_address_calc;

architecture structural of jump_address_calc is
begin
    jump_addr(31 downto 28) <= pc_plus4(31 downto 28);
    jump_addr(27 downto 2) <= instr_25_0(25 downto 0);
    jump_addr(1)           <= '0';
    jump_addr(0)           <= '0';

end architecture;