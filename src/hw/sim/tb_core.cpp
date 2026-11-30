#include <iostream>
#include <cerrno>
#include <stdint.h>
#include <stdlib.h>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vcore.h" // Match the PREFIX set in CMake
#include "Vcore_pipeline_pkg.h"

const int SIM_CYCLES = 1000;
const int RESET_SEQ_CYCLES = 10;
const uint32_t RESET_VEC = 0x0100;

int cycle = 0;

void tick(Vcore& dut, VerilatedVcdC& tfp) {
    dut.clk = !dut.clk;
    dut.eval();
    tfp.dump(cycle);
    cycle++;
}

long parse_long(char* arg) {
    char* endptr;
    long l = strtol(arg, &endptr, 10);
    if (errno) {
        fprintf(stderr, "Invalid integer: %s\n", arg);
        return errno;
    }

    return l;
}

int main(int argc, char** argv) {
    if (argc != 3) {
        printf("Usage: tb_core <reset_cycles> <sim_cycles>\n");
        return -1;
    }

    long reset_cycles = parse_long(argv[1]);
    long sim_cycles = parse_long(argv[2]);

    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    // Instantiate controller and waveform tracer
    auto top = std::make_unique<Vcore>();
    auto tfp = std::make_unique<VerilatedVcdC>();

    top->trace(tfp.get(), 99);
    tfp->open("sim_output.vcd");

    top->rst_n = 0;

    for (int i = 0; i < reset_cycles; i++) {
        tick(*top, *tfp);
        tick(*top, *tfp);
    }

    top->rst_n = 1;

    for (int i = 0; i < sim_cycles; i++) {
        tick(*top, *tfp);
        tick(*top, *tfp);
    }

    top->final();
    tfp->close();
    std::cout
        << "Simulation completed successfully. Waveform saved to sim_output.vcd"
        << std::endl;

    return 0;
}

