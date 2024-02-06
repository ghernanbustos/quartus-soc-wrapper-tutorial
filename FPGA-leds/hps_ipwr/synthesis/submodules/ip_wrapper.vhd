--------------------------------------------------------------------------------
--	  Autor: 			  Guillermo H. Bustos, ghernanbustos@gmail.com
--   FileName:         ip_wrapper.vhdl
--   Design Software:  Quartus Prime Lite Edition 22.1 Std Edition
--	  Company:    Universidad Nacional de Cordoba - FAMAF - LARTE
--   Project: 			  Dixital 
--	  Company: 			  Trovintek
--   Version History
--   	Version 2.0 11/2023 
--	
--	  Brief: 
--		
--		ip wrapper to mux different modules or data frames

--------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.all;

entity ip_wrapper is 
	port(
		clk					: in 	std_logic 						 		:= '0';
		reset					: in 	std_logic 						 		:= '0';
		-------- Avalon Bus 
		avs_s0_address 	: in 	std_logic_vector(3 downto 0) 		:= (others => '0'); -- Op Code
		avs_s0_read			: in	std_logic 						 		:= '0';
		avs_s0_readdata	: out std_logic_vector(31 downto 0);
		avs_s0_write		: in 	std_logic 						 		:= '0';
		avs_s0_writedata 	: in 	std_logic_vector(31 downto 0) 	:= (others => '0');
		-------- CONDUITS from hps to ipcore
		leds_state_read	: in  std_logic_vector (31 downto 0) 	:= (others => '0');	
		leds_state_out		: out std_logic_vector (31 downto 0) 	:= (others => '0')	
	);
end ip_wrapper;

ARCHITECTURE behavioral OF ip_wrapper IS
signal REG_0 : STD_LOGIC_VECTOR(31 downto 0) := "10100101101001011010010110100001";
signal REG_1 : STD_LOGIC_VECTOR(31 downto 0) := "10100101101001011010010110100010";
signal REG_2 : STD_LOGIC_VECTOR(31 downto 0) := "10100101101001011010010110100011";

begin
wrapper:	process(clk, reset)
	begin
	if (reset = '0') then
		leds_state_out  <= (others => '0');
	elsif (rising_edge(clk)) then -- edge sensitive
		if (avs_s0_read = '1') then -- Set right PORT config in Qsys module section
			case avs_s0_address is
				when "0000" => 
					avs_s0_readdata <= leds_state_read; -- External asigned value 
				when "0001" => 
					avs_s0_readdata <= REG_0; -- Register Value
				when "0010" => 
					avs_s0_readdata <= REG_1; -- Register Value
				when "0011" => 
					avs_s0_readdata <= REG_2; -- Register Value
				when others => 
					avs_s0_readdata <= (others => '0'); 
			end case;
		elsif (avs_s0_write = '1') then -- Set right PORT config in Qsys module section
			case avs_s0_address is
				when "0000" => 								-- 0x0000
					leds_state_out <= avs_s0_writedata;
				when "0001" => 								-- 0x0001
					leds_state_out <= REG_0; 
				when "0010" => 								-- 0x0002
					leds_state_out <= REG_1;
				when "0011" => 								-- 0x0003
					leds_state_out <= REG_2;
				when others =>
					leds_state_out <= (others => '0');
			end case;
		end if;
	end if;
	end process wrapper;
end behavioral;
