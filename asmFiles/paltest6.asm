# Core 1
org 0x0000
  li      s4, 0x0600
  j       counter_main

# Core 2
org 0x0200
  li      s4, 0x0608
  j       counter_main

# Shared program
org 0x0300

counter_main:
  li      s0, 0x0400
  li      s1, 256
  li      s2, 0
  li      s3, 0

counter_retry:
  lr.w    t0, (s0)
  addi    t1, t0, 1
  sc.w    t2, t1, (s0)

  beq     t2, zero, counter_success

  addi    s3, s3, 1
  j       counter_retry

counter_success:
  addi    s2, s2, 1
  addi    s1, s1, -1

  bne     s1, zero, counter_retry

  sw      s2, 0(s4)
  sw      s3, 4(s4)

  halt

# Shared counter
org 0x0400
  cfw 0

# Core 1 results
org 0x0600
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF

# Core 2 results
org 0x0608
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF
