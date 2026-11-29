# Counts x2 from 0 to 100, then halts at loop_end.
# expect: x1=100 x2=100 pc=0x14
.global _start

.text

_start:
addi x1, x0, 100
addi x2, x0, 0

loop_start:
addi x2, x2, 1
beq x2, x1, loop_end
beq x2, x2, loop_start

loop_end:
beq x0, x0, loop_end
