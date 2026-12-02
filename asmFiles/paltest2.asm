org 0x0000
  li      s0, 0x0400
  li      s1, 0x0440
  li      s2, 0x0480
  li      s3, 0x04C0

  # Load A
  lw      t0, 0(s0)
  lw      t1, 4(s0)

  # Make A dirty
  li      t0, 11
  li      t1, 12
  sw      t0, 0(s0)
  sw      t1, 4(s0)

  # Load B and make B dirty
  lw      t0, 0(s1)
  li      t0, 21
  li      t1, 22
  sw      t0, 0(s1)
  sw      t1, 4(s1)

  # Access A, making B LRU
  lw      t0, 0(s0)

  # Load C, should evict B
  li      s4, 1
  lw      t0, 0(s2)
  li      t1, 31
  bne     t0, t1, finish
  lw      t0, 4(s2)
  li      t1, 32
  bne     t0, t1, finish

  # Check A
  li      s4, 2
  lw      t0, 0(s0)
  li      t1, 11
  bne     t0, t1, finish
  lw      t0, 4(s0)
  li      t1, 12
  bne     t0, t1, finish

  # Reload B after eviction
  li      s4, 3
  lw      t0, 0(s1)
  li      t1, 21
  bne     t0, t1, finish
  lw      t0, 4(s1)
  li      t1, 22
  bne     t0, t1, finish

  # Write miss on D
  li      s4, 4
  li      t0, 41
  sw      t0, 0(s3)

  lw      t0, 0(s3)
  li      t1, 41
  bne     t0, t1, finish

  # Unmodified word must survive
  lw      t0, 4(s3)
  li      t1, 42
  bne     t0, t1, finish

  # Dirty block in last cache set
  li      t0, 0x0538
  li      t1, 71
  li      t2, 72
  sw      t1, 0(t0)
  sw      t2, 4(t0)

  li      s4, 0

finish:
  li      t0, 0x0600
  sw      s4, 0(t0)
  halt

org 0x0200
  halt

org 0x0400
  cfw 1
  cfw 2

org 0x0440
  cfw 3
  cfw 4

org 0x0480
  cfw 31
  cfw 32

org 0x04C0
  cfw 5
  cfw 42

org 0x0538
  cfw 0
  cfw 0

org 0x0600
  cfw 0xFFFFFFFF
