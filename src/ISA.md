# Purpose

We put the ISA here since it's the contract between hardware and
software. Given how important memory is to our results, we elect
to reduce our instruction set greatly to allow us to fit more
area. Through co-design we may choose to add instructions or
other features, but we start with a simplified RISCV-C extension.
We abbreviate it as RV32C

# Registers

We have 8 general purpose 16 bit registers. Maybe we could
register pair for addresses? For now seems okay not doing
it, maybe add an indirect register for the high bits?

Same with a 16 bit IP. For now, let's keep both 16 bit. Later
we could extend it further with the indirect register or
something

This will create issues with how we translate the RISCV-C
instructions, as they still assume a 32 bit register

# Instructions

C.LW
C.SW
C.ADDI
C.JAL
C.LI
C.LUI
C.SRLI
C.SRAI
C.ANDI
C.SUB
C.XOR
C.OR
C.AND
C.ADD
C.SUBW
C.ADDW
C.J
C.BEQZ
C.BNEZ
C.SLLI
C.JR
C.MV
C.JALR

# Resources

Based on this, we will need
1. A 16 bit adder
2. A 16 bit ander
3. A 16 bit xorer
(If decided to add - no instr yet)
4. A 16 bit multiplier
(Heavier)
5. A 16 bit FP adder and multiplier

For now, maybe we focus on just a basic CPU, and if we can
later look at optimizing for HPC/ML - more ML since we'll have
low precision
