#include <iostream>
#include <memory>
#include <verilated.h>
#include <verilated_vcd_c.h>
#include "Vtb_aps6404l_3sqr_qspi_psram_controller.h" // Match the PREFIX set in CMake

const int MAX_SIM_EVALS = 1000;
const int EVALS_PER_CYC = 2;

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Verilated::traceEverOn(true);

    // Instantiate controller and waveform tracer
    auto top = std::make_unique<Vtb_aps6404l_3sqr_qspi_psram_controller>();
    auto tfp = std::make_unique<VerilatedVcdC>();

    top->trace(tfp.get(), 99);
    tfp->open("sim_output.vcd");
    
    // Reset sequence
    top->clk = 0;
    top->rst_n = 0;

    bool read_start;
    for (int i = 0; i < MAX_SIM_EVALS; i++) {
        if (i % EVALS_PER_CYC) {
            top->clk = !top->clk;
        }

        // De-assert reset at tick 100
        if (i == 100) {
            top->rst_n = 1;
        }

        if (top->bus_ready && !read_start) {
           top->bus_valid = 1;
           top->bus_addr = 0xAB;

           read_start = true;
        }

        top->sio_i = ((i % 8) < 4) ? 0xC : 0xD;

        top->eval();
        tfp->dump(i);
    }

    top->final();
    tfp->close();
    std::cout << "Simulation completed successfully. Waveform saved to sim_output.vcd" << std::endl;
    return 0;
}
