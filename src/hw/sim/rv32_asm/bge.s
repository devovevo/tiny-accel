.global _start

.text
_start:
    li x1, 5
    li x2, 7
    bge x2, x1, jump_target
    addi x1, x1, 1
    addi x1, x1, 1
    addi x1, x1, 1
    addi x1, x1, 1
    addi x1, x1, 1
jump_target:
    nop
