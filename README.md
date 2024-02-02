# FPGA and KIT FROM TERASIC:
**Estamos escribiendo en Borrador**
System on Chip (SoC) is a powerfull embedded system concept which allows more digital integration in the same die at lower power consumption. 
Companies like Altera (Intel) and Xilinx(AMD) offers a wide range of SoC models which are used by third party companies like Terasic to source the market 
with differents kits at different levels of integration and performance. integrating Hard Processor Systems (HPS) to build project for engineers and programmers with low or high levels of knoledge. 
SoCs allow the designers tu merge the best of differents digital world and programming paradigms like Embedded C and VHDL/Verilog programming languages. 
The first one to 

# QsysSocExample Project:

Because of the SOC nature is neccessary to manage different tools, with different programming paradigms to integrate all the designed software in the Embedded System. 
This is not usually an easy task at first. Have a guide about the SoC design Work flow is mandatory to aboard more complex project. 
On this tutorial We aim to introduce on SoC systems design configuration to connect IP modules WRITTEN in vhdl and controlled by C language in YOCTO linux.
Explicar lo complejo que puede resultar configurar todo ya que se deben utilizar muchas herramientas diferentes. Learn the project design workflow using the Intel FPGA and Arm Toolchain suite. 
Configure the HPS (Hard Processor System) with Qsys (System Integration Tool) to control LEDs via the Avalon MM Bus Interface instantiated by a Wrapper in VHDL, rather than using the PIO Qsys module. 
This project is designed for testing bit frames sent from the HPS to the FPGA via the Avalon MM bridge.

![Soc_Shmeatic_Qsys](./Images/Soc_schematic_qsys.jpg)

**Hacer una introducción más elaborada sobre la importancia de como saber vincular el HPS y la FPGA mediante buses. Lo que permita que aprovechar todo el sistema integrado**

## What to Hand in

- Control peripherals from HPS (Hard Processor System) to FPGA using [Avalon® Memory-Mapped Interfaces](https://www.intel.com/content/www/us/en/docs/programmable/683091/22-3/memory-mapped-interfaces.html).
- Design and implement an IP Wrapper in VHDL to communicate peripherals.
- Learn C libraries provided by ARM, [HWlibs and SoCAL](https://www.rocketboards.org/foswiki/Documentation/HWLib) and [POSIX](https://en.wikipedia.org/wiki/C_POSIX_library) to write and deploy firmware in the Linux Yocto system.


## License

 GNU GENERAL PUBLIC LICENSE / Version 3, 29 June 2007

## Hardware System

 [DE0-Nano-SoC Kit/Atlas-SoC Kit](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=167&No=941)

 This model is actually phased out but fully compatible with the new one [DE10-Nano Kit](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=165&No=1046#contents)

![de0nanoSoc_1](./Images/DE0_NANO_SOC.jpg)

![de0nanoSoc_2](./Images/DE0_NANO_SOC_SCHEMATIC.png)

## Arm and Intel Quartus Enviroment
[Intel® SoC FPGA Embedded Development Suite (SoC EDS)](https://www.intel.com/content/www/us/en/docs/programmable/683187/20-1/introduction-to-the-soc-fpga-embedded.html) 

**Software Version**:
- Quartus Lite Edition 22.1std  
- Soc Embedded design suite 20.1
- Arm DS ide V DS-5 Version: 5.29.3
-  [ARM GNU Toolchain](https://developer.arm.com/documentation/102612/0100/DS-5-settings) version = gcc-arm-10.3-2021.07-mingw-w64-i686-arm-none-linux-gnueabihf  
- Install Windows Subsystem for Linux (WSL) to avoid problems with Qsys compilation.

  
	Qsys compilation error: 
	
	`Error: border: Error during execution of script generate_hps_sdram.tcl: seq: Nios II Command Shell.bat requires Windows Subsystem for Linux (WSL) to run.`

> [!CAUTION]
> Run all softwares with **admin permissions** to avoid accessing files or libraries during ejecution or compilations.

> [!CAUTION]
> Install Windows Subsystem for Linux (WSL) to avoid issues with Qsys compilation in Quartus Software.

**Extra Links**:
- https://www.intel.com/content/www/us/en/support/programmable/articles/000074066.html 
- https://learn.microsoft.com/en-us/windows/wsl/install
- https://www.youtube.com/watch?v=WFLDPA9v2fs  
- https://learn.microsoft.com/en-us/windows/wsl/install 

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

## Steps to design a project
**Quartus and VHDL**
1. DE0 Nano System Builder Generates ENTITY ports template.
2. Qsys generates the Declaration and instantiation of components declared with it. 
You have created an IP Variation in the file C:/Users/guill/OneDrive/Escritorio/QsysSocExample/FPGA-leds/hps_ipwr.qsys.
Add the .qip and .sip files after generating the IP core. The .qip will be located in <generation_directory>/synthesis/hps_ipwr.qip .
3. Qsys Steps
- Compile Qsys project
- Generate .h files to be used in C code. To do so use Command Shell from Soc Embedded design and execute sopc-create-header-files.
- Include .qip file generated by Qsys in the main project in Quartus.
- Execute Analysis and Synthesis.
- Run .TCL file to pin assignment.
> [!CAUTION]
> Check the bug in Quartus, some times the file is repeated Take a look to lab3 from course in references
- Start Compilation. 

![qsysArch](./Images/QsysComponent_HPS_WRAPPER.jpg)

4. Generate .h files with NIOS II Command Shell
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
5. Compile the project and convert .sof to .jic files.	
  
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

- Memory mapped I/O 13.8 from libc.pdf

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
	Means a value is loaded to register direction  _h2p_lw_led_addr_ setting bits.
	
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

	- Mermory virtualization / Accessing FPGA hardware:
	mmap() make a virtualization of HPS memory space that allows the access from the firmware running in Linux System.
	map the address space for the LED registers into user space so we can interact with them.
	we'll actually map in the entire CSR span of the HPS since we want to access various registers within that span
	“/dev/mem” is a character device file, image of the main memory of system. It allows to directly access any phys address.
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






















