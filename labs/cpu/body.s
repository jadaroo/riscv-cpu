	.attribute	4, 16
	.attribute	5, "rv32i2p1"
	.file	"test_c.c"
	.text
	.globl	_start                          # -- Begin function _start
	.p2align	2
	.type	_start,@function
_start:                                 # @_start
# %bb.0:
	#APP
	li	sp, 256
	jal	main
.Ltmp0:
	j	.Ltmp0
	#NO_APP
.Lfunc_end0:
	.size	_start, .Lfunc_end0-_start
                                        # -- End function
	.globl	calculate_fib                   # -- Begin function calculate_fib
	.p2align	2
	.type	calculate_fib,@function
calculate_fib:                          # @calculate_fib
# %bb.0:
	lw	a0, 0(a0)
	lw	a1, 0(a1)
	add	a0, a1, a0
	ret
.Lfunc_end1:
	.size	calculate_fib, .Lfunc_end1-calculate_fib
                                        # -- End function
	.globl	main                            # -- Begin function main
	.p2align	2
	.type	main,@function
main:                                   # @main
# %bb.0:
	addi	sp, sp, -32
	sw	ra, 28(sp)                      # 4-byte Folded Spill
	sw	s0, 24(sp)                      # 4-byte Folded Spill
	sw	s1, 20(sp)                      # 4-byte Folded Spill
	li	a1, 0
	li	a0, 1
	sw	a0, 16(sp)
	li	s0, 19
.LBB2_1:                                # =>This Inner Loop Header: Depth=1
	mv	s1, a0
	sw	a1, 12(sp)
	addi	a0, sp, 12
	addi	a1, sp, 16
	call	calculate_fib
	addi	s0, s0, -1
	sw	a0, 16(sp)
	mv	a1, s1
	bnez	s0, .LBB2_1
# %bb.2:
	lw	ra, 28(sp)                      # 4-byte Folded Reload
	lw	s0, 24(sp)                      # 4-byte Folded Reload
	lw	s1, 20(sp)                      # 4-byte Folded Reload
	addi	sp, sp, 32
	ret
.Lfunc_end2:
	.size	main, .Lfunc_end2-main
                                        # -- End function
	.ident	"clang version 23.1.4"
	.section	".note.GNU-stack","",@progbits
	.addrsig
