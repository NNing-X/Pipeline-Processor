#----------------------------------------------------------
# Core 1 - Producer
#----------------------------------------------------------
org 0x0000
  li      sp, 0xFFFC
  li      s0, 0x1234
  li      s1, 256
  ori     s2, zero, stack_ptr
  li      s3, 0x0500

producer:
  or      a2, s0, zero
  jal     crc32
  or      s0, a0, zero

producer_push:
  ori     a0, zero, lock_var
  jal     lock

  lw      t3, 0(s2)
  beq     t3, s3, producer_full

  addi    t3, t3, -4
  sw      s0, 0(t3)
  sw      t3, 0(s2)

  jal     unlock

  addi    s1, s1, -1
  bne     s1, zero, producer
  halt

producer_full:
  jal     unlock
  j       producer_push

#----------------------------------------------------------
# Core 2 - Consumer
#----------------------------------------------------------
org 0x0200
  li      sp, 0x7FFC
  li      s0, 256
  li      s1, 0xFFFF
  li      s2, 0
  li      s3, 0
  ori     s4, zero, stack_ptr
  li      s5, 0x0520
  li      s6, 0xFFFF

consumer:
  ori     a0, zero, lock_var
  jal     lock

  lw      t3, 0(s4)
  beq     t3, s5, consumer_empty

  lw      s7, 0(t3)
  sw      zero, 0(t3)
  addi    t3, t3, 4
  sw      t3, 0(s4)

  jal     unlock

  and     s7, s7, s6
  add     s3, s3, s7

  or      a2, s1, zero
  or      a3, s7, zero
  jal     min
  or      s1, a0, zero

  or      a2, s2, zero
  or      a3, s7, zero
  jal     max
  or      s2, a0, zero

  addi    s0, s0, -1
  bne     s0, zero, consumer

  li      t0, 8
  srl     s3, s3, t0

  ori     t0, zero, min_result
  sw      s1, 0(t0)
  sw      s2, 4(t0)
  sw      s3, 8(t0)

  halt

consumer_empty:
  jal     unlock
  j       consumer

#----------------------------------------------------------
# Shared Lock
#----------------------------------------------------------
org 0x0400
lock_var:
  cfw 0x00000000

#----------------------------------------------------------
# Shared Stack Pointer
#----------------------------------------------------------
org 0x0408
stack_ptr:
  cfw 0x00000520

#----------------------------------------------------------
# Shared Stack
#----------------------------------------------------------
org 0x0500
  cfw 0x00000000
  cfw 0x00000000
  cfw 0x00000000
  cfw 0x00000000
  cfw 0x00000000
  cfw 0x00000000
  cfw 0x00000000
  cfw 0x00000000

#----------------------------------------------------------
# Results
#----------------------------------------------------------
org 0x0600
min_result:
  cfw 0x00000000
max_result:
  cfw 0x00000000
avg_result:
  cfw 0x00000000

#----------------------------------------------------------
# Shared Lock Functions
#----------------------------------------------------------
org 0x0800

lock:
  lr.w    t0, (a0)
  bne     t0, zero, lock
  li      t1, 1
  sc.w    t2, t1, (a0)
  bne     t2, zero, lock
  ret

unlock:
  sw      zero, 0(a0)
  ret

#----------------------------------------------------------
# CRC32
# a0 = crc32(a2)
#----------------------------------------------------------
crc32:
  lui     t1, 0x04C11
  ori     t1, t1, 0x7B7
  addi    t1, t1, 0x600
  or      t2, zero, zero
  ori     t3, zero, 32

l1:
  slt     t4, t2, t3
  beq     t4, zero, l2

  ori     t5, zero, 31
  srl     t4, a2, t5
  ori     t5, zero, 1
  sll     a2, a2, t5
  beq     t4, zero, l3
  xor     a2, a2, t1

l3:
  addi    t2, t2, 1
  j       l1

l2:
  or      a0, a2, zero
  ret

#----------------------------------------------------------
# Max
# a0 = max(a2, a3)
#----------------------------------------------------------
max:
  or      a0, zero, a2
  slt     t0, a2, a3
  beq     t0, zero, maxrtn
  or      a0, zero, a3

maxrtn:
  ret

#----------------------------------------------------------
# Min
# a0 = min(a2, a3)
#----------------------------------------------------------
min:
  or      a0, zero, a2
  slt     t0, a3, a2
  beq     t0, zero, minrtn
  or      a0, zero, a3

minrtn:
  ret
