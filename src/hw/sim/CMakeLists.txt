cmake_minimum_required(VERSION 3.20)
project(tiny_accel_sim CXX)

find_package(verilator REQUIRED)

set(RTL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../rtl")
set(DV_VERILATOR_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../dv/verilator")

add_executable(
    tb_aps6404l_3sqr_qspi_psram_controller
    tb_aps6404l_3sqr_qspi_psram_controller.cpp
)

verilate(
    tb_aps6404l_3sqr_qspi_psram_controller 
    PREFIX
        Vtb_aps6404l_3sqr_qspi_psram_controller
    SOURCES
        ${RTL_DIR}/aps6404l_3sqr_qspi_psram_controller.sv
        ${DV_VERILATOR_DIR}/tb_aps6404l_3sqr_qspi_psram_controller.sv
    INCLUDE_DIRS
        ${RTL_DIR}
    TOP_MODULE
        tb_aps6404l_3sqr_qspi_psram_controller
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
