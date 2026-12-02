# Core 1
org 0x0000
  li      s0, 0x0400
  li      s1, 0x0510
  li      s2, 0x0518
  li      s3, 0

  # I -> S
  lw      t0, 0(s0)
  lw      t1, 4(s0)

  li      t0, 1
  sw      t0, 0(s1)

c1_wait1:
  lw      t1, 0(s2)
  bne     t1, t0, c1_wait1

  # S -> M, invalidate Core 2
  li      t0, 101
  li      t1, 202
  sw      t0, 0(s0)
  sw      t1, 4(s0)

  li      t0, 2
  sw      t0, 0(s1)

c1_wait2:
  lw      t1, 0(s2)
  bne     t1, t0, c1_wait2

  # Core 2 now owns the dirty block
  # I -> M, remote M -> I
  li      t0, 505
  sw      t0, 0(s0)

  # Check the other word was preserved
  lw      t0, 4(s0)
  li      t1, 404
  beq     t0, t1, c1_check_done
  li      s3, 1

c1_check_done:
  li      t0, 3
  sw      t0, 0(s1)

c1_wait3:
  lw      t1, 0(s2)
  bne     t1, t0, c1_wait3

  li      t0, 0x0600
  sw      s3, 0(t0)
  halt

# Core 2
org 0x0200
  li      s0, 0x0400
  li      s1, 0x0510
  li      s2, 0x0518
  li      s3, 0

  li      t0, 1

c2_wait1:
  lw      t1, 0(s1)
  bne     t1, t0, c2_wait1

  # Both caches should be Shared
  lw      t0, 0(s0)
  li      t1, 10
  beq     t0, t1, c2_check1
  ori     s3, s3, 1

c2_check1:
  lw      t0, 4(s0)
  li      t1, 20
  beq     t0, t1, c2_ack1
  ori     s3, s3, 1

c2_ack1:
  li      t0, 1
  sw      t0, 0(s2)

  li      t0, 2

c2_wait2:
  lw      t1, 0(s1)
  bne     t1, t0, c2_wait2

  # Core 1: M -> S
  lw      t0, 0(s0)
  li      t1, 101
  beq     t0, t1, c2_check2
  ori     s3, s3, 2

c2_check2:
  lw      t0, 4(s0)
  li      t1, 202
  beq     t0, t1, c2_write
  ori     s3, s3, 2

c2_write:
  # Core 2: S -> M
  li      t0, 303
  li      t1, 404
  sw      t0, 0(s0)
  sw      t1, 4(s0)

  li      t0, 2
  sw      t0, 0(s2)

  li      t0, 3

c2_wait3:
  lw      t1, 0(s1)
  bne     t1, t0, c2_wait3

  lw      t0, 0(s0)
  li      t1, 505
  beq     t0, t1, c2_check3
  ori     s3, s3, 4

c2_check3:
  lw      t0, 4(s0)
  li      t1, 404
  beq     t0, t1, c2_ack3
  ori     s3, s3, 4

c2_ack3:
  li      t0, 3
  sw      t0, 0(s2)

  li      t0, 0x0608
  sw      s3, 0(t0)
  halt

# Shared data
org 0x0400
  cfw 10
  cfw 20

org 0x0510
  cfw 0

org 0x0518
  cfw 0

org 0x0600
  cfw 0xFFFFFFFF

org 0x0608
  cfw 0xFFFFFFFF
