org 0x0000
  li      s4, 0x0600
  j       counter_main

org 0x0200
  li      s4, 0x0608
  j       counter_main

org 0x0300

counter_main:
  li      s0, 0x0400
  li      s1, 256
  li      s2, 0

counter_retry:
  lr.w    t0, (s0)
  addi    t1, t0, 1
  sc.w    t2, t1, (s0)

  bne     t2, zero, counter_retry

  addi    s2, s2, 1
  addi    s1, s1, -1
  bne     s1, zero, counter_retry

  sw      s2, 0(s4)
  halt

org 0x0400
  cfw 0

org 0x0600
  cfw 0xFFFFFFFF

org 0x0608
  cfw 0xFFFFFFFF
