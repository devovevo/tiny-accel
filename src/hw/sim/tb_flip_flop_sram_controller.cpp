#include <iostream>
#include <stdint.h>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vflip_flop_sram_controller_flat.h" // Match the PREFIX set in CMake

const int SIM_CYCLES = 1000;
const int RESET_SEQ_CYCLES = 10;

int cycle = 0;

void tick(Vflip_flop_sram_controller_flat& dut, VerilatedVcdC& tfp) {
    dut.clk = !dut.clk;
    dut.eval();
    tfp.dump(cycle);
    cycle++;
}

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    // Instantiate controller and waveform tracer
    auto top = std::make_unique<Vflip_flop_sram_controller_flat>();
    auto tfp = std::make_unique<VerilatedVcdC>();

    top->trace(tfp.get(), 99);
    tfp->open("sim_output.vcd");
    
    // Reset sequence
    // Rst is active low
    top->clk = 0;
    top->rst_n = 0;
    top->bus_cyc = 0;
    top->bus_stb = 0;
    top->bus_we = 1;
    top->bus_addr = 0;
    top->bus_data_mosi = 0;
    top->bus_sel = 0;

    for (int i = 0; i < RESET_SEQ_CYCLES; i++) {
        tick(*top, *tfp);
    }

    // We set bus to always be on, and select a full 32 bit word
    top->rst_n = 1;
    top->bus_cyc = 1;
    top->bus_stb = 1;
    top->bus_sel = 0xF;

    // We increment addr + val for every successful transaction
    uint32_t addr = 0;
    uint32_t val = 0xAB;
    bool read_start = false;
    for (int i = 0; i < SIM_CYCLES; i++) {
        // We set values first, then evaluate
        top->bus_addr = addr;
        top->bus_data_mosi = val;

        top->bus_we = !read_start; 

        // Wait a full period to ensure a definite transition
        tick(*top, *tfp);
        tick(*top, *tfp);

        // Then we check signals are as they should be
        if (top->bus_ack) {
            if (read_start) {
                uint32_t data = top->bus_data_miso;
                if (data != val) {
                    printf("Expected 0x%x at 0x%x but got 0x%x\n", val, addr, data);
                }

                addr++;
                val++;
            }

            read_start = !read_start;
        }
    }

    top->final();
    tfp->close();
    std::cout << "Simulation completed successfully. Waveform saved to sim_output.vcd" << std::endl;
    return 0;
}
