# System-on-Chip technology:

**System-on-Chip (SoC)** represent a powerful  embedded system paradigm able to lead with more digital blocks integration on same chip
at lower power consumption, crucial to address complex projects with efficiency. Companies like **Altera(Intel)** and **Xilinx(AMD)** offers a wide range of SoC models used by third-party 
companies like Terasic to supply the market with different kits at different levels of integration and performance. This products allows the designers to enhance projects 
performance taking advantage of low latency and parallelism capabilities with the integrated **Field Programming Gate Arrays (FPGA)** and the use of **Hard Processor 
System (HPS)** for high-level task like supporting an embedded Operation System (OS), user interfaces designs, extra pheriperals with lesser time constraints.
SoC systems are well-suited for project with real-time processing requirements; however, they require additional configuration involving 
differents programming languages and integration tools.

heterogeneous
podemos agregar en algun lado la palabara IP BLOCKS y lo flexible que hacen al desarrollo.


# Avalon Bus connection Project:
**A quienes va dirigidos/ porqué se propone este tutorial**

Both **HPS** and **FPGA** can be used separately but the key issues is the communication between both processing elements. Programming this systems
involves differents softwares provided by the manufactor. This can be difficult for those who are introducing in the use of this technologies. 
Two main softwares from the manufaturer are needed. **_Quartus®_** to program FPGA and **Qsys** system integration tool available within, for HPS **_Arm DS-5®_** ide
is provided with option of using  Arm GNU cross-toolchain for the A-profile cores. 
 - checkear como agregar esto -> ip block -control LEDs via the Avalon MM Bus Interface instantiated by a Wrapper in VHDL, rather than using the PIO Qsys module. 
 - Buscamos hacer un contraste (ver conectores) para justificar el no uso de un PIO o módulo embebido
 - Uso de VHDL
**Cierre** Because of this eterogeneus architeture mastering the SoC design Workflow is crucial to handle projects. This tutorial introduce in SoCs systems 
design in a practical approach. Programming an IP digital block to connect HPS(master) with FPGA(slave) via Avalon Bus-MM® protocol controlled by a compiled firmware running over 
[YOCTO Linux](https://en.wikipedia.org/wiki/Yocto_Project). 

This project porpuse ...
- El bus de conexión es de lo más importante - 
	Having the combination of HPS and FPGA one of the key issues is the communication between heterogeneous architectures. to ensure and optimal interconnection
	between both processing elements. TO ADDRESS THIS, a bus configuration project is propuse
- Dada la naturaleze heterogenea es necesario aprender el flujo de trabajo ya que se requieren de varias herramientas. (C compiler, Qsys para integración y quartus)
- El uso de un Wrapper para instanciar el bus y controlar multiple pherifericos o señales.
- Uso de VHDL y porqué... ES UN RTL LANGUAGE
- A quién va dirigido este tutorial, es para personas que ya tienen alguna experiencia trabajando con estos kits o están empezando. que saben algo de C y VHDL
	For those who has basic knowledge in C and VHDL languages and whants to introduce in SoC systems.

Learn the project design workflow using the Intel FPGA and Arm Toolchain suite. Configure the HPS (Hard Processor System) with Qsys (System Integration Tool) 
to control LEDs via the Avalon MM Bus Interface instantiated by a Wrapper in VHDL, rather than using the PIO Qsys module. 




<figure>
  <p align="center">
  <img src="./Images/Soc_schematic_qsys.jpg" width="700">
  <figcaption>Fig_x: DE0 Nano SoC</figcaption>
  </p>
</figure>


## Objectives

- A practical approach about the use design tools for the development of System on Chip (SoC) projects.
- Control peripherals from HPS (Hard Processor System) to FPGA using [Avalon® Memory-Mapped Interfaces](https://www.intel.com/content/www/us/en/docs/programmable/683091/22-3/memory-mapped-interfaces.html).
- Design and implement an IP Wrapper in VHDL to communicate peripherals.
- Use of embedded C elements, [HWlibs and SoCAL](https://www.rocketboards.org/foswiki/Documentation/HWLib) and [POSIX](https://en.wikipedia.org/wiki/C_POSIX_library) to write and deploy firmware in the Linux Yocto system.

In order to achieve this goals..

## License

GNU GENERAL PUBLIC LICENSE / Version 3, 29 June 2007

## Hardware System

The [DE0-Nano-SoC Kit/Atlas-SoC Kit](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=167&No=941) kit selected for this tutorial features:
	- FPGA modelo
	- HPS modelo
	- List of some pheriperals

Although it has been discontinued, it is perfectly compatible with [DE10-Nano Kit](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=165&No=1046#contents)

- Lectura de https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=167&No=941 y describir los features del kit.
- Descrbir el hardware
<figure>
  <p align="center">
  <img src="./Images/DE0_NANO_SOC.jpg" width="700">
  <figcaption>Fig_x: Physical Board</figcaption>
  </p>
</figure>

<figure>
  <p align="center">
  <img src="./Images/DE0_NANO_SOC_SCHEMATIC.png" width="700">
  <figcaption>Fig_x: Pheriperal connected diagram to the SoC</figcaption>
  </p>
</figure>

## Arm and Intel Quartus suit Enviroment
[Intel® SoC FPGA Embedded Development Suite (SoC EDS)](https://www.intel.com/content/www/us/en/docs/programmable/683187/20-1/introduction-to-the-soc-fpga-embedded.html) 

**Software Version Installed**:

Before starting to work, be sure to install all the softwares listed above
- S.O: Windows 10
- Quartus Lite Edition 22.1std  
- Soc Embedded design suite 20.1
- Arm DS ide V DS-5 Version: 5.29.3
	-  [How to add ARM GNU Toolchain to DS-5](https://developer.arm.com/documentation/102612/0100/DS-5-settings)
	-   Compiler Version: [gcc-arm-10.3-2021.07-mingw-w64-i686-arm-none-linux-gnueabihf](https://developer.arm.com/downloads/-/gnu-a/10-3-2021-07)  
- In our case we run everythin in window system hence [Windows Subsystem for Linux](https://learn.microsoft.com/en-us/windows/wsl/install) (WSL) installation is needed.


> [!WARNING]
> Run all softwares with **admin permissions** to avoid issues during ejecution or compilations.

> [!CAUTION]
> Install Windows Subsystem for Linux (WSL) to avoid issues with Qsys compilation in Quartus Software.
> `Error: border: Error during execution of script generate_hps_sdram.tcl: seq: Nios II Command Shell.bat requires Windows Subsystem for Linux (WSL) to run.`

> [!TIP]
> Videos
> https://www.intel.com/content/www/us/en/support/programmable/articles/000074066.html 
> https://www.youtube.com/watch?v=WFLDPA9v2fs  

## Build project from scratch

**Quartus and VHDL**
1.**TOP Level FILE DESIGN** this file (de0_nano_soc_baseline.vhdl in this project) is the backbone, is in charge of integrating the module 
	generated by Qsys and wires ports to control LEDs and Switches. To do so _DE0 Nano System Builder_ app, inlcuided in Terasics DE0 Nano 
	files, come in handy to generates templates with ports to be used. The apps only works with Verilog but you can traduce to VHDL manually 
	or using some A.I app. However start using the file included in this project as a reference. 

	<figure>
	  <p align="center">
	  <img src="./Images/system_builder_app.jpg" width="600">
	  <figcaption>Fig_x: System Builder app to generate code</figcaption>
	  </p>
	</figure>
	
	The code above is the _TOP LEVEL FILE_ where is all connected and integrated. The Entity code block declares physical port which connects
	SoC with pheriperals like Ethernet, USB, UART, SD .. and so on. The Architectural code block declares and instantiate Qsys module that integrates
	HPS, IP Wrapper and modules like PIO in case you use it.
	
	```
	library IEEE;
	use IEEE.STD_LOGIC_1164.ALL;
	use IEEE.STD_LOGIC_ARITH.ALL;
	use IEEE.STD_LOGIC_UNSIGNED.ALL;

	entity de0_nano_soc_baseline is
	    Port (
		-- CLOCKS 
			FPGA_CLK1_50 			: in 		STD_LOGIC; -- PIN_V11				
			HPS_KEY 			: inout 	STD_LOGIC; -- PIN_J18
			HPS_LED 			: inout 	STD_LOGIC; -- PIN_A20
		--HPS 
		  -- HPS DDR3
			HPS_DDR3_ADDR 			: out 	STD_LOGIC_VECTOR(14 downto 0);
			HPS_DDR3_BA 			: out 	STD_LOGIC_VECTOR(2 downto 0);
			...
		-- Eth
			HPS_ENET_GTX_CLK 		: out 	STD_LOGIC;
			...
		-- SD Card - Alternative Boot Option
			HPS_SD_CLK 			: out 	STD_LOGIC;
			...	  
		-- UART
			...	  
		-- hps_io_hps_io_gpio_inst_GPIOxx		  
			...
		-- USB
			...			  
		-- IP WRAPPER conduits connected to Switches for reading and LEDs for writting
				...
	    );
	end entity de0_nano_soc_baseline;

	ARCHITECTURE behaviour of de0_nano_soc_baseline is
	----- DECLARATION
	    component hps_ipwr is
		port (
			... THIS CODE IS GENERATED BY QSYS
			... Contains the pheriperals and Conduits IP wrappers PORTS
		);
	    end component hps_ipwr;
		 
	BEGIN
	-- INSTANTIATION 
	u0 : component hps_ipwr
		port map (
			... PORTMAPPING es Done by hand

		);
			  
	end behaviour ;
	```

2. **IP Wrapper:** 
- The wrapper-based approach
- Qué es un Wrapper en forma más abstracta
- porqué utilizar el propio y no el módulo PIO que también cumple la misma función. Justificar porqué utilizamos este.
- Most of the communication in current SoCs are based on buses.

The WRAPPER is an Intelectually Property (IP) core necessary to connect HPS(master) to FPGA(slave) via Avalon Bus and is able to multiplexing writing/reading signals 
to comunicate and control peripherals. Usually, communication the communication in current SoCs are based on buses where at least three groups of signals defined 
by _Address_, _Data_ and _Control_. Avalon MM bus is not the exception so:
	
	| Group of Signals              |              Signals			      |
	|-------------------------------|---------------------------------------------|
	| Address			| `avs_s0_address`			      |
	| Data				| `avs_s0_readdata, avs_s0_writedata`         |
	| Control			| `avs_s0_read, avs_s0_write`                 |
	
	There are more configurable signals avaible in Avalon Bus-MM® protocol depending on your design but the ones in the table are enough to synchronize a comunication. 
	FPGA source with three kind of Avalon Buses
	- Light weight 
	- 
	- 
	where the first one is the one used in this project.

> [!TIP]	
> Is recommended to write the ports name as named in 
> [Avalon® Interface Specifications](https://www.intel.com/content/www/us/en/docs/programmable/683091/20-1/introduction-to-the-interface-specifications.html).
> to act as a keyword to make it detectable in Qsys integration tool. However, manually configuration might be needed to ensure right functionally.

	```
	entity ip_wrapper is 
		port(
			clk		: in 	std_logic := '0';
			reset		: in 	std_logic := '0';
			-------- Avalon Bus 
			avs_s0_address 	: in 	std_logic_vector(3 downto 0) 	:= (others => '0'); -- Op Code
			avs_s0_read	: in	std_logic 			:= '0';
			avs_s0_readdata	: out std_logic_vector(31 downto 0);
			avs_s0_write	: in 	std_logic 			:= '0';
			avs_s0_writedata: in 	std_logic_vector(31 downto 0) 	:= (others => '0');
			-------- CONDUITS 
			leds_state_read	: in  std_logic_vector (31 downto 0) 	:= (others => '0');	
			leds_state_out	: out std_logic_vector (31 downto 0) 	:= (others => '0')	
		);
	end ip_wrapper;
	```
	
In this example, the wrapper is able to send and write data to concuits ports(signal outside the SoC) connected to physical devices like switches and LEDs.
Depending on the the function `alt_write_word() and alt_read_word()` sourced by HwLibs the firmware can access to the Switches and registers states (shown later). 
	
	```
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
				when "0000" => 					-- 0x0001
					leds_state_out <= avs_s0_writedata;
				when "0001" => 					-- 0x0002
					leds_state_out <= REG_0; 
				when "0010" => 					-- 0x0004
					leds_state_out <= REG_1;
				when "0011" => 					-- 0x0008
					leds_state_out <= REG_2;
				when others =>
					leds_state_out <= (others => '0');
			end case;
		end if;
	end if;
	end process wrapper;
	end behavioral;
	```
Next ip architectural diagram is shown:
	
<figure>
  <p align="center">
  <img src="./Images/ip_wrapper_diagram.jpg" width="800">
  <figcaption>Fig_x: Architectural IP Wrapper Diagram</figcaption>
  </p>
</figure>	


3. **Qsys Integration Tool**
generates the Declaration and instantiation of components declared with it. 
You have created an IP Variation in the file C:/Users/guill/OneDrive/Escritorio/QsysSocExample/FPGA-leds/hps_ipwr.qsys.
Add the .qip and .sip files after generating the IP core. The .qip will be located in <generation_directory>/synthesis/hps_ipwr.qip.

4. **Qsys Steps**
- Compile Qsys project
- Generate .h files to be used in C code. To do so use Command Shell from Soc Embedded design and execute sopc-create-header-files.
- Include .qip file generated by Qsys in the main project in Quartus.
- Execute Analysis and Synthesis.
- Run .TCL file to pin assignment.

> [!CAUTION]
> Check the bug in Quartus, some times the file is repeated Take a look to lab3 from course in references
- Start Compilation. 

<figure>
  <p align="center">
  <img src="./Images/QsysComponent_HPS_WRAPPER.jpg" width="700">
  <figcaption>Fig_x: DE0 Nano SoC</figcaption>
  </p>
</figure>


5. Generate .h files with NIOS II Command Shell
	Execute _NIOS II Command Shell_ from _C:\intelFPGA_lite\22.1std\nios2eds_ , this will open a terminal and change directory 
	to project folder, in our case  _QsysSocExample\FPGA-leds_ and execute _sopc-create-header-files_ . After the .h files were 
	created move them to _QsysSocExample\HPS-leds_
	
	
	 ```
	 #ifndef _ALTERA_HPS_0_H_
	 #define _ALTERA_HPS_0_H_

	/*
	 * This file was automatically generated by the swinfo2header utility.
	 * 
	 * Created from SOPC Builder system 'hps_ipwr' in
	 * file './hps_ipwr.sopcinfo'.
	 */

	/*
	 * This file contains macros for module 'hps_0' and devices
	 * connected to the following masters:
	 *   h2f_axi_master
	 *   h2f_lw_axi_master
	 * 
	 * Do not include this header file and another header file created for a
	 * different module or master group at the same time.
	 * Doing so may result in duplicate macro names.
	 * Instead, use the system header file which has macros with unique names.
	 */

	/*
	 * Macros for device 'wrapper_v1_0', class 'wrapper_v1'
	 * The macros are prefixed with 'WRAPPER_V1_0_'.
	 * The prefix is the slave descriptor.
	 */
	#define WRAPPER_V1_0_COMPONENT_TYPE wrapper_v1
	#define WRAPPER_V1_0_COMPONENT_NAME wrapper_v1_0
	#define WRAPPER_V1_0_BASE 0x0
	#define WRAPPER_V1_0_SPAN 64
	#define WRAPPER_V1_0_END 0x3f

	#endif /* _ALTERA_HPS_0_H_ */
	```
5. Compile the project and convert .sof to .jic files.	check boards switches modes.
  
**HPS and ARM DS-5**
1) Configure Arm DS-5 project software adding Toolchain and libraries. Only for those outside the project (HWLibs.h)
	- Method #1 (Not Recommended)
	
		Right button _Project -> Properties -> C/C++ General -> Path and Symbol -> Includes -> GNU C_ and add libraries path. 

		In HwLibs.h add `#define soc_cv_av` and `#define soc_a10` for right libraries compilation. This modify original library code so its not standar
		
		#Add picture about the location of this lines in Hwlibs.h.
	- Method #2 (Recommended)
	
		Define from Arm DS-5 symbol soc_cv_av = 1 in Path and symbol section. This avoids re write code lines as method #1 in Original HwLibs.h
		Right button _Project -> Properties -> C/C++ General -> Path and Symbol -> Includes -> GNU C_ and add libraries path. 
		
		Picture#1
			![Picture#1](./Images/Set_libraries_1.jpg)

		Picture#2
			![Picture#2](./Images/Set_libraries_2.jpg)
			
2) Start explaining the firmware is executed in a Linux distribution so C POSIX libraries are usefull to start a software. 

- Memory-mapped I/O 13.8 from libc.pdf

3) **Embedded C elements**
	- Macros
	```
	#define ALT_CAST(type, ptr)  ((type) (ptr))
	```
	```
	alt_write_word((h2p_lw_led_addr), dataTest);
	```
	If we expand the Macro:
	```
	(*((volatile uint32_t *) (((h2p_lw_led_addr)))) = (dataTest))
	```
	This means a value is loaded to register direction  _h2p_lw_led_addr_ setting bits.
	
	- HPS Peripheral Region Address Map
	```
	#define HW_REGS_BASE ( ALT_STM_OFST ) // ALT_STM_OFST= 0xfc000000 Region Peripheral
	#define HW_REGS_SPAN ( 0x04000000 ) // HW_REGS_BASE + HW_REGS_SPAN = All perfipherals address space
	#define HW_REGS_MASK ( HW_REGS_SPAN - 1 ) // to avoid overflow
	```
	
	- File Descriptor
	```
	fd = open( "/dev/mem", ( O_RDWR | O_SYNC ) ) ) == -1 )
	```	

	- Memory virtualization / Accessing FPGA hardware:
	mmap() makes a virtualization of HPS memory space that allows access from the firmware running in the Linux System.
	map the address space for the LED registers into user space so we can interact with them.
	we'll map in the entire CSR span of the HPS since we want to access various registers within that span
	“/dev/mem” is a character device file, an image of the main memory of the system. It allows you to directly access any physical address.
	```
	void *virtual_base; // A void pointer points to the memory location that may contain typeless data.
	virtual_base = mmap( NULL, HW_REGS_SPAN, ( PROT_READ | PROT_WRITE ), MAP_SHARED, fd, HW_REGS_BASE );

	```
	- Set address memory for peripheral
	```
	volatile unsigned long *h2p_lw_led_addr = NULL; //32 bits long
	h2p_lw_led_addr = virtual_base +( ( unsigned long  )( ALT_LWFPGASLVS_OFST + WRAPPER_V1_0_BASE )&( unsigned long)( HW_REGS_MASK ) );
	```
> [!CAUTION]
>  HW_REGS_MASK is mandatory to avoid Segmentation Fail during the software execution.

## C Demo Code:

## KEYWORDS
- Pointers, Preprocessor directives, Memory Mapping, memory virtualization, void pointers, pointer to null, sleep/usleep function,
POSIX


## Project folder structure:

![folders](./Images/foldertree.jpg)

## References
**C language Ebooks, Manuals and applications notes**
- [The Altera Cyclone V / Arria V Hardware Libs SoC API Reference Manual](https://www.rocketboards.org/foswiki/Documentation/HWLib).
- [Register Acces Map Cyclone V](https://www.intel.com/content/www/us/en/programmable/hps/cyclone-v/hps.html).
- [Cyclone® V Hard Processor System Technical Reference Manual](https://www.bing.com/ck/a?!&&p=07e3e8f6baaa2038JmltdHM9MTcwNTQ0OTYwMCZpZ3VpZD0yODliZThhNC0zMjBjLTZjMjQtMzg5NS1mYjBjMzNkMTZkZjEmaW5zaWQ9NTE4Mg&ptn=3&ver=2&hsh=3&fclid=289be8a4-320c-6c24-3895-fb0c33d16df1&psq=cyclone+y+hps+technical+reference+manual&u=a1aHR0cHM6Ly93d3cuaW50ZWwuY29tL3Byb2dyYW1tYWJsZS90ZWNobmljYWwtcGRmcy82ODMxMjYucGRm&ntb=1).
- [Register Acces Map Cyclone V ](https://www.intel.com/content/www/us/en/programmable/hps/cyclone-v/hps.html)

- [File Handling in C](https://www.geeksforgeeks.org/basics-file-handling-c/).
- The Linux programming interface: a Linux and UNIX system programming handbook (Good examples about using POSIX C Functions)
- [B. W. Kernighan y D. M. Ritchie, The C programming language. 1978](https://usuaris.tinet.cat/bertolin/pdfs/c_programming_language.pdf).
- [The GNU C Library Reference Manual Sandra Loosemore with Richard M. Stallman, Roland McGrath, Andrew Oram, and Ulrich Drepper.](https://www.gnu.org/software/libc/manual/pdf/libc.pdf)
- [GNU C Language Introduction and Reference Manual Richard Stallman and Trevis Rothwell plus Nelson Beebeon floating point.](https://www.gnu.org/software/c-intro-and-ref/manual/c-intro-and-ref.pdf)
- [The C Preprocessor. Richard M. Stallman, Zachary Weinberg.](https://gcc.gnu.org/onlinedocs/gcc-12.1.0/cpp.pdf) 

**FPGA / VHDL Ebooks and Manuals**

- Flynn, M. J., & Luk, W. (2011). Computer System Design: System-on-Chip. John Wiley & Sons.
- [Avalon Bus MM](https://www.intel.com/content/www/us/en/docs/programmable/683091/20-1/introduction-to-the-interface-specifications.html).
- [Qsys Intro](https://www.intel.com/content/dam/support/jp/ja/programmable/support-resources/bulk-container/pdfs/literature/hb/qts/qsys-intro.pdf).
- [Qsys GPIO vs LOANIO](https://community.intel.com/t5/Intel-Quartus-Prime-Software/The-loanIO-confusions/td-p/1489848).
- [SoC-FPGA Design Guide DE0-Nano-SoC Edition LAP – IC – EPFL Version 1.33 Sahand Kashani René Beuchat](https://github.com/sahandKashani/SoC-FPGA-Design-Guide/blob/master/DE1_SoC/SoC-FPGA%20Design%20Guide/SoC-FPGA%20Design%20Guide%20%5BDE1-SoC%20Edition%5D.pdf)

**FPGA WORKSHOPS**

- [ALTERA Workshop Series](https://www.rocketboards.org/foswiki/Documentation/AlteraSoCWorkshopSeriesCopy)
	- [SW Workshop #1 – Altera SoC SW Development Overview](https://www.rocketboards.org/foswiki/pub/Documentation/WS1IntroToAlteraSoCDevices/WS_1_Intro_To_SoC_SW_Workshop.pdf?_t=1705690506)
	- [SW Workshop #2 – Introduction to Linux on Altera SoC](https://www.rocketboards.org/foswiki/pub/Documentation/WS2LinuxKernelIntroductionForAlteraSoCDevices/WS_2_Linux_Kernel_Introduction_Workshop.pdf?_t=1705690507)
	- [SW Workshop #3 – Developing Drivers for Altera SoC Linux](https://www.rocketboards.org/foswiki/pub/Documentation/WS3DevelopingDriversForAlteraSoCLinux/WS3_Developing_Drivers_for_Altera_SoC.pdf?_t=1705690509)
- [Systems on Chip Design Toronto University Course.](https://www.ecb.torontomu.ca/~courses/coe838/)
- [Howard Mao - Tutorial](https://zhehaomao.com/blog/fpga/2013/12/29/sockit-4.html)

## About the Author
- **Author:** Electronic Engineer Guillermo H. Bustos.
- **E-MAIL:** ghbustos@famaf.unc.edu.ar / ghernanbustos@gmail.com
- **University:** FAMAF Universidad Nacional de Córdoba -[Instituto de Física Enrique Gaviola](https://www.famaf.unc.edu.ar/investigaci%C3%B3n/centros-de-investigaci%C3%B3n/instituto-de-fisica-enrique-gaviola/).
- **Location:** Córdoba - Argentina.


## Qsys and communication between FPGA and HPS
**Configure FPGA ports manually**:
In case .tcl file execution fails or doesn't assign correctly the FPGA portmap it is a good practice to set manually _PIN PLANNER_ configuration writing and modify .qsf (Quartus Setting File) in the project. Every port needs _location_ and _instance_ declaration in .qsf.
1. Example with HPS port configuration (physically connected to HPS, not FPGA):<br>

	```
	set_location_assignment PIN_J25 -to HPS_DDR3_DQ[0]
	set_instance_assignment -name IO_STANDARD "SSTL-15 CLASS I" -to HPS_DDR3_DQ[0] -tag __hps_sdram_p0 
	set_instance_assignment -name INPUT_TERMINATION "PARALLEL 50 OHM WITH CALIBRATION" -to HPS_DDR3_DQ[0] -tag __hps_sdram_p0 
	set_instance_assignment -name OUTPUT_TERMINATION "SERIES 50 OHM WITH CALIBRATION" -to HPS_DDR3_DQ[0] -tag __hps_sdram_p0
	set_instance_assignment -name PACKAGE_SKEW_COMPENSATION OFF -to HPS_DDR3_DQ[0] -tag __hps_sdram_p0
	```

2. Example FPGA port configuration (physically connected to FPGA):

	`set_location_assignment PIN_J25 -to HPS_DDR3_DQ[0]`




















