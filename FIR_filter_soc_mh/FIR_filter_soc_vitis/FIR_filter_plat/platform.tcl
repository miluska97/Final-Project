# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct C:\Xilinx\ECE_520\Sandbox\FIR_filter_soc_mh\FIR_filter_soc_vitis\FIR_filter_plat\platform.tcl
# 
# OR launch xsct and run below command.
# source C:\Xilinx\ECE_520\Sandbox\FIR_filter_soc_mh\FIR_filter_soc_vitis\FIR_filter_plat\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {FIR_filter_plat}\
-hw {C:\Xilinx\ECE_520\Sandbox\FIR_filter_soc_mh\FIR_filter_bd_mh_wrapper.xsa}\
-proc {ps7_cortexa9_0} -os {standalone} -out {C:/Xilinx/ECE_520/Sandbox/FIR_filter_soc_mh/FIR_filter_soc_vitis}

platform write
platform generate -domains 
platform active {FIR_filter_plat}
domain active {zynq_fsbl}
bsp reload
bsp setdriver -ip FIR_filter_0 -driver none -ver {}
bsp write
bsp reload
catch {bsp regenerate}
domain active {standalone_domain}
bsp reload
bsp setdriver -ip FIR_filter_0 -driver none -ver {}
bsp write
bsp reload
catch {bsp regenerate}
domain active {zynq_fsbl}
bsp reload
platform generate
platform config -updatehw {C:/Xilinx/ECE_520/Sandbox/FIR_filter_soc_mh/FIR_filter_bd_mh_wrapper.xsa}
bsp reload
bsp write
platform config -updatehw {C:/Xilinx/ECE_520/Sandbox/FIR_filter_soc_mh/FIR_filter_bd_mh_wrapper.xsa}
bsp reload
bsp write
domain active {standalone_domain}
bsp reload
bsp write
platform generate -domains 
