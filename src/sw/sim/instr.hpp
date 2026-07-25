#pragma once

#include <string>

template<typename T, typename S>
class Instruction {
    public:
    // Readable name of this instruction
    std::string name();
    // The hex code of what we're dealing with
    T opcode();
    // Fields for ease of use
    S fields();
};
