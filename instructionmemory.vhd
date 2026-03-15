library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity instructionmemory is
    port (
        address : in  std_logic_vector(7 downto 0);
        q       : out std_logic_vector(31 downto 0)
    );
end entity;

architecture rtl of instructionmemory is
begin
    process(address)
    begin
        case address is
            when x"00" => q <= x"8C020000"; -- lw $2, 0($0)
            when x"04" => q <= x"8C030001"; -- lw $3, 1($0)
            when x"08" => q <= x"00430822"; -- sub $1, $2, $3
            when x"0C" => q <= x"00232025"; -- or $4, $1, $3
            when x"10" => q <= x"AC040003"; -- sw $4, 3($0)
            when x"14" => q <= x"00430820"; -- add $1, $2, $3
            when x"18" => q <= x"AC010004"; -- sw $1, 4($0)
            when x"1C" => q <= x"8C020003"; -- lw $2, 3($0)
            when x"20" => q <= x"8C030004"; -- lw $3, 4($0)
            when x"24" => q <= x"0800000B"; -- j 11
            when x"28" => q <= x"1021FFF5"; -- beq $1,$1,-11
            when x"2C" => q <= x"1021FFF7"; -- beq $1,$2,-8
            when others => q <= x"00000000"; -- nop
        end case;
    end process;
end architecture;