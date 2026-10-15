#include <iostream>
#include <stdint.h>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vmemory.h" // Match the PREFIX set in CMake
#include "Vmemory_pipeline_pkg.h"

const int SIM_CYCLES = 1000;
const int RESET_SEQ_CYCLES = 10;

int cycle = 0;

void tick(Vmemory& dut, VerilatedVcdC& tfp) {
    dut.clk = !dut.clk;
    dut.eval();
    tfp.dump(cycle);
    cycle++;
}

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    // Instantiate controller and waveform tracer
    auto top = std::make_unique<Vmemory>();
    auto tfp = std::make_unique<VerilatedVcdC>();

    top->trace(tfp.get(), 99);
    tfp->open("sim_output.vcd");

    top->clk = 0;
    top->rst_n = 0;
    top->mem_op = 0;
    top->is_bubble = 0;
    top->alu_result_in = 0;
    top->store_data_in = 0;

    for (int i = 0; i < RESET_SEQ_CYCLES; i++) {
        tick(*top, *tfp);
    }

    top->rst_n = 1;

    // We increment addr + val for every successful transaction
    uint32_t addr = 0;
    uint32_t val = 0x5;
    bool read_start = false;
    for (int i = 0; i < SIM_CYCLES; i++) {
        // We set values first, then evaluate
        top->alu_result_in = addr;
        top->store_data_in = val;
        
        if (read_start) {
            top->mem_op = Vmemory_pipeline_pkg::mem_op_e::MEM_OP_LB;
        } else {
            top->mem_op = Vmemory_pipeline_pkg::mem_op_e::MEM_OP_SB;
        }

        // Wait a full period to ensure a definite transition
        tick(*top, *tfp);
        tick(*top, *tfp);

        // Then we check signals are as they should be
        if (!top->stall_out) {
            if (read_start) {
                uint32_t data = top->mem_result_out & 0xFF;
                if (data != val) {
                    printf("Expected 0x%x at 0x%x but got 0x%x\n", val, addr, data);
                }

                addr += 1;
                val = (val + 1) & 0xFF;
            }

            read_start = !read_start;
        } 
    }
    
    top->final();
    tfp->close();
    std::cout << "Simulation completed successfully. Waveform saved to sim_output.vcd" << std::endl;
    return 0;
}
