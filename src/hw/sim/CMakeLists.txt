cmake_minimum_required(VERSION 3.20)
project(tiny_accel_sim CXX)

find_package(verilator REQUIRED)

set(RTL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../rtl")

add_executable(
    tb_aps6404l_3sqr_qspi_psram_controller
    tb_aps6404l_3sqr_qspi_psram_controller.cpp
)

verilate(
    tb_aps6404l_3sqr_qspi_psram_controller
    PREFIX
        Vaps6404l_3sqr_qspi_psram_controller_flat
    SOURCES
        ${RTL_DIR}/aps6404l_3sqr_qspi_psram_controller_flat.sv
    INCLUDE_DIRS
        ${RTL_DIR}
    TOP_MODULE
        aps6404l_3sqr_qspi_psram_controller_flat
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
