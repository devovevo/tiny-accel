#include "../core.hpp"
#include "16i.cpp"
#include <cassert>

class RV16ICore : Core<uint32_t, uint32_t, RV16IFields>  {
public:
    // Steps the core by one and returns
    // corresponding number of cycles
    int step(Instruction<uint32_t, RV16IFields> instr) {
        RV16IFields fields = instr.fields();
        RV16IOp op = fields.op;

        switch (op) {
            case RV16IOp::LUI:
                reg_[fields.rd] = fields.imm << 12;
                break;
        }
        
        return 0;
    };

    // Gets the current instruction pointer
    uint32_t ip();

    // Puts the CPU in a known reset state
    void reset();

private:
   uint16_t reg_[8];
   uint16_t ip_;
};
