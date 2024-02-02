library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity scratch_slave_32_bits_rw is
    Port ( clk 			: in STD_LOGIC;
           reset 			: in STD_LOGIC;
           read 			: in STD_LOGIC;
           readdata 		: out STD_LOGIC_VECTOR(31 downto 0);
           write 			: in STD_LOGIC;
           writedata 	: in STD_LOGIC_VECTOR(31 downto 0);
			  -- CONDUIT
           hps_to_fpga_32_bits : out STD_LOGIC_VECTOR(31 downto 0)
			  );
end scratch_slave_32_bits_rw;

architecture Behavioral of scratch_slave_32_bits_rw is
    signal arbitrary_constant : STD_LOGIC_VECTOR(31 downto 0) := "10100101101001011010010110100101";
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if read = '1' then
                readdata <= arbitrary_constant;
            elsif write = '1' then
                hps_to_fpga_32_bits <= writedata;
            end if;
        end if;
    end process;
end Behavioral;