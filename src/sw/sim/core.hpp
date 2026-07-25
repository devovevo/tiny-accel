#pragma once

#include "instr.hpp"

template <typename T, typename A, typename S>
class Core {
    // Steps the core by one and returns
    // corresponding number of cycles
    int step(Instruction<T, S> instr);
    // Gets the current instruction pointer
    A ip();

    // Puts the CPU in a known reset state
    void reset();
};
