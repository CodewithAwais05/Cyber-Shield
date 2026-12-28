# Usage, from the CYBERSHIELD folder:  vivado -mode batch -source scripts/create_project.tcl
create_project cybershield ./vivado -part xc7a100tcsg324-1 -force
add_files [glob rtl/*.sv]
add_files -fileset constrs_1 constraints/nexys_a7_master.xdc
add_files -fileset sim_1 sim/cybershield_tb.sv
set_property top cybershield_top [current_fileset]
set_property top cybershield_tb [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
update_compile_order -fileset sources_1
