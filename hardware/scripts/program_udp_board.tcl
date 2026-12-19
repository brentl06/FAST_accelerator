if {[llength $argv] != 2} {
    error "Usage: program_udp_board.tcl <routed.dcp> <output.bit>"
}

set checkpoint [file normalize [lindex $argv 0]]
set bitstream [file normalize [lindex $argv 1]]

open_checkpoint $checkpoint
write_bitstream -force $bitstream

open_hw_manager
connect_hw_server -allow_non_jtag
open_hw_target

set devices [get_hw_devices -filter {PART == "xc7a100t"}]
if {[llength $devices] != 1} {
    error "Expected exactly one xc7a100t JTAG device, found [llength $devices]: $devices"
}

set device [lindex $devices 0]
current_hw_device $device
refresh_hw_device -update_hw_probes false $device
set_property PROGRAM.FILE $bitstream $device
program_hw_devices $device
refresh_hw_device -update_hw_probes false $device

puts "PROGRAMMED_DEVICE: $device"
puts "BITSTREAM: $bitstream"
close_hw_manager
