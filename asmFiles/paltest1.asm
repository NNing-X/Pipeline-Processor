org 0x0000
  li      s0, 0x0400

  # 1. ALU forwarding
  li      s1, 1
  addi    t0, zero, 5
  addi    t1, t0, 7
  add     t2, t1, t0
  li      t3, 17
  bne     t2, t3, finish

  # 2. Store forwarding and load-use
  li      s1, 2
  sw      t2, 0(s0)
  lw      t4, 0(s0)
  addi    t5, t4, 1
  sw      t5, 4(s0)
  lw      t6, 4(s0)
  li      t0, 18
  bne     t6, t0, finish

  # 3. Logical operations
  li      s1, 3
  li      t0, 0x55
  li      t1, 0x0F

  and     t2, t0, t1
  li      t3, 0x05
  bne     t2, t3, finish

  or      t2, t0, t1
  li      t3, 0x5F
  bne     t2, t3, finish

  xor     t2, t0, t1
  li      t3, 0x5A
  bne     t2, t3, finish

  # 4. Shift and signed comparison
  li      s1, 4
  li      t0, 5
  li      t1, 4
  sll     t2, t0, t1
  li      t3, 80
  bne     t2, t3, finish
  srl     t2, t2, t1
  bne     t2, t0, finish

  li      t0, -1
  li      t1, 1
  slt     t2, t0, t1
  bne     t2, t1, finish

  # 5. Branch and pipeline flush
  li      s1, 5
  li      t0, 18
  lw      t1, 4(s0)
  beq     t0, t1, taken

  sw      zero, 0(s0)
  j       finish

taken:
  bne     t0, t1, finish
  lw      t2, 0(s0)
  li      t3, 17
  bne     t2, t3, finish

  # 6. JAL and return
  li      s1, 6
  li      a2, 7
  jal     test_func
  li      t0, 10
  bne     a0, t0, finish

  # 7. Zero register
  li      s1, 7
  li      t1, 4
  addi    zero, zero, 1
  addi    t0, zero, 4
  bne     t0, t1, finish

  # PASS
  li      s1, 0

finish:
  li      t0, 0x0600
  sw      s1, 0(t0)
  halt

test_func:
  addi    a0, a2, 3
  ret

org 0x0200
  halt

org 0x0400
  cfw 0x00000000
  cfw 0x00000000

org 0x0600
  cfw 0xFFFFFFFF
