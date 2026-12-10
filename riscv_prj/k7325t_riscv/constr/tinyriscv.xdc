set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS true [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 50 [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property BITSTREAM.CONFIG.SPI_FALL_EDGE Yes [current_design]

# 时钟约束50MHz
set_property -dict {PACKAGE_PIN AE10 IOSTANDARD DIFF_SSTL15} [get_ports sys_clk_p]
create_clock -period 5.000 -name sys_clk_pin -waveform {0.000 2.500} -add [get_ports sys_clk_p]

# 时钟引脚

# 复位引脚,KEY1 AG27 低电平有效
set_property IOSTANDARD LVCMOS25 [get_ports rst]
set_property PACKAGE_PIN AG27 [get_ports rst]

# 程序执行完毕指示引脚, LED1 A22 高电平亮 LVCMOS1.5
set_property IOSTANDARD LVCMOS15 [get_ports over]
set_property PACKAGE_PIN A22 [get_ports over]

# 程序执行成功指示引脚, LED2 C19 高电平亮 LVCMOS1.5
set_property IOSTANDARD LVCMOS15 [get_ports succ]
set_property PACKAGE_PIN C19 [get_ports succ]

# CPU停住指示引脚, LED3 B19 高电平亮 LVCMOS1.5
set_property IOSTANDARD LVCMOS15 [get_ports halted_ind]
set_property PACKAGE_PIN B19 [get_ports halted_ind]

# 串口下载使能引脚, KEY2 AG28 低电平有效
set_property IOSTANDARD LVCMOS25 [get_ports uart_debug_pin]
set_property PACKAGE_PIN AG28 [get_ports uart_debug_pin]

# 串口发送引脚，LVCMOS25 AK26
set_property IOSTANDARD LVCMOS33 [get_ports uart_tx_pin]
set_property PACKAGE_PIN J23 [get_ports uart_tx_pin]

# 串口接收引脚,LVCMOS25 AJ26
set_property IOSTANDARD LVCMOS33 [get_ports uart_rx_pin]
set_property PACKAGE_PIN J24 [get_ports uart_rx_pin]

# GPIO0引脚，LED4, E18, LVCMOS1.5
set_property IOSTANDARD LVCMOS15 [get_ports {gpio[0]}]
set_property PACKAGE_PIN E18 [get_ports {gpio[0]}]

# GPIO1引脚, EXT3 M30, LVCMOS3.3
set_property IOSTANDARD LVCMOS33 [get_ports {gpio[1]}]
set_property PACKAGE_PIN M20 [get_ports {gpio[1]}]

# JTAG TCK引脚, L25, LVCMOS33
set_property IOSTANDARD LVCMOS33 [get_ports jtag_TCK]
set_property PACKAGE_PIN L25 [get_ports jtag_TCK]

create_clock -name jtag_clk_pin -period 500 [get_ports {jtag_TCK}];

# JTAG TMS引脚, K25, LVCMOS33
set_property IOSTANDARD LVCMOS33 [get_ports jtag_TMS]
set_property PACKAGE_PIN K25 [get_ports jtag_TMS]

# JTAG TDI引脚, M29, LVCMOS33
set_property IOSTANDARD LVCMOS33 [get_ports jtag_TDI]
set_property PACKAGE_PIN M29 [get_ports jtag_TDI]

# JTAG TDO引脚, M30, LVCMOS33
set_property IOSTANDARD LVCMOS33 [get_ports jtag_TDO]
set_property PACKAGE_PIN M30 [get_ports jtag_TDO]

# SPI MISO引脚, QSPI D1, R25, LVCMOS33
set_property IOSTANDARD LVCMOS33 [get_ports spi_miso]
set_property PACKAGE_PIN R25 [get_ports spi_miso]

# SPI MOSI引脚, QSPI D0, P24, LVCMOS33
set_property IOSTANDARD LVCMOS33 [get_ports spi_mosi]
set_property PACKAGE_PIN P24 [get_ports spi_mosi]

# SPI SS引脚, U19, LVCMOS33
set_property IOSTANDARD LVCMOS33 [get_ports spi_ss]
set_property PACKAGE_PIN U19 [get_ports spi_ss]

# SPI CLK引脚, B10, LVCMOS33, 由startupe2在eos之后接管
#set_property IOSTANDARD LVCMOS33 [get_ports spi_clk]
#set_property PACKAGE_PIN B10 [get_ports spi_clk]

set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property CONFIG_MODE SPIx4 [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 50 [current_design]

