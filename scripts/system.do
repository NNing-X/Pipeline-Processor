onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /system_tb/CLK
add wave -noupdate /system_tb/nRST
add wave -noupdate -divider syif
add wave -noupdate /system_tb/syif/tbCTRL
add wave -noupdate /system_tb/syif/halt
add wave -noupdate /system_tb/syif/WEN
add wave -noupdate /system_tb/syif/REN
add wave -noupdate /system_tb/syif/addr
add wave -noupdate /system_tb/syif/store
add wave -noupdate /system_tb/syif/load
add wave -noupdate -divider datapath
add wave -noupdate -divider datapath_caches
add wave -noupdate -divider register_file
add wave -noupdate -divider alu
add wave -noupdate -divider {forwarding unit}
add wave -noupdate -divider idexif
add wave -noupdate -divider exmemif
add wave -noupdate -divider memwb
add wave -noupdate -divider {hazard unit}
add wave -noupdate -divider caches
add wave -noupdate /system_tb/DUT/CPU/cif0/iwait
add wave -noupdate /system_tb/DUT/CPU/cif0/dwait
add wave -noupdate /system_tb/DUT/CPU/cif0/iREN
add wave -noupdate /system_tb/DUT/CPU/cif0/dREN
add wave -noupdate /system_tb/DUT/CPU/cif0/dWEN
add wave -noupdate /system_tb/DUT/CPU/cif0/iload
add wave -noupdate /system_tb/DUT/CPU/cif0/dload
add wave -noupdate /system_tb/DUT/CPU/cif0/dstore
add wave -noupdate /system_tb/DUT/CPU/cif0/iaddr
add wave -noupdate /system_tb/DUT/CPU/cif0/daddr
add wave -noupdate -expand -subitemconfig {{/system_tb/DUT/CPU/CM0/DCACHE/cache[0]} -expand {/system_tb/DUT/CPU/CM0/DCACHE/cache[0].frame} -expand} /system_tb/DUT/CPU/CM0/DCACHE/cache
add wave -noupdate -expand /system_tb/DUT/CPU/CM1/DCACHE/cache
add wave -noupdate /system_tb/DUT/CPU/CM1/DCACHE/sc_fail
add wave -noupdate /system_tb/DUT/CPU/CM1/DCACHE/link_addr
add wave -noupdate /system_tb/DUT/CPU/CM1/DCACHE/link_valid
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {5354078 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 207
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {108197950 ps} {114676884 ps}
