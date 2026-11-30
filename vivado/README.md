# Vivado GUI project

Open ORB-SLAM-on-FPGA.xpr. Top: orb_udp_board_top, xc7a100tcsg324-1.

Run settings mirror orb_hardware/scripts/check_udp_board.tcl:

- Synthesis defaults, with XPM libraries enabled; no incremental checkpoint.
- Post-synthesis hook hooks/post_synth.tcl applies Ethernet CDC constraints.
- Implementation defaults: opt_design, default placement and default routing.
- Post-route hook hooks/post_route.tcl runs AggressiveExplore physical
  optimization, Explore routing, hold fixing and preserve routing, then writes
  ORB timing/utilization/CDC/bus-skew/DRC reports and orb_routed.dcp.
- Separate project physical/power optimization steps are disabled to avoid
  changing or duplicating the Tcl sequence.

GUI-generated results are in ORB-SLAM-on-FPGA.runs/synth_1 and impl_1.
Reopen the project after external settings updates. Existing run results are
not refreshed by configuring settings; reset/relaunch when a new build is wanted.
The project configuration script backs up the XPR before updating it.
