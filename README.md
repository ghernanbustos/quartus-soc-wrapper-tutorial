# QsysSocExample
Example about how to use qsys with Avalon Bus
## What to Hand in
- Control peripherals from HPS using Avalon Bus.
- Know how to map bus signals from C code to control the bus communication.
- How to design and implement an IP Wrapper to communicate peripherals.
- Do some control on Linux Yocto console.
## HPS C code
- Checkout c embedded function in HPS to control bytes. <br>
Examples: <br>
-- Curso Toronto Unviersity Lab3 and Lab4
-- Examples on Terasic Manuals
alt_write_word(h2p_lw_led_addr, 0x3FF); 
