cmake_minimum_required(VERSION 3.27)
project(tiny_accel_sim CXX)

find_package(verilator REQUIRED)

set(RTL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../rtl")

# ------------------------------------------------------------------------------
# Target 1: APS6404L QSPI PSRAM Controller
# ------------------------------------------------------------------------------
add_executable(
    tb_aps6404l_3sqr_qspi_psram_controller
    tb_aps6404l_3sqr_qspi_psram_controller.cpp
)

verilate(
    tb_aps6404l_3sqr_qspi_psram_controller
    PREFIX
        Vaps6404l_3sqr_qspi_psram_controller_flat
    TOP_MODULE
        aps6404l_3sqr_qspi_psram_controller_flat
    SOURCES
        "${RTL_DIR}/mem/aps6404l_3sqr_qspi_psram_controller.sv"
        "${RTL_DIR}/mem/aps6404l_3sqr_qspi_psram_controller_flat.sv"
    INCLUDE_DIRS
        "${RTL_DIR}/lib"
    TRACE_VCD
    VERILATOR_ARGS
        -Wall
        --trace-structs
        --trace-params
)

target_compile_options(
    tb_aps6404l_3sqr_qspi_psram_controller
    PRIVATE
        -Wall
        -Wextra
        -Wno-sign-compare
)

# ------------------------------------------------------------------------------
# Target 2: Flip Flop SRAM Controller
# ------------------------------------------------------------------------------
add_executable(
    tb_flip_flop_sram_controller
    tb_flip_flop_sram_controller.cpp
)

verilate(
    tb_flip_flop_sram_controller
    PREFIX
        Vflip_flop_sram_controller_flat
    TOP_MODULE
        flip_flop_sram_controller_flat
    SOURCES
        "${RTL_DIR}/mem/flip_flop_sram_controller.sv"
        "${RTL_DIR}/mem/flip_flop_sram_controller_flat.sv"
    INCLUDE_DIRS
        "${RTL_DIR}/lib"
    TRACE_VCD
    VERILATOR_ARGS
        -Wall
        --trace-structs
        --trace-params
)

target_compile_options(
    tb_flip_flop_sram_controller
    PRIVATE
        -Wall
        -Wextra
        -Wno-sign-compare
)


# ------------------------------------------------------------------------------
# Target 3: Memory
# ------------------------------------------------------------------------------
add_executable(
    tb_memory
    tb_memory.cpp
)

verilate(
    tb_memory
    PREFIX
        Vmemory
    TOP_MODULE
        top_memory_sim
    SOURCES
        "${RTL_DIR}/sim/top_memory_sim.sv"
        "${RTL_DIR}/core/memory.sv"
        "${RTL_DIR}/include/pipeline_pkg.sv"
        "${RTL_DIR}/mem/flip_flop_sram_controller.sv"
    INCLUDE_DIRS
        "${RTL_DIR}/lib"
    TRACE_VCD
    VERILATOR_ARGS
        -Wall
        -Wno-UNUSED
        --trace-structs
        --trace-params
)

target_compile_options(
    tb_memory
    PRIVATE
        -Wall
        -Wextra
        -Wno-sign-compare
)

# ------------------------------------------------------------------------------
# Target 4: Fetch
# ------------------------------------------------------------------------------
add_executable(
    tb_fetch
    tb_fetch.cpp
)

verilate(
    tb_fetch
    PREFIX
        Vfetch
    TOP_MODULE
        top_fetch_sim
    SOURCES
        "${RTL_DIR}/sim/top_fetch_sim.sv"
        "${RTL_DIR}/core/fetch.sv"
        "${RTL_DIR}/include/pipeline_pkg.sv"
        "${RTL_DIR}/mem/flip_flop_sram_controller.sv"
    INCLUDE_DIRS
        "${RTL_DIR}/lib"
    TRACE_VCD
    VERILATOR_ARGS
        -Wall
        -Wno-UNUSED
        --trace-structs
        --trace-params
)

target_compile_options(
    tb_fetch
    PRIVATE
        -Wall
        -Wextra
        -Wno-sign-compare
)

# ------------------------------------------------------------------------------
# Target 5: Core
# ------------------------------------------------------------------------------
add_executable(
    tb_core
    tb_core.cpp
)

verilate(
    tb_core
    PREFIX
        Vcore
    TOP_MODULE
        top_core_sim
    SOURCES
        "${RTL_DIR}/sim/top_core_sim.sv"
        "${RTL_DIR}/core/core.sv"
        "${RTL_DIR}/core/fetch.sv"
        "${RTL_DIR}/core/decode.sv"
        "${RTL_DIR}/core/regfile.sv"
        "${RTL_DIR}/core/execute.sv"
        "${RTL_DIR}/core/alu.sv"
        "${RTL_DIR}/core/branch_unit.sv"
        "${RTL_DIR}/core/forwarding_unit.sv"
        "${RTL_DIR}/core/memory.sv"
        "${RTL_DIR}/core/writeback.sv"
        "${RTL_DIR}/include/pipeline_pkg.sv"
        "${RTL_DIR}/mem/flip_flop_sram_controller.sv"
        "${RTL_DIR}/mem/core_wishbone_arbiter.sv"
    INCLUDE_DIRS
        "${RTL_DIR}/lib"
    TRACE_VCD
    VERILATOR_ARGS
        -Wall
        -Wno-UNUSED
        --trace-structs
        --trace-params
)

target_compile_options(
    tb_core
    PRIVATE
        -Wall
        -Wextra
        -Wno-sign-compare
)
