#pragma once

template<typename D, typename A>
class Bus {
    // Read and write to data, outputs cycles
    int read(const A address, D &data);
    // Same deal but write
    int write(const A address, const D data);
};
