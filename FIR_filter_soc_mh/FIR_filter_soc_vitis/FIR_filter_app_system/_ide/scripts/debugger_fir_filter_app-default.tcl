# Usage with Vitis IDE:
# In Vitis IDE create a Single Application Debug launch configuration,
# change the debug type to 'Attach to running target' and provide this 
# tcl script in 'Execute Script' option.
# Path of this script: C:\Xilinx\ECE_520\Sandbox\FIR_filter_soc_mh\FIR_filter_soc_vitis\FIR_filter_app_system\_ide\scripts\debugger_fir_filter_app-default.tcl
# 
# 
# Usage with xsct:
# To debug using xsct, launch xsct and run below command
# source C:\Xilinx\ECE_520\Sandbox\FIR_filter_soc_mh\FIR_filter_soc_vitis\FIR_filter_app_system\_ide\scripts\debugger_fir_filter_app-default.tcl
# 
connect -url tcp:127.0.0.1:3121
targets -set -nocase -filter {name =~"APU*"}
rst -system
after 3000
targets -set -filter {jtag_cable_name =~ "Digilent Zybo Z7 210351BE7A2DA" && level==0 && jtag_device_ctx=="jsn-Zybo Z7-210351BE7A2DA-13722093-0"}
fpga -file C:/Xilinx/ECE_520/Sandbox/FIR_filter_soc_mh/FIR_filter_soc_vitis/FIR_filter_app/_ide/bitstream/FIR_filter_bd_mh_wrapper.bit
targets -set -nocase -filter {name =~"APU*"}
loadhw -hw C:/Xilinx/ECE_520/Sandbox/FIR_filter_soc_mh/FIR_filter_soc_vitis/FIR_filter_plat/export/FIR_filter_plat/hw/FIR_filter_bd_mh_wrapper.xsa -mem-ranges [list {0x40000000 0xbfffffff}] -regs
configparams force-mem-access 1
targets -set -nocase -filter {name =~"APU*"}
source C:/Xilinx/ECE_520/Sandbox/FIR_filter_soc_mh/FIR_filter_soc_vitis/FIR_filter_app/_ide/psinit/ps7_init.tcl
ps7_init
ps7_post_config
targets -set -nocase -filter {name =~ "*A9*#0"}
dow C:/Xilinx/ECE_520/Sandbox/FIR_filter_soc_mh/FIR_filter_soc_vitis/FIR_filter_app/Debug/FIR_filter_app.elf
configparams force-mem-access 0
targets -set -nocase -filter {name =~ "*A9*#0"}
con
