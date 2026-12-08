.global _start

.text

_start:
lui x15, 1048575
auipc x16, 1048575

loop_end:
beq x6, x6, loop_end