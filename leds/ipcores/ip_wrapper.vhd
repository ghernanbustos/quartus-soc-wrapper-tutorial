--------------------------------------------------------------------------------
--	  Autor: 			  Guillermo H. Bustos, ghernanbustos@gmail.com
--   FileName:         ip_wrapper.vhdl
--   Design Software:  Quartus Prime Lite Edition 22.1 Std Edition
--	  Working place:    Universidad Nacional de Cordoba - FAMAF - LARTE
--   Project: 			  Dixital 
--	  Company: 			  Trovintek
--   Version History
--   	Version 2.0 11/2023 
--	
--	  Brief: 
--		
--		ip wrapper 

--------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.all;

entity ip_wrapper is 
	port(
		avs_s0_address 	: in 	std_logic_vector(3 downto 0) 	:= (others => '0'); -- Op Code
		avs_s0_read			: in	std_logic 						 	:= '0';
		avs_s0_write		: in 	std_logic 						 	:= '0';
		avs_s0_readdata	: out std_logic_vector(7 downto 0);
		avs_s0_writedata 	: in 	std_logic_vector(7 downto 0) 	:= (others => '0');
		clk					: in 	std_logic 						 	:= '0';
		reset					: in 	std_logic 						 	:= '0';
		---------------------------------
		leds_state_read	: in  std_logic_vector (7 downto 0) := (others => '0');	
		leds_state_out		: out std_logic_vector (7 downto 0) := (others => '0')	
	);
end ip_wrapper;

ARCHITECTURE behavioral OF ip_wrapper IS
begin

wrapper:	process(clk, reset)
	begin
	if (reset = '0') then
		leds_state_out  <= (others => '0');
	elsif (rising_edge(clk)) then -- edge sensitive
		if (avs_s0_read = '1') then
			case avs_s0_address is
				when "0000" => 
					avs_s0_readdata <= "00000000"; -- External asigned value
				when "0010" => 
					avs_s0_readdata <= "00000001";
				when "0100" => 
					avs_s0_readdata <= "00000011"; -- External asigned value
				when "1000" => 
					avs_s0_readdata <= "00000001";
				when others =>
					avs_s0_readdata <= (others => '0');
			end case;
		elsif (avs_s0_write = '1') then 
			case avs_s0_address is
				when "0000" => 								-- 0x0001
					leds_state_out <= avs_s0_writedata;
				when "0010" => 								-- 0x0002
					leds_state_out <= "00110011"; 
				when "0100" => 								-- 0x0004
					leds_state_out <= "11100011";
				when "1000" => 								-- 0x0008
					leds_state_out <= "00000011";
				when others =>
					leds_state_out <= (others => '0');
			end case;
		end if;
	end if;
	end process wrapper;
end behavioral;