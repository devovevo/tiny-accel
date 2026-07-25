#include "../instr.hpp"
#include <cstdint>
#include <sstream>

enum class RV16IOp {
    LUI
};

struct RV16IFields {
    RV16IOp op = RV16IOp::LUI;
    
    uint8_t rd = -1;
    uint8_t rs1 = -1;
    uint8_t rs2 = -1;

    int16_t imm = 0;
};

class Lui : Instruction<uint16_t, struct RV16IFields> {
    public:
        Lui(int16_t imm, uint8_t rd) : fields_({.rd = rd, .imm = imm}) {};
        RV16IFields fields() { return fields_; };
        std::string name() {
            std::stringstream ss;
            ss << "LUI rd=" << fields_.imm << ", rd=" << fields_.rd;
            return ss.str();
        }
        
    private:
        RV16IFields fields_;
};
