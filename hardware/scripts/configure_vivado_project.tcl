set root [file normalize [file join [file dirname [info script]] ../..]]
set project_file [file join $root hardware vivado ORB-SLAM-on-FPGA.xpr]
file copy $project_file ${project_file}.[clock format [clock seconds] -format %Y%m%d_%H%M%S].bak
open_project $project_file
set_property XPM_LIBRARIES {XPM_CDC XPM_MEMORY XPM_FIFO} [current_project]
foreach directory {common system_top system_top/orb system_top/orb/brief system_top/orb/fast system_top/orb/orientation network} {
    foreach source [glob -nocomplain [file join $root hardware rtl $directory *.sv] [file join $root hardware rtl $directory *.v]] {
        if {![llength [get_files -quiet $source]]} { add_files -norecurse $source }
    }
}
foreach directory {rtl lib/axis/rtl} {
    foreach source [glob [file join $root hardware third_party verilog-ethernet $directory *.v]] {
        if {![llength [get_files -quiet $source]]} { add_files -norecurse $source }
    }
}
foreach name {orb_board.xdc orb_udp.xdc} {
    set source [file join $root hardware constraints $name]
    if {![llength [get_files -quiet $source]]} { add_files -fileset constrs_1 -norecurse $source }
}
set_property top orb_udp_board_top [get_filesets sources_1]
set_property strategy {Vivado Synthesis Defaults} [get_runs synth_1]
set_property strategy {Vivado Implementation Defaults} [get_runs impl_1]
set_property STEPS.SYNTH_DESIGN.ARGS.DIRECTIVE Default [get_runs synth_1]
set_property STEPS.OPT_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]
set_property STEPS.PLACE_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]
set_property STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE Default [get_runs impl_1]
set_property STEPS.PHYS_OPT_DESIGN.IS_ENABLED false [get_runs impl_1]
set_property STEPS.POST_ROUTE_PHYS_OPT_DESIGN.IS_ENABLED false [get_runs impl_1]
set_property STEPS.POWER_OPT_DESIGN.IS_ENABLED false [get_runs impl_1]
set_property STEPS.POST_PLACE_POWER_OPT_DESIGN.IS_ENABLED false [get_runs impl_1]
set_property AUTO_INCREMENTAL_CHECKPOINT 0 [get_runs synth_1]
set_property INCREMENTAL_CHECKPOINT {} [get_runs synth_1]
foreach name {post_synth.tcl post_route.tcl} {
    set hook [file join $root hardware vivado hooks $name]
    if {![llength [get_files -quiet $hook]]} { add_files -fileset utils_1 -norecurse $hook }
}
set_property STEPS.SYNTH_DESIGN.TCL.POST [file join $root hardware vivado hooks post_synth.tcl] [get_runs synth_1]
set_property STEPS.ROUTE_DESIGN.TCL.POST [file join $root hardware vivado hooks post_route.tcl] [get_runs impl_1]
update_compile_order -fileset sources_1
puts "ORB_PROJECT: $project_file"
puts "SYNTH_STATUS: [get_property STATUS [get_runs synth_1]]"
puts "IMPL_STATUS: [get_property STATUS [get_runs impl_1]]"
foreach name {STEPS.PLACE_DESIGN.ARGS.DIRECTIVE STEPS.ROUTE_DESIGN.ARGS.DIRECTIVE STEPS.PHYS_OPT_DESIGN.IS_ENABLED STEPS.ROUTE_DESIGN.TCL.POST} {
    puts "$name: [get_property $name [get_runs impl_1]]"
}
close_project
