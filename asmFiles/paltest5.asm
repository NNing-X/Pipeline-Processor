# Core 1
org 0x0000
  li      s0, 0x0400
  li      s1, 0x0510
  li      s2, 0x0518
  li      s3, 0x0600

  # Case 1: Remote load
  lr.w    t0, (s0)
  li      t3, 1
  sw      t3, 0(s1)

c1_wait1:
  lw      t4, 0(s2)
  bne     t4, t3, c1_wait1

  li      t1, 11
  sc.w    t2, t1, (s0)
  sw      t2, 0(s3)
  lw      t0, 0(s0)
  sw      t0, 4(s3)

  # Case 2: Remote store to same word
  lr.w    t0, (s0)
  li      t3, 2
  sw      t3, 0(s1)

c1_wait2:
  lw      t4, 0(s2)
  bne     t4, t3, c1_wait2

  li      t1, 99
  sc.w    t2, t1, (s0)
  sw      t2, 8(s3)
  lw      t0, 0(s0)
  sw      t0, 12(s3)

  # Case 3: Remote store to same block
  lr.w    t0, (s0)
  li      t3, 3
  sw      t3, 0(s1)

c1_wait3:
  lw      t4, 0(s2)
  bne     t4, t3, c1_wait3

  li      t1, 99
  sc.w    t2, t1, (s0)
  sw      t2, 16(s3)
  lw      t0, 0(s0)
  sw      t0, 20(s3)

  # Case 4: Remote store to different block
  lr.w    t0, (s0)
  li      t3, 4
  sw      t3, 0(s1)

c1_wait4:
  lw      t4, 0(s2)
  bne     t4, t3, c1_wait4

  li      t1, 55
  sc.w    t2, t1, (s0)
  sw      t2, 24(s3)
  lw      t0, 0(s0)
  sw      t0, 28(s3)

  # Case 5: Both cores compete
  lr.w    t0, (s0)
  li      t3, 5
  sw      t3, 0(s1)

c1_wait5:
  lw      t4, 0(s2)
  bne     t4, t3, c1_wait5

  li      t1, 111
  sc.w    t2, t1, (s0)
  sw      t2, 32(s3)

  halt

# Core 2
org 0x0200
  li      s0, 0x0400
  li      s1, 0x0510
  li      s2, 0x0518

  # Case 1: Read same address
  li      t3, 1

c2_wait1:
  lw      t4, 0(s1)
  bne     t4, t3, c2_wait1

  lw      t0, 0(s0)
  sw      t3, 0(s2)

  # Case 2: Write same word
  li      t3, 2

c2_wait2:
  lw      t4, 0(s1)
  bne     t4, t3, c2_wait2

  li      t1, 22
  sw      t1, 0(s0)
  sw      t3, 0(s2)

  # Case 3: Write same block
  li      t3, 3

c2_wait3:
  lw      t4, 0(s1)
  bne     t4, t3, c2_wait3

  li      t1, 33
  sw      t1, 4(s0)
  sw      t3, 0(s2)

  # Case 4: Write different block
  li      t3, 4

c2_wait4:
  lw      t4, 0(s1)
  bne     t4, t3, c2_wait4

  li      t1, 44
  sw      t1, 8(s0)
  sw      t3, 0(s2)

  # Case 5: Both cores compete
  li      t3, 5

c2_wait5:
  lw      t4, 0(s1)
  bne     t4, t3, c2_wait5

  lr.w    t0, (s0)
  sw      t3, 0(s2)

  li      t1, 222
  sc.w    t2, t1, (s0)

  li      t0, 0x0628
  sw      t2, 0(t0)

  halt

# Shared data
org 0x0400
  cfw 10
  cfw 20
  cfw 0
  cfw 0

org 0x0510
  cfw 0

org 0x0518
  cfw 0

# Results
org 0x0600
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF
  cfw 0xFFFFFFFF

org 0x0628
  cfw 0xFFFFFFFF
