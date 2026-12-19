set root [file normalize [file join [file dirname [info script]] ../..]]
source [file join $root constraints orb_rmii_cdc.tcl]
set vendor [file join $root third_party verilog-ethernet]
foreach constraint {lib/axis/syn/vivado/axis_async_fifo.tcl lib/axis/syn/vivado/sync_reset.tcl} {
    source [file join $vendor $constraint]
}
