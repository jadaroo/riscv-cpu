.global _start

.text

_start:
addi x1, x0, 0
addi x2, x0, 1
addi x3, x0, 20
addi x4, x0, 0
addi x5, x0, 1

loop_start:
add x4, x1, x2
add x1, x2, x0
add x2, x4, x0
addi x5, x5, 1
sw x2, 2(x0)
sh x2, 6(x0)
sb x2, 10(x0)
beq x5, x3, loop_end
beq x0, x0, loop_start

loop_end:
lw x6, 2(x0) 
lh x7, 6(x0)
lb x8, 10(x0)
lhu x9, 6(x0)
lbu x10, 10(x0)

beq x6, x6, loop_end