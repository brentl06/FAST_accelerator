phys_opt_design -directive AggressiveExplore
route_design -directive Explore
phys_opt_design -hold_fix
route_design -preserve
report_utilization -file orb_utilization_routed.rpt
report_timing_summary -delay_type min_max -report_unconstrained -file orb_timing_routed.rpt
report_cdc -file orb_cdc.rpt
report_bus_skew -file orb_bus_skew.rpt
report_drc -file orb_drc.rpt
write_checkpoint -force orb_routed.dcp
