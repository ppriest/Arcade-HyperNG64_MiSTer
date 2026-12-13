# Dump the worst setup-timing paths for the clk_sys domain from the
# already-compiled database, without a recompile. Run from the directory that
# holds the database (the repo root for build.sh, build/ for build_staged.py):
#   quartus_sta -t scripts/report_worst_paths.tcl <revision>
# The revision is the trailing argument; it defaults to the one below.
set rev ""
if {[llength $quartus(args)] > 0} { set rev [lindex $quartus(args) 0] }
if {$rev eq ""} {
    set qsfs [glob -nocomplain *.qsf]
    if {[llength $qsfs] != 1} { puts "give the revision: quartus_sta -t report_worst_paths.tcl <rev>"; exit 1 }
    set rev [file rootname [lindex $qsfs 0]]
}
project_open $rev
create_timing_netlist
read_sdc
update_timing_netlist

# --- core-specific: edit for this core -------------------------------------
# The main core clock, as the STA names it. Not the template's emu PLL output 0: this core's PLL is
# an altera_pll instance, counter 1 is clk1x 62.5 MHz, which HyperNG64.sv drives clk_sys with.
set clk "emu|pll|pll_inst|altera_pll_i|cyclonev_pll|counter\[1\].output_counter|divclk"
# ---------------------------------------------------------------------------

report_timing -setup -npaths 15 -detail full_path -from_clock $clk -to_clock $clk \
    -panel_name "Worst 15 setup paths (clk_sys)" -file "output_files/worst_paths_$rev.rpt"

delete_timing_netlist
# -dont_export_assignments: project_close otherwise RE-SAVES the .qsf,
# reordering it and reverting hand edits (a VERILOG_MACRO has been lost that way).
project_close -dont_export_assignments
