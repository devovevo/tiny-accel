.global _start

.text
_start:
    lui x1, 5
    sw x1, 8(x0)
    lw x2, 8(x0)
