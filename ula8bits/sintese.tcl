set projeto $::env(PROJECT_DIR)
set saida $::env(OUTPUT_DIR)
set_db library [list $::env(LIB_FILE)]

read_hdl -language sv [file join $projeto frontend ula8bits.sv]
elaborate ula8bits
set_top_module ula8bits
check_design -unresolved ula8bits
read_sdc [file join $projeto constraints ula8bits.sdc]

syn_generic
syn_map
syn_opt

report_area  > "${saida}/reports/ula8bits_area.rpt"
report_gates > "${saida}/reports/ula8bits_gates.rpt"
report_power > "${saida}/reports/ula8bits_power.rpt"
write_hdl    > "${saida}/deliverables/ula8bits_sintetizado.v"

if {$::env(OPEN_GUI) eq "1"} {
    gui_show
} else {
    exit
}
