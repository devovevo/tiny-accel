#include <iostream>
#include <stdint.h>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vfetch.h" // Match the PREFIX set in CMake

const int SIM_CYCLES = 1000;
const int RESET_SEQ_CYCLES = 10;
const uint32_t RESET_VEC = 0x0;

int cycle = 0;

void tick(Vfetch& dut, VerilatedVcdC& tfp) {
    dut.clk = !dut.clk;
    dut.eval();
    tfp.dump(cycle);
    cycle++;
}

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    // Instantiate controller and waveform tracer
    auto top = std::make_unique<Vfetch>();
    auto tfp = std::make_unique<VerilatedVcdC>();

    top->trace(tfp.get(), 99);
    tfp->open("sim_output.vcd");

    top->clk = 0;
    top->rst_n = 0;
    top->branch_taken = 0;
    top->branch_target = 0;
    top->stall_in = 0;

    for (int i = 0; i < RESET_SEQ_CYCLES; i++) {
        tick(*top, *tfp);
        tick(*top, *tfp);
    }

    top->rst_n = 1;

    uint32_t addr = RESET_VEC;
    for (int i = 0; i < SIM_CYCLES; i++) {
        if (top->instr_valid_out) {
            if (top->pc_out != addr) {
                printf("Expected 0x%x for pc got 0x%x\n",
                        addr, top->pc_out);
            }

            printf("At 0x%x got 0x%x\n", top->pc_out, top->instr_out);
            addr += 4;
        }

        tick(*top, *tfp);
        tick(*top, *tfp);
    }

    const uint32_t jump_target = 0x0;

    top->branch_taken = true;
    top->branch_target = jump_target;

    tick(*top, *tfp);
    tick(*top, *tfp);

    if (top->pc_out != jump_target) {
        printf("Expected %d for post branch pc got %d\n",
                jump_target, top->pc_out);
    }

    top->final();
    tfp->close();
    std::cout
        << "Simulation completed successfully. Waveform saved to sim_output.vcd"
        << std::endl;

    return 0;
}
