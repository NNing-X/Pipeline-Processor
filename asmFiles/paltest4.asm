org 0x0000
  li      s0, 0x0400
  li      s1, 0x0404
  li      t3, 1

  # 1. SC without LR, cold cache
  li      s2, 1
  li      t1, 99
  sc.w    t2, t1, (s0)
  bne     t2, t3, finish

  lw      t0, 0(s0)
  li      t1, 10
  bne     t0, t1, finish

  # 2. SC to a different word
  li      s2, 2
  lr.w    t0, (s0)
  bne     t0, t1, finish

  li      t1, 99
  sc.w    t2, t1, (s1)
  bne     t2, t3, finish

  lw      t0, 0(s1)
  li      t1, 20
  bne     t0, t1, finish

  # 3. Successful SC
  li      s2, 3
  lr.w    t0, (s0)
  li      t1, 33
  sc.w    t2, t1, (s0)
  bne     t2, zero, finish

  lw      t0, 0(s0)
  bne     t0, t1, finish

  # 4. Second SC without another LR
  li      s2, 4
  li      t1, 44
  sc.w    t2, t1, (s0)
  bne     t2, t3, finish

  lw      t0, 0(s0)
  li      t1, 33
  bne     t0, t1, finish

  # 5. LR replaces previous reservation
  li      s2, 5
  lr.w    t0, (s0)
  lr.w    t0, (s1)

  li      t1, 99
  sc.w    t2, t1, (s0)
  bne     t2, t3, finish

  # 6. Successful SC to second word
  li      s2, 6
  lr.w    t0, (s1)
  li      t1, 55
  sc.w    t2, t1, (s1)
  bne     t2, zero, finish

  lw      t0, 0(s1)
  bne     t0, t1, finish

  lw      t0, 0(s0)
  li      t1, 33
  bne     t0, t1, finish

  li      s2, 0

finish:
  li      t0, 0x0600
  sw      s2, 0(t0)
  halt

org 0x0200
  halt

org 0x0400
  cfw 10
  cfw 20

org 0x0600
  cfw 0xFFFFFFFF
