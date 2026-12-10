# 1. 打开 Vivado Tcl 控制台，或命令行
vivado -mode batch -source rebuild.tcl

# 2. Tcl 会重建工程，然后生成 bitstream
launch_runs impl_1 -to_step write_bitstream
