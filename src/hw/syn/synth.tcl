# ==============================================================================
# Complete Yosys Synthesis Script targeting SkyWater 130nm (sky130_fd_sc_hd)
# Optimized for OpenROAD physical design execution
# ==============================================================================

yosys -import

# ------------------------------------------------------------------------------
# 1. Environment Setup & Variables
# ------------------------------------------------------------------------------
if {[info exists ::env(PDK_ROOT)]} {
    set pdk_root $::env(PDK_ROOT)
} else {
    set pdk_root "/pdk"
}

set lib_file "$pdk_root/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
# set top_module "core_top"
# set top_module "aps6404l_3sqr_qspi_psram_controller" 
# set top_module "regfile"
# set top_module "alu"
# set top_module "fetch"
# set top_module "branch_unit"
# set top_module "decode"
set top_module "core_top"

# ------------------------------------------------------------------------------
# 2. Read Target Technology Cell Libraries
# ------------------------------------------------------------------------------
# Load Liberty model for mapping and timing estimation
read_liberty -lib $lib_file

# ------------------------------------------------------------------------------
# 3. Read Design Source Files
# ------------------------------------------------------------------------------
# Note: Add all required RTL sources here
read_verilog -sv ../rtl/include/pipeline_pkg.sv
read_verilog -sv ../rtl/lib/logarithmic_shifter.sv
# read_verilog -sv ../rtl/aps6404l_3sqr_qspi_psram_controller.sv 
read_verilog -sv ../rtl/lib/wishbone_if.sv
read_verilog -sv ../rtl/core/writeback.sv
read_verilog -sv ../rtl/core/regfile.sv
read_verilog -sv ../rtl/core/alu.sv
read_verilog -sv ../rtl/core/branch_unit.sv
read_verilog -sv ../rtl/core/decode.sv
read_verilog -sv ../rtl/core/fetch.sv
read_verilog -sv ../rtl/core/memory.sv
read_verilog -sv ../rtl/core/forwarding_unit.sv
read_verilog -sv ../rtl/core/execute.sv
read_verilog -sv ../rtl/core/core_top.sv
# read_verilog -sv psram_controller.v
# read_verilog -sv wishbone_bus.v
# read_verilog -sv ../rtl/core/core_top.sv

# ------------------------------------------------------------------------------
# 4. Elaborate Design Hierarchy & Generic Synthesis
# ------------------------------------------------------------------------------
hierarchy -check -top $top_module

# Convert high-level RTL structures to coarse internal Yosys primitives
procs
opt -full
fsm
opt
wreduce
peepopt
opt_clean

# Infer memory blocks and map to registers / memory cells
memory -nomap
opt
memory_map
opt -full

# ------------------------------------------------------------------------------
# 5. Fine-Grained Gate Reduction & Tech Mapping
# ------------------------------------------------------------------------------
# Convert generic arithmetic and multiplexers to gate-level primitives
share
opt -full

techmap
opt -full

# Map sequential elements (Flip-Flops) to the Sky130 standard cell library
dfflibmap -liberty $lib_file

# Clean up unused logic and optimize constant inputs before ABC mapping
opt_merge
opt_clean

# ------------------------------------------------------------------------------
# 6. Combinational Logic Mapping with ABC
# ------------------------------------------------------------------------------
abc -liberty $lib_file -D 10000

# ------------------------------------------------------------------------------
# 7. Post-Mapping Cleaning & Structural Verification
# ------------------------------------------------------------------------------
# Buffer tie-offs for constants (0/1) to adhere to standard cell rules
hilomap -hicell sky130_fd_sc_hd__conb_1 HI -locell sky130_fd_sc_hd__conb_1 LO

# Remove dangling logic and dead wires generated during cell mapping
opt_clean -purge

# Check for unconnected ports, undriven signals, or synthesis loops
check -assert

# Print area summary and cell usage statistics
tee -o area_report.json stat -json -liberty $lib_file -hierarchy

# ------------------------------------------------------------------------------
# 8. Output Generation
# ------------------------------------------------------------------------------
# Write mapped gate-level structural Verilog netlist for OpenROAD floorplanning/PNR
write_verilog -noattr -noexpr -nohex -nodec synthesis_netlist.v

# Write EDIF format netlist (optional downstream integration)
write_edif synthesis_netlist.edif

# Timing
## Run static timing analysis using your Liberty timing file
# sta

# Optional: Print the report to a log file as well as stdout
tee -o timing_report.log ltp
