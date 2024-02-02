--------------------------------------------------------------------------------
--	  Autor: 			  Guillermo H. Bustos, ghernanbustos@gmail.com
--   FileName:         ip_wrapperBis.vhdl
--   Design Software:  Quartus Prime Lite Edition 22.1 Std Edition
--	  Working place:    Universidad Nacional de Cordoba - FAMAF - LARTE
--   Project: 			  Dixital 
--	  Company: 			  Trovintek
--   Version History
--   	Version 2.0 11/2023 
--	
--	  Brief: 
--		
--		ip wrapper check the right function in C to manage comunication peripherals

--------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.all;

entity ip_wrapperBis is 
	port(
		-------- Avalon Bus 
		avs_s1_address 	: in 	std_logic_vector(4 downto 0) 		:= (others => '0'); -- Op Code
		avs_s1_read			: in	std_logic 						 		:= '0';
		avs_s1_write		: in 	std_logic 						 		:= '0';
		avs_s1_readdata	: out std_logic_vector(31 downto 0);
		avs_s1_writedata 	: in 	std_logic_vector(31 downto 0) 	:= (others => '0');
		clk					: in 	std_logic 						 		:= '0';
		reset					: in 	std_logic 						 		:= '0';
		-------- CONDUITS from hps to ipcore
		leds_state_read_bis		: in  std_logic_vector (31 downto 0) 	:= (others => '0');	
		leds_state_out_bis		: out std_logic_vector (31 downto 0) 	:= (others => '0')	
	);
end ip_wrapperBis;

ARCHITECTURE behavioral OF ip_wrapperBis IS
begin

wrapper:	process(clk, reset)
	begin
	if (reset = '0') then
		leds_state_out_bis  <= (others => '0');
	elsif (rising_edge(clk)) then -- edge sensitive
		if (avs_s1_read = '1') then
			case avs_s1_address is
				when "00000" => 
					avs_s1_readdata <= leds_state_read_bis;
				when "00001" => 
					avs_s1_readdata <= "000000000000000000000000" & "00000001";
				when "00010" => 
					avs_s1_readdata <= "000000000000000000000000" & "00000001";
				when "00100" => 
					avs_s1_readdata <= "000000000000000000000000" & "00000011"; -- External asigned value
				when "01000" => 
					avs_s1_readdata <= "000000000000000000000000" & "00000001";
				when "10000" => 
					avs_s1_readdata <= "000000000000000000000000" & "00000000"; -- External asigned value 
				when others =>
					avs_s1_readdata <= (others => '0');
			end case;
		elsif (avs_s1_write = '1') then 
			case avs_s1_address is
				when "00000" => 								-- 0x0001
					leds_state_out_bis <= avs_s1_writedata;
				when "00001" => 								-- 0x0002
					leds_state_out_bis <= "000000000000000000000000" & "00110011"; 
				when "00010" => 								-- 0x0002
					leds_state_out_bis <= "000000000000000000000000" & "00100011"; 
				when "00100" => 								-- 0x0004
					leds_state_out_bis <= "000000000000000000000000" & "11100011";
				when "01000" => 								-- 0x0008
					leds_state_out_bis <= "000000000000000000000000" & "00000011";
				when "10000" => 								-- 0x0008
					leds_state_out_bis <= "000000000000000000000000" & "00000111";
				when others =>
					leds_state_out_bis <= (others => '0');
			end case;
		end if;
	end if;
	end process wrapper;
end behavioral;