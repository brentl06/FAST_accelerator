set root [file normalize [file join [file dirname [info script]] ..]]
open_checkpoint [file join $root orb_test_output udp_board_20261125_162208 routed.dcp]
puts "ORB_ROUTED_CHECKPOINT_OPENED"
