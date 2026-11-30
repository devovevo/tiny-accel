.global _start

.text
_start:
    li x1, 0
    li x2, 10
loop_start:
    bge x1, x2, loop_end
    addi x1, x1, 1
    j loop_start
loop_end:
    nop
