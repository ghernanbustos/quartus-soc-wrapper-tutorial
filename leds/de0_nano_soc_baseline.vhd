library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity de0_nano_soc_baseline is
    Port (
        -- CLOCK
        FPGA_CLK_50 	: in STD_LOGIC;
        FPGA_CLK2_50 : in STD_LOGIC;
        FPGA_CLK3_50 : in STD_LOGIC;

        -- ADC
        -- 3.3-V LVTTL
        ADC_CONVST 	: out STD_LOGIC;
        ADC_SCLK 		: out STD_LOGIC;
        ADC_SDI 		: out STD_LOGIC;
        ADC_SDO 		: in STD_LOGIC;

        -- ARDUINO
        -- 3.3-V LVTTL
        ARDUINO_IO 		: inout STD_LOGIC_VECTOR(15 downto 0);
        ARDUINO_RESET_N : inout STD_LOGIC;

        -- GPIO 0
        -- 3.3-V LVTTL
        GPIO_0 : inout STD_LOGIC_VECTOR(35 downto 0);

        -- GPIO 1
        -- 3.3-V LVTTL
        GPIO_1 : inout STD_LOGIC_VECTOR(35 downto 0);

        -- HPS
        -- 3.3-V LVTTL
        HPS_CONV_USB_N : inout STD_LOGIC;

        -- SSTL-15 Class I
        HPS_DDR3_ADDR 	: out STD_LOGIC_VECTOR(14 downto 0);
        HPS_DDR3_BA 		: out STD_LOGIC_VECTOR(2 downto 0);
        HPS_DDR3_CAS_N 	: out STD_LOGIC;
        HPS_DDR3_CKE 	: out STD_LOGIC;
        HPS_DDR3_CS_N 	: out STD_LOGIC;
        HPS_DDR3_DM 		: out STD_LOGIC_VECTOR(3 downto 0);
        HPS_DDR3_DQ 		: inout STD_LOGIC_VECTOR(31 downto 0);
        HPS_DDR3_ODT 	: out STD_LOGIC;
        HPS_DDR3_RAS_N 	: out STD_LOGIC;
        HPS_DDR3_RESET_N : out STD_LOGIC;
        HPS_DDR3_RZQ 	: in STD_LOGIC;
        HPS_DDR3_WE_N 	: out STD_LOGIC;

        -- DIFFERENTIAL 1.5-V SSTL CLASS I
        HPS_DDR3_CK_N 	: out STD_LOGIC;
        HPS_DDR3_CK_P 	: out STD_LOGIC;
        HPS_DDR3_DQS_N 	: inout STD_LOGIC_VECTOR(3 downto 0);
        HPS_DDR3_DQS_P 	: inout STD_LOGIC_VECTOR(3 downto 0);

        -- 3.3-V LVTTL
        HPS_ENET_GTX_CLK 	: out STD_LOGIC;
        HPS_ENET_INT_N 		: inout STD_LOGIC;
        HPS_ENET_MDC 		: out STD_LOGIC;
        HPS_ENET_MDIO 		: inout STD_LOGIC;
        HPS_ENET_RX_CLK 	: in STD_LOGIC;
        HPS_ENET_RX_DATA 	: in STD_LOGIC_VECTOR(3 downto 0);
        HPS_ENET_RX_DV 		: in STD_LOGIC;
        HPS_ENET_TX_DATA 	: out STD_LOGIC_VECTOR(3 downto 0);
        HPS_ENET_TX_EN 		: out STD_LOGIC;
        HPS_GSENSOR_INT 	: inout STD_LOGIC;
        HPS_I2C0_SCLK 		: inout STD_LOGIC;
        HPS_I2C0_SDAT 		: inout STD_LOGIC;
        HPS_I2C1_SCLK 		: inout STD_LOGIC;
        HPS_I2C1_SDAT 		: inout STD_LOGIC;
        HPS_KEY 				: inout STD_LOGIC;
        HPS_LED 				: inout STD_LOGIC;
        HPS_LTC_GPIO 		: inout STD_LOGIC;
        HPS_SD_CLK 			: out STD_LOGIC;
        HPS_SD_CMD 			: inout STD_LOGIC;
        HPS_SD_DATA 			: inout STD_LOGIC_VECTOR(3 downto 0);
        HPS_SPIM_CLK 		: out STD_LOGIC;
        HPS_SPIM_MISO 		: in STD_LOGIC;
        HPS_SPIM_MOSI 		: out STD_LOGIC;
        HPS_SPIM_SS 			: inout STD_LOGIC;
        HPS_UART_RX 			: in STD_LOGIC;
        HPS_UART_TX 			: out STD_LOGIC;
        HPS_USB_CLKOUT 		: in STD_LOGIC;
        HPS_USB_DATA 		: inout STD_LOGIC_VECTOR(7 downto 0);
        HPS_USB_DIR 			: in STD_LOGIC;
        HPS_USB_NXT 			: in STD_LOGIC;
        HPS_USB_STP 			: out STD_LOGIC;

        -- KEY
        -- 3.3-V LVTTL
        KEY : in STD_LOGIC_VECTOR(1 downto 0);

        -- LED
        -- 3.3-V LVTTL
        LED : out STD_LOGIC_VECTOR(7 downto 0);

        -- SW
        -- 3.3-V LVTTL
        SW : in STD_LOGIC_VECTOR(3 downto 0)
    );
end entity de0_nano_soc_baseline;

architecture behaviour of de0_nano_soc_baseline is
--
--
--
--
--
end behaviour ;
