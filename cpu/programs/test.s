    li   t2, 0xFFFFFF00     # GPIO base address
    li   t0, 0x3FF
    sw   t0, 0x8(t2)        # DIR
loop:
    lw   t1, 0x0(t2)        # IN
    srli t1, t1, 0xA
    sw   t1, 0x4(t2)        # OUT
    beq  x0, x0, loop