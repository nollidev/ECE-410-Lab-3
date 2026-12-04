start:
    addi sp, x0, 1024        # set up stack (adjust for your memory map)
    addi a0, x0, 10          # n = 10
    jalr ra, %lo(fib)(x0)    # call fib
halt:
    beq  x0, x0, halt        # a0 = 55

fib:
    addi t0, x0, 2
    blt  a0, t0, done        # n < 2: return n

    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    addi s0, a0, 0           # s0 = n

    addi a0, s0, -1
    jalr ra, %lo(fib)(x0)    # fib(n-1)
    sw   a0, 4(sp)

    addi a0, s0, -2
    jalr ra, %lo(fib)(x0)    # fib(n-2)
    lw   t0, 4(sp)
    add  a0, a0, t0

    lw   s0, 8(sp)
    lw   ra, 12(sp)
    addi sp, sp, 16
done:
    jalr x0, 0(ra)           # return