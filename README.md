# System-on-Chip technology:
<p align="justify"> 
<b>System-on-Chip (SoC)</b> represents a powerful  embedded system paradigm able to integrate a high number of digital blocks on the same chip
at lower power consumption, which is crucial to address complex projects with efficiency. Companies like <b>Altera(Intel)</b> and <b>Xilinx(AMD)</b> offers a wide range of SoC chips used by third-party 
companies like Terasic to supply the market with different kits at different levels of integration and performance. This product allows the designers to enhance project 
performance by taking advantage of low latency and parallelism capabilities with the integrated <b>Field Programming Gate Arrays (FPGA)</b> and the use of <b>Hard Processor 
System (HPS)</b> for high-level tasks like supporting an embedded Operation System (OS), user interface designs, and extra peripherals with lesser time constraints.
SoCs are well-suited for projects with real-time processing requirements; however, they require additional configuration involving 
different programming languages and integration tools.
</p>

## KEYWORDS
`#SoC-FPGA systems`, `#IP Wrappers`, `#POSIX`, `#Memory Virtualization`, `#BUS Interfaces`,`#Linux Yocto`

# About the project:
<p align="justify"> 
As a consequence of the heterogeneous architecture concept mastering the SoC design Workflow is mandatory to successfully carry on projects, however, is challenging at first glance. 
Two main software tools, with different programming paradigms, are required: <b>Quartus®</b> for programming the FPGA in VHDL (VHSIC Hardware Descriptor Language) 
and the <b>Qsys</b> system integration tool available within it. Additionally, for the HPS, the <b>Arm DS-5®</b> integrated development environment (IDE) is used, 
offering the option of <b>Arm GNU</b> cross-toolchain for the A-profile cores as a C compiler. Both <b>HPS</b> and <b>FPGA</b> can be used separately but the key issue 
is the communication between both processing elements.

This tutorial aims to introduce in SoCs design Bus connection with a practical approach, programming in VHDL a custom <b>"IP Wrapper"</b> 
controlled by a Firmware running over [YOCTO Linux](https://en.wikipedia.org/wiki/Yocto_Project) writing LED states and reading Switches position as a peripheral to be controlled as shown in **Fig 1**. 


</p>
<figure>
  <p align="center">
  <img src="./Images/Soc_schematic_qsys.jpg" width="700">
  </p>
</figure>
<p align="center">
Fig 1: FPGA with HPS BUS connection diagram.
</p>

## Objectives

- Proficiency in the use of the SoC suit design tools.
- Design and implement a custom IP Wrapper.
- Control peripherals from HPS (Hard Processor System) to FPGA instantiating [Avalon® Memory-Mapped Interfaces](https://www.intel.com/content/www/us/en/docs/programmable/683091/22-3/memory-mapped-interfaces.html).
- Write and deploy software in [YOCTO Linux](https://en.wikipedia.org/wiki/Yocto_Project). 

## License

GNU GENERAL PUBLIC LICENSE / Version 3, 29 June 2007

## Hardware System

The [DE0-Nano-SoC Kit/Atlas-SoC Kit](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=167&No=941) kit shown in **Fig 2** and **Fig 3** was selected for this tutorial and features:
- FPGA: Altera Cyclone® V SE 5CSEMA4U23C6N device
- HPS: 925MHz Dual-core ARM Cortex-A9 processor
- List of some peripherals
	- 1GB (2x256Mx16) DDR3 SDRAM on HPS
	- Micro SD card socket on HPS
	- One USB 2.0 OTG
	- 12-Bit ADC
	- Switches, Buttons and Indicators
	- ...
Although it has been phased out, it is compatible with the new updated [DE10-Nano Kit](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=165&No=1046#contents) version.

<figure>
  <p align="center">
  <img src="./Images/DE0_NANO_SOC.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 2: Physical Board (extracted from Terasic User's Manual).
</p>
<figure>
  <p align="center">
  <img src="./Images/DE0_NANO_SOC_SCHEMATIC.png" width="700">
  </p>
</figure>
<p align="center">
	Fig 3: Peripheral connected diagram to the SoC (extracted from Terasic User's Manual).
</p>

## Arm and Intel Quartus suit Environment: [[Link]](https://www.intel.com/content/www/us/en/docs/programmable/683187/20-1/introduction-to-the-soc-fpga-embedded.html) 

**Software Version Installed**: 
Be sure to install the following software listed: 
- Quartus Lite Edition 22.1std
	- Windows Subsystem for Linux (WSL) is needed for right Qsys compilation.
 	- In this project Window 10® system was preferred hence [Windows Subsystem for Linux](https://learn.microsoft.com/en-us/windows/wsl/install) (WSL) installation is needed.
- Soc Embedded design suite 20.1 
	- _Intel FPGA Embedded Command Shell_ is the command window needed to send via Ethernet the compiled C file to the embedded SoC. To avoid [issues](https://community.intel.com/t5/FPGA-SoC-And-CPLD-Boards-And/SOC-EDS-on-windows-can-t-start-the-Embendded-shell-bat/m-p/1470972) it is mandatory to follow the installations steps described in [Manual](https://www.intel.com/content/dam/www/programmable/us/en/pdfs/literature/ug/ug_soc_eds.pdf#page=12) - Chapter 2, pages (15-17) when installing **cygmw**.
- Arm DS ide V DS-5 Version: 5.29.3
	- Download Cross-Compiler Version: [gcc-arm-10.3-2021.07-mingw-w64-i686-arm-none-linux-gnueabihf](https://developer.arm.com/downloads/-/gnu-a/10-3-2021-07)
	- To configure the compiler in Arm DS follow: [How to add ARM GNU Toolchain to DS-5](https://developer.arm.com/documentation/102612/0100/DS-5-settings)  

> [!WARNING]
> To avoid file accessing issues run all the software with **admin permissions**.

> [!CAUTION]
> Install Windows Subsystem for Linux (WSL) to avoid issues with Qsys compilation in Quartus Software.
> `Error: border: Error during execution of script generate_hps_sdram.tcl: seq: Nios II Command Shell.bat requires Windows Subsystem for Linux (WSL) to run.`
> Ensure that Virtualization is enabled from BIOS. The state can be checked from Windows Task Manager.

> [!TIP]
> Videos WLS installation
> - https://www.intel.com/content/www/us/en/support/programmable/articles/000074066.html 
> - https://www.youtube.com/watch?v=WFLDPA9v2fs  

## Build project from scratch

**FPGA - Quartus and VHDL language**

1. **Start New Quartus Project:** Run Quartus with admin permissions and follow the next steps:
<ol type="a">
	<li><em>Go to File -> New Project Wizard</em>. Choose a working directory, set the project name, and then <em>Next</em>.</li>
	<li>In <em>Project type</em> select <em>Empty Project</em>, <em>Next</em>, add extra files if needed, if not, they can be added later. Select Next</li>
	<li>Chose the FPGA family and model device, in this case Cyclone V and 5CSEMA4U23C6N as shown in <em>**Fig 4**</em>. Select Next.</li>
	<li>In the EDA Tool Settings window, select ModelSim as the simulation tool and VHDL as a language.</li>
</ol>

<figure>
  <p align="center">
  <img src="./Images/Quartus_intro.jpg" width="600">
  </p>
</figure>
<p align="center">
	Fig 4: Project Wizard.
</p>	

2. **Top Level Design file:** This file, labeled as _de0_nano_soc_baseline.vhdl_ in this project, is the backbone, integrates, and wires the modules 
	generated by Qsys. To do so _DE0 Nano System Builder_ app, **Fig 5**, by Terasics resources, comes in handy to generate templates with off-chip 
	ports to be used are defined at the beginning of the vhdl file, in _Entity PORT_ section shown later. 
	The apps only generate code in Verilog but can be traduced to VHDL manually or by using some Artificial Intelligence app.

	The following code represents _TOP LEVEL FILE_, where all is connected and integrated. The _Entity_ code block defines physical ports that are connected with
	extern SoC board peripherals like Ethernet, USB, UART, SD .. and so on. The _ARCHITECTURE_ code section is where HPS and custom IP cores, like Wrapper, are declared and instantiated
	using the code generated by the Qsys integration tool. The following code is uncompleted and will be filled in the next sections.	
<figure>
  <p align="center">
  <img src="./Images/system_builder_app.jpg" width="550">
  </p>
</figure>
<p align="center">
	Fig 5: System Builder app to generate code with off-chip port options.
</p>
	
	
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
	-- IP WRAPPER conduits connected to Switches for reading and LEDs for writing
			...
    );
end entity de0_nano_soc_baseline;

ARCHITECTURE behavior of de0_nano_soc_baseline is
----- DECLARATION
    component hps_ipwr is
	port (
		... THIS CODE IS GENERATED BY QSYS
		... Contains HPS peripherals and IP Wrappers's Conduits  
	);
    end component hps_ipwr;
	 
BEGIN
-- INSTANTIATION 
u0 : component hps_ipwr
	port map (
		... PORTMAPPING is Done by hand

	);
		  
end behavior;
```
Finally, add the file to the project as shown in _Section b_ of the _chapter 1_. 

	
3. **IP Wrapper:** 
	<p align="justify"> 
	<b>Intellectual property (IP)</b> cores are logic-gate modules developed in hardware description languages (HDLs) like VHDL (used in this project) or Verilog that
	can be synthesized in any FPGA or SoC system. As these modules are reusable, they are widely employed from straightforward to complex projects. Since SoCs internal 
	communication is mostly based in <b>on-chip buses</b> some modules may not comply with the bus protocol interface, hence, extra logic is necessary where
	<b>wrapper-based</b> approach is convenient to independent IP core from on-chip bus protocol, **Fig 6**, but in contrast, access latencies may increase so optimization is needed when timing
	is critical.
	</p>

<figure>
  <p align="center">
  <img src="./Images/wrapper_generic_diagram.jpg" width="750">
  </p>
</figure>
<p align="center">
	Fig 6: SoC and Wrapper diagram interfacing IP cores.
</p>	

<p align="justify">
Intel Altera features <a href="https://www.intel.com/content/www/us/en/docs/programmable/683091/20-1/introduction-to-the-interface-specifications.html">Avalon®</a> 
bus family with at least seven interfaces to handle DSP(Digital Signal Processing) data transmission, Host(Master)-Agent(Slave) connections, control off-chips devices, attend 
interrupt signals, clocks, and resets. The interface used is <b>Avalon® Memory Mapped</b>, an address-based read/write instantiated through the <b>IP wrapper</b> necessary
to connect HPS as master with FPGA as slave to control peripherals embedded in FPGA fabric.
</p>

> [!NOTE]	
> Note: Avalon® interfaces are an open standard. No license or royalty is required to develop and sell products based on Avalon® interfaces.

<p align="justify"> 
In general, buses are defined by three groups of signals:  <em>Address</em>, <em>Data</em>, and <em>Control</em>. <b>Avalon MM</b> bus is not the exception and 
<em>Counduits</em> signal type is added to groups those signals  that are out of any other Avalon® classification:
</p>
	
| Group of Signals              |              Signals			      |
|-------------------------------|---------------------------------------------|
| Address			| `avs_s0_address`			      |
| Data				| `avs_s0_readdata, avs_s0_writedata`         |
| Control			| `avs_s0_read, avs_s0_write`                 |
| Conduit			| `leds_state_read, leds_state_out`           |	

<p align="center">
	Table 1: Group of Avalon Bus MM signals defined in the wrapper.
</p>

> [!TIP]	
> Is recommended to write the ports name as named in 
> [Avalon® Interface Specifications](https://www.intel.com/content/www/us/en/docs/programmable/683091/20-1/introduction-to-the-interface-specifications.html).
> to act as a keyword to make it detectable in the Qsys integration tool. However, a manual configuration might be needed to ensure the right functionality.

<p align="justify"> 
<b>Intel Altera</b> provides several IP cores with embedded Avalon interfaces. The most commonly used is the **Parallel Input/Output (PIO)** core which integrates 
a memory-mapped interface (Avalon-MM) slave to communicate with general-purpose I/O ports. This module provides access control to off-chip devices like LEDs, displays,
and switches useful for easy communication but in contrast, limited in configuration or flexibility when internal modules interfacing is necessary like read/write 
data with a specific IP core protocol. Therefore a custom wrapper design is preferred. However, for the sake of simplicity, 
in this project LEDs and switch controls were chosen and that can be handled by the PIO core as well.  
</p>

- **Analyzing Wrapper code:**
	<p align="justify"> 
	The source file can be found in <em>FPGA-leds/ipcores/ip_wrapper.vhd</em> directory. <b>Entity block</b> defines PORTs with the names described in the technical 
	bus reference manual to allow the right instantiation in <b>Qsys integration tool</b> after adding the module. Conduit signals are in charge of ingoing and outgoing 
	chip signals, in this case, LEDs and Switches states accessing.

	In <em>Architecture</em> section, <em>case</em> statement multiplex, as shown in <b>Fig 7</b>, the reading and writing data to Conduits ports. 
	This function is the key to interfacing different IP protocols to manage multiple signals despite the on-chip bus only providing a fixed number of them as mentioned in
	<b>Table 1</b>.
	
	To select between the options, the user operates a write/read function written in C language, sourced by HwLibs, and executed in HPS firmware. For instance, writing the address
	'0000' using <b>alt_read_word()</b> the wrapper will send the <b>leds_state_read</b> variable content state to the HPS, in the other hand, with <b>alt_write_word()</b> in '0000'
	address, a value from the HPS will be written in the <b>leds_state_out</b> variable to set LED states.
	
	Reg_X signals are fixed values but <em>leds_state_read/avs_s0_writedata</em> are user-defined, the first comes from ingoing switches states, and the second one from 
	the firmware running in HPS. So, writing from "0000" to "0011" direction will set among REG_0 to REG_2  values to the outgoing signal <em>leds_state_out</em>.
	</p>
	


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
		-------- CONDUITS (set the category manually when adding in Qsys)
		leds_state_read	: in  std_logic_vector (31 downto 0) 	:= (others => '0');	
		leds_state_out	: out std_logic_vector (31 downto 0) 	:= (others => '0')	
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
				avs_s0_readdata <= leds_state_read; -- External assigned value 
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
	
<figure>
  <p align="center">
  <img src="./Images/ip_wrapper_diagram.jpg" width="900">
  </p>
</figure>
<p align="center">
	Fig 7: IP Wrapper Diagram
</p>

4. **Qsys Integration Tool**
<p align="justify"> 
Having the IP Wrapper code is necessary to  integrate it in the Top Level Design file with HPS. To do so, Quartus provides an integration tool 
called <b>Qsys</b>. This tool generates a folder including different files related to system settings, code modules, internal connections, and portmapping needed 
to compile the <b>Top Level Design file</b> shown in section 1. 

In the next steps, a  Qsys file will be configured to integrate, connect, and compile the HPS and the IP wrapper. 
</p>
	
- **In Quartus**, go to Tools -> Platform Designer. Qsys is opened and prompts to select a .qsys file. In this step
	the one included in this project may be used, shown in **Fig 8** were HPS and IP wrapper is available but a new one is going to be generated to work with.

<figure>
  <p align="center">
  <img src="./Images/qsys_2_bis.jpg" width="650">
  </p>
</figure>
<p align="center">
	Fig 8: Qsys Project Template file.
</p>

- **HPS integration:** In the IP Catalog window, go to Library -> Processors and .. -> Hard Processor Systems -> Arria V/Cyclone V HPS to add the processor to the integration tool. A window will be 
	opened to configure this module as shown in **Fig 9**. 
	- In _FPGA Interface_ Uncheck Enable MPU standby and event signals and ensure that in _AXI Bridges_ section the _Lightweight HPS-to-FPGA interface width_
	is enabled with 32 bits. 
	- In the _Peripheral Pins_ section, is mandatory to enable of the listed devices to ensure the HPS communication. Adjust the setting of Ethernet, 
	SD/MMC Controller, USB Controller, and UART as shown in **Fig 10**. Some of these modules are wired externally to the SoC, and its PORTs defined in 
	the _Top Level Design File_. In _Pheripherals Mux Table_  processor extra ports can be enabled (GPIO9, GPIO35, GPIO53, and GPIO54), for instance, 
	A GPIO port to blink a LED for debugging purposes controlled directly by the HPS, not connected through FPGA. 
	- The last configuration for HPS is related to **SDRAM** physically connected to the SoC. The parameter values can be found in the device DataSheet. 
	Select DDR3 as _SDRAM protocol_. In the _PHY Settings_ window set Memory clock Freq in 400Mhz. In _Memory Parameters_ set the values shown in **Fig 11**
	the same for _Memory Timming_ and _Board Settings_. This is tedious at first, but once the qsys template file is configured can be re-used in other projects.
	
<figure>
  <p align="center">
  <img src="./Images/qsys_3.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 9: FPGA interfaces.
</p>

<figure>
  <p align="center">
  <img src="./Images/qsys_4.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 10: Peripheral Pins configuration.
</p>

<figure>
  <p align="center">
  <img src="./Images/qsys_5.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 11: SDRAM settings.
</p>

- **IP Wrapper integration:** In _IP Catalog Window_ go to _New_, a _Component Editor_ window shown in **Fig 12** will be opened, go to _File_ label and then _Add file_. Find the IP Wrapper VHDL file
located in the _QsysSocExample\FPGA-leds\ipcores_ folder and add it. After a routine software code checking, if there are no issues, the file is added.
	- Is critical to ensure that **AVALON BUS ports** were recognized, so, go to _Signals & Interfaces_ label and check every port configuration as shown in **Fig 13** and **Fig 14** this may not
	occur automatically, so manually modification may be necessary. 
	**Point out the reset signal state, if is configured with positive logic set this port to 0 or 1 for negative logic in the top-level design file as shown in Fig 13_bis, yet the bus will be disabled**.



- Finally, if the IP core was correctly configured all signals should look as shown in **Fig 15**, press finish in the _Component Editor_ window so the wrapper module is now available in _IP Catalog window_.
Select the module and add it to Qsys.

<figure>
  <p align="center">
  <img src="./Images/qsys_6.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 12: Component Editor.
</p>

<figure>
  <p align="center">
  <img src="./Images/qsys_7.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 13: Avalon BUS Ports Configuration, reset, clock, and conduits signals.
</p>

<figure>
  <p align="center">
  <img src="./Images/reset_inTopLevelFile.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 13_bis: Value of reset singal in Top Level File design.
</p>

<figure>
  <p align="center">
  <img src="./Images/qsys_8.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 14: Avalon BUS Ports Signals Configuration.
</p>

<figure>
  <p align="center">
  <img src="./Images/qsys_9.jpg" width="400">
  </p>
</figure>
<p align="center">
	Fig 15: Avalon BUS Block Diagram.
</p>

- Once the **IP Cores** (HPS and Wrapper) were configured and added there are extra configurations regarding to connections and portmapping:
	- In the connections column, wire as shown in **Fig 16**. Connect clock signal with every HPS module clock, the same for the IP Wrapper and connect
	h2f_lw_axi_master to s0_1 to ensure Avalon Bus communication.
	- In the Export column, click in _memory_, hps_io and h2f_reset signals from HPS, and the same for conduit_write_out and conduit_read_in for the wrapper to create
	physical connection that will be used in **Top Level file**.
	- If more than one IP is added to Qsys, peripheral address overlaping may occurs, so in the Qsys window, go to _System_ -> _Assign Base Address_ to solve the issue.
	- After all the above settings were done, go to the _Messages Window_ and check there are no errors, finally go to _Generate HDL_ -> _Generate_ to compile.
	- If Qsys compiles without errors, Go to _Generate_ -> _Show Instantiation Template_, a window will be open, choose VHDL language and copy the code shown
	for Declaration and Instantiation. Go to the **Top Level file** and add to the corresponding section. All can be checked in the example file
	included. Close Qsys and **ensure to include the .qip file in the project**.

<figure>
  <p align="center">
  <img src="./Images/qsys_10.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 16: Bus connections.
</p>

> [!WARNING]
> QIP file is the SoC System generated by Qsys, every change done in ip core VHDL file needs to be recompiled in Qsys to have an effect in the main project.

- Components declared in Qsys are **Memory Mapped**, Therefore, to access from c language in HPS, in this case, the Wrapper was assigned with a base address of 0x00000000 to 0x0000003f. It is
neccesary to generate .h files to inlcude in c code. 
	- Execute _NIOS II Command Shell_ from _C:\intelFPGA_lite\22.1std\nios2eds_, a terminal will be open and change directory 
	to the project folder, in this case,  _QsysSocExample\FPGA-leds_ and execute _sopc-create-header-files_. and the .h files were 
	created and ready to include in the C language project. This header file will be used later.
	
	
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

- **Pin Planner or physical port-mapping:** To assign the ports .tcl files generated with Qsys will be used. 
In Quartus software go to _Tools -> TCL_ Scripts a window will be opened as shown in **Fig 17**, run  _hps_sdram_p0_parameters.tcl and _hps_sdram_p0_pin_assignments.tcl_ without errors.


<figure>
  <p align="center">
  <img src="./Images/qsys_11.jpg" width="500">
  </p>
</figure>
<p align="center">
	Fig 17: TCL Script window.
</p>

> [!CAUTION]
> There is a bug in Quartus. Check in the TCL Script Window that _hps_sdram_p0_pin_assignments.tcl_ is not repeated. 
> If an issue  occurs after running the script file mentioned, reinitiate Quartus and run tcl it again.

5. Last steps before compiling the project:
	- Include **Top Level File** and ensure the instantiation code and wiring components is correct. The **Top Level File** included in this project can be used as a template.
	**Pay attention to reset signals like those declared in the Avalon bus configuration done in Qsys. A wrong logic setting in this port may converge in a disabled module.**
	- Include .QIP file generated by Qsys **Fig 18**.
	- In Quartus Window, go to _Assignments -> Pin Planner_, check all peripherals declared Top Level File PORT section (USB, UART, SD, ETH...), excepting IP wrapper conduits
	(leds_read leds_write) has pin assignment as a result of the .tcl script run before. However manual configuration may be possible in the pin planner window or writing .qsf (Quartus Setting File). 
	To perform manually is necessary to know how _PINS assignments_ are written:

		- SDRAM port with extra settings (done by .tcl file)
  
			```
			set_location_assignment PIN_J25 -to HPS_DDR3_DQ[0]
			set_instance_assignment -name IO_STANDARD "SSTL-15 CLASS I" -to HPS_DDR3_DQ[0] -tag __hps_sdram_p0 
			set_instance_assignment -name INPUT_TERMINATION "PARALLEL 50 OHM WITH CALIBRATION" -to HPS_DDR3_DQ[0] -tag __hps_sdram_p0 
			set_instance_assignment -name OUTPUT_TERMINATION "SERIES 50 OHM WITH CALIBRATION" -to HPS_DDR3_DQ[0] -tag __hps_sdram_p0
			set_instance_assignment -name PACKAGE_SKEW_COMPENSATION OFF -to HPS_DDR3_DQ[0] -tag __hps_sdram_p0
			```
   
		- LEDs and Switches assignments (done manually)
  
			```
			# Switches
			set_location_assignment PIN_L10 -to leds_read[0]
			set_location_assignment PIN_L9 -to leds_read[1]
			set_location_assignment PIN_H6 -to leds_read[2]
			set_location_assignment PIN_H5 -to leds_read[3]
			
			# Leds
			set_location_assignment PIN_AA23 -to leds_write[7]
			set_location_assignment PIN_Y16 -to leds_write[6]
			set_location_assignment PIN_AE26 -to leds_write[5]
			set_location_assignment PIN_AF26 -to leds_write[4]
			set_location_assignment PIN_V15 -to leds_write[3]
			set_location_assignment PIN_V16 -to leds_write[2]
			set_location_assignment PIN_AA24 -to leds_write[1]
			set_location_assignment PIN_W15 -to leds_write[0]
			```

	- Peripherals port mapped to SoC (**Fig 19**): incoming/outgoing signals
<figure>
  <p align="center">
  <img src="./Images/qsys_12.jpg" width="500">
  </p>
</figure>
<p align="center">
	Fig 18: Project Navigator files.
</p>	

<figure>
  <p align="center">
  <img src="./Images/qsys_13.jpg" width="500">
  </p>
</figure>
<p align="center">
	Fig 19: Pin Planner Window with switches and LEDs assigned.
</p>	
	

6. Finally set _de0_nano_soc_baseline.vhdl_ as Top-Level Entity and compile the project as shown in **Fig 20**. The last step is to convert the _.sof_ to _.jic_ files 
set kit configuration switches and download it to FPGA as explained in manuals from [Terasics Resources](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=167&No=941&PartNo=4#contents).
  
<figure>
  <p align="center">
  <img src="./Images/qsys_14_BIS.jpg" width="500">
  </p>
</figure>
<p align="center">
	Fig 20: Start Compilation and verify there are no errors.
</p> 
  
  
**HPS - ARM DS-5 and C language**

1. Configure **Arm DS-5** project software adding **Toolchain and libraries**
There are two options to compile code:
	- Using _NIOS II Command Shell_ as explained in Terasics manuals 
	- Using _Arm DS-5 IDE_ configured with ARM Tool Chain as a Cross Compiler
		- Add **Tool Chain:** open ARM DS-5 -> go to _Window_ -> _Preferences_ -> DS-5 and Toolchains as shown in **Fig 21**. In _Toolchains Windows_ go to _Add_ and a windows prompts to set the
		binary Toolchain file path. This can be found in the downloaded ToolChain files _\gcc-arm-10.3-2021.07-mingw-w64-i686-arm-none-linux-gnueabihf\bin_. Select _Next_ and check the Toolchain modules are recognized 
		by following the info shown and then check the ToolChain is listed in the Windows. 
		- Add **HWLibs:** Once the Toolchain is installed, add the HWlibs provided from ARM.
			- Method #1 (Not Recommended)	
				Right button _Project -> Properties -> C/C++ General -> Path and Symbol -> Includes -> GNU C_ and add libraries path. 
				In HwLibs.h add `#define soc_cv_av` and `#define soc_a10` for the right libraries compilation. This modifies the original library code so it is not standard

			- Method #2 (Recommended)
				Define from Arm DS-5 symbol _soc_cv_av = 1_ in the Path and symbol section. This avoids rewriting code lines as method #1 in Original HwLibs.h
				Right button _Project -> Properties -> C/C++ General -> Path and Symbol -> Includes -> GNU C_ and add libraries path found in 
				_C:\intelFPGA\20.1\embedded\ip\altera\hps\altera_hps\hwlib_. Shown in **Fig 22** and **Fig 23**.
				
- **Start a new project:** Open DS-5 -> File -> New -> C Project a window will be open as shown in **Fig 24**. Write the project name, and select Empty Project. 
In ToolChain choose the GCC  arm-none-linux-gnueabihf installed
Next -> Finish			
	
	
<figure>
  <p align="center">
  <img src="./Images/arm_ds_2.jpg" width="650">
  </p>
</figure>
<p align="center">
	Fig 21: Add ToolChain.
</p> 	

<figure>
  <p align="center">
  <img src="./Images/arm_ds_1.jpg" width="650">
  </p>
</figure>
<p align="center">
	Fig 22: Start New project window.
</p> 

<figure>
  <p align="center">
  <img src="./Images/Set_libraries_2.jpg" width="650">
  </p>
</figure>
<p align="center">
	Fig 23: Define Symbol to allow HWlibs compilation.
</p> 	

<figure>
  <p align="center">
  <img src="./Images/Set_libraries_1.jpg" width="650">
  </p>
</figure>
<p align="center">
	Fig 24: Add HWLibs path to the project.
</p> 	


			
2. C demo code:
	- Once the project was created and configured, Add **main.c** file found in _HPS-leds/_ folder.
	- **Headers:** This part of the code comprises three library groups. 
		- **POSIX** (Portable Operating System Interface) defines standard libraries to deploy developed software running in UNIX-like systems. In this 
		examples YOCTO LINUX.
		- **HWLibs** developed by ARM to address low-level operation with SoC Abstraction Level functions enabling direct access to the HPS registers.
		- **hps_0.h** generated by _Qsys_ and _NIOS II Command Shell_ as shown in section 4, to control with the HPS the IP wrapper embedded in FPGA.
		
	```
	// C POSIX library - https://en.wikipedia.org/wiki/C_POSIX_library
	#include <stdio.h>
	#include <stdlib.h>
	#include <unistd.h>
	#include <fcntl.h>
	#include <time.h>
	#include <stdbool.h>
	#include <sys/mman.h>
	//Intel SoC FPGA Altera Hardware Libs (HWLibs)- https://www.rocketboards.org/foswiki/Documentation/HWLib
	#include "hwlib.h"
	#include "socal/socal.h"
	#include "socal/hps.h" // Contains the HPS component's full Register Map.
	#include "socal/alt_gpio.h"
	// Library Generated by NIOS II Command Shell and command sopc-create-header-files
	#include "wrapperHeaders/hps_0.h"
	```
	- **Address Space Values** to be used in memory mapping in Virtual Address Space, these values are defined in [Cyclone V HPS Register Address Map and Definitions](https://www.intel.com/content/www/us/en/programmable/hps/cyclone-v/hps.html)
	```
	#define HW_REGS_BASE ( ALT_STM_OFST ) // ALT_STM_OFST= 0xfc000000 Region Peripheral
	#define HW_REGS_SPAN ( 0x04000000 ) // HW_REGS_BASE + HW_REGS_SPAN = All perfipherals address space
	#define HW_REGS_MASK ( HW_REGS_SPAN - 1 ) // to avoid overflow or segmentation fault
	```
	- **open() and mmap() POSIX functions:** The first one gets the address of the file _mem_ (research about difference between file descriptor POSIX (Unix-like systems) and streams ANSI C) and the second one generates Virtual MAP of the HPS physical address. 
	Memory Virtualization allows direct access to the HPS peripherals maps from Linux.
	
	```
	// fd -> File descriptor, is an identifier for the file
	if( ( fd = open( "/dev/mem", ( O_RDWR | O_SYNC ) ) ) == -1 ) {
		printf( "ERROR: could not open \"/dev/mem\"...\n" );
		return( 1 );
	}
	//Maps physical HPS address map in to a virtual space
	virtual_base = mmap( NULL, HW_REGS_SPAN, ( PROT_READ | PROT_WRITE ), MAP_SHARED, fd, HW_REGS_BASE );
	if( virtual_base == MAP_FAILED ) {
		printf( "ERROR: mmap() failed...\n" );
		close( fd );
		return(1);
	}
	```
	- **Peripheral Memory position in Virtual Space:** Once the Virtual memory address is generated, an offset value declared in _hps_0.h_ is calculated to address the wrapper. 

	```
	h2p_lw_Wrapper_IP_addr = virtual_base +	(( unsigned long  )( ALT_LWFPGASLVS_OFST+ WRAPPER_V1_0_BASE )&( unsigned long)( HW_REGS_MASK ) );	
	```
	- The main part of the code consists of 4 options
		- Case 1: Using alt_write_word() write a value in a defined position. These positions are related to wrapper options. For instance, writing 0 position with 
		_alt_write_word_ select _leds_state_out <= avs_s0_writedata_, 1 position select _leds_state_out <= REG_0_ 
		- Case 2: Using alt_read_word() depending on the memory value reads switches position or register values states. 
		- Case 3 and 4: break while loop.
			
	```
	while(a == 1)
		{

			printf(" Menu:\n 1- Write LEDs states\n 2- Reads Switches states \n 3- Finish the program\n");
			printf(" Option --> ");
			scanf("%d", &choice);
			printf("\n");
			switch (choice) {
				case 1:
					printf("Enter LEDs array Value in Hex:  ");
					scanf("%x", &dataTestUser); // scan in hexa format
					printf("\n");
					printf("Now: \n");
					printf("Wrapper option, 0 to user-defined data, 1-2 REG values: ");
					scanf("%d", &memPosition);
					alt_write_word( (h2p_lw_Wrapper_IP_addr + memPosition), dataTestUser);
					break;
				case 2:
					printf("Now: \n");
					printf("\n Wrapper option, 0 to user-defined data, 1-2 REG values: ");
					scanf("%d", &memPosition);
					printf( "\n Direction %p  \n", alt_read_word((h2p_lw_Wrapper_IP_addr + memPosition)) );
					break;
				case 3:
					printf("Finish the program and show part of the Virtual memory space\n");
					a = 0; // Break While loop
					break;
				default:
					printf("Out Switch.\n");
					a = 0;
					break;
			}

		}
	```
	
3. Compile program:
	- Compile the program with _Build 'Debug'_ function as shown in **Fig 25** and download the file to SoC, check Terasic Manual _DE0-Nano-SoC My First HPS_ to use an Ethernet port to file transferring. Be sure to have installed SoC EDS in windows environment following steps described in manual [SoC EDS for Windows Chapter 2](https://www.intel.com/content/dam/www/programmable/us/en/pdfs/literature/ug/ug_soc_eds.pdf#page=12).
	
<figure>
  <p align="center">
  <img src="./Images/arm_ds_3.jpg" width="550">
  </p>
</figure>
<p align="center">
	Fig 25: Files compiled.
</p>
	
	

> [!CAUTION]
>  HW_REGS_MASK is mandatory to avoid Segmentation Fail during the software execution..

4. Software running in SoC DE0 Nano:

<figure>
  <p align="center">
  <img src="./Images/firmware_1.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 26: Set LEDs states.
</p>

<figure>
  <p align="center">
  <img src="./Images/firmware_2.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 27: Read Switches states.
</p>

<figure>
  <p align="center">
  <img src="./Images/firmware_3.jpg" width="500">
  </p>
</figure>
<p align="center">
	Fig 28: Finish execution and show part of the memory map with values from wrapper REGs.
</p>

## Project folder structure:

<figure>
  <p align="center">
  <img src="./Images/foldertree.jpg" width="700">
  </p>
</figure>
<p align="center">
	Fig 29: Folder Tree.
</p>

## Anexo
In Case more group of singals are declared in the Wrapper, each group need to have it is own Coundit name. Check ad9854 project to complete this section.

#Things to Add:
- In case of using the block generated by Qsys. Run TCL script to pin assignments and how to name all ports in Schmetatic (.bdf) file.
- Defining from scratch HPS VHDL Top Level File and pin assignments
- Check if project name is ok. 
- King of issue when tcl script execution fails. Check for image.
- Sequence to turn on the kit without issues on Windows Device Manager detection hardware.
- Be aware about addressing wrapper registers depending on data size.
- Clarificar en la discusión que es el AVALON MM BUS (protocolo) vs AXI ligthweight y como Qsys lo integra: When the Lightweight HPS-to-FPGA bridge crosses the boundary into the FPGA fabric, Intel's system integration tool (Platform Designer / Qsys) automatically wraps or bridges the interface so that your custom IP blocks inside the FPGA can interact with it directly as an Avalon-MM Master (or an AXI4-Lite Master, depending on your design preference).
```
To clarify the architectural relationship within Intel/Altera SoCs: Avalon-MM is the bus protocol standard, while the Lightweight HPS-to-FPGA interface is a hardware bridge that uses a bus protocol (either AXI or Avalon-MM) to operate.
Key Distinctions
Avalon-MM is a Bus Protocol (Standard)
Avalon Memory-Mapped (Avalon-MM) defines the electrical, timing, and logical rules for reading and writing to address-mapped registers and memories within the FPGA fabric.
Lightweight HPS-to-FPGA is a Hardware Bridge (Physical Interface)
In Intel Cyclone V, Arria 10, or Agilex SoCs, the HPS (Hard Processor System) and the FPGA fabric are distinct silicon regions. The Lightweight HPS-to-FPGA bridge is a dedicated physical bus bridge designed specifically for low-bandwidth CPU access to FPGA control/status registers (CSRs).
How They Connect in Intel SoCs
Internal Protocol vs. External Standard: Internally, the ARM CPU core's L3 interconnect natively uses the ARM AMBA AXI4-Lite protocol for lightweight transactions.
Protocol Translation: When the Lightweight HPS-to-FPGA bridge crosses the boundary into the FPGA fabric, Intel's system integration tool (Platform Designer / Qsys) automatically wraps or bridges the interface so that your custom IP blocks inside the FPGA can interact with it directly as an Avalon-MM Master (or an AXI4-Lite Master, depending on your design preference).
In short, the Lightweight HPS-to-FPGA interface is an instance of a low-overhead memory-mapped bridge, and Avalon-MM is the primary bus interface standard used on the FPGA side to communicate with your custom peripherals.
```

## References
**C language Ebooks, Manuals, and application notes**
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

# GitHub Markdown Tutorial
> Copyright © 2024 Guillermo H. Bustos. 
> All rights reserved. This material may not be reproduced, displayed, modified, or distributed without the express prior written permission of the copyright holder.


	













