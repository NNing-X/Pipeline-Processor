#core1
org 0x0000
  li s0, 0x1234 #seed
  li s1, 256 #num of iteration

produce:
  mv a2, s0 #send seed to CRC
  jal crc32
  mv s0, a0 #store CRC result

push_retry:
  jal lock

  lw t3, 0x408($0) #read stack pointer
  li t4, 0x500 #address when full
  beq t3, t4, full #if full jump to full

  addi t3, t3, -4
  sw s0, 0(t3) # push CRC result
  sw t3, 0x408($0)#store new stack pointer

  jal unlock

  addi s1, s1, -1 #num of iteration-1
  bnez s1, produce
  halt

full:
  jal unlock
  j push_retry

#core2
org 0x0200

  li s0, 256
  li s1, 65535 # Minimum
  li s2, 0 # Maximum
  li s3, 0 # Sum

consume:
  jal lock

  lw t3, 0x408($0)#sp
  li t4, 0x508 #address when empty
  beq t3, t4, empty

  lw s4, 0(t3) #pop
  sw zero, 0(t3)
  addi t3, t3, 4
  sw t3, 0x408($0)

  jal unlock

  slli s4, s4, 16 # remove higher 16bits
  srli s4, s4, 16

  add s3, s3, s4 # Sum += value

  bge s4, s1, check_max
  mv s1, s4 # update min

check_max:
  bge s2, s4, next
  mv s2, s4 # update max

next:
  addi s0, s0, -1
  bnez s0, consume #not finish, continue consume

  srli s3, s3, 8 # Average = Sum / 256

  sw s1, 0x600(zero) #store Min
  sw s2, 0x604(zero) #store Max
  sw s3, 0x608(zero) #store Average

  halt

empty:
  jal unlock
  j consume


#shared memory initialization
org 0x0400
  cfw 0 # Lock: initially unlocked

org 0x0408
  cfw 0x0508 #sp: intially at empty address

org 0x0500
  cfw 0 #stack bottom 500
  cfw 0 #stack top 504

org 0x0600
  cfw 0 # Min result
  cfw 0 # Max result
  cfw 0 # Average result

#lock/unlock
org 0x0800

lock:
  li a0, 0x400 #address of Lock
  li t1, 1 #value to write

retry:
  lr.w t0, (a0) #read Lock and make reservation
  bnez t0, retry #Lock occupied, retry

  sc.w t2, t1, (a0) #try to write 1
  bnez t2, retry #SC failed, retry

  ret

unlock:
  sw $0, 0x400($0) #release Lock
  ret

#CRC
crc32:
  lui $t1, 0x04C11
   ori $t1, $t1, 0x7B7
   addi $t1, $t1, 0x600
   or $t2, $0, $0
   ori $t3, $0, 32
 
l1:
  slt $t4, $t2, $t3
   beq $t4, $0, l2
 
  ori $t5, $0, 31
   srl $t4, $a2, $t5
   ori $t5, $0, 1
   sll $a2,$a2,$t5
   beq $t4, $0, l3
   xor $a2, $a2, $t1
 l3:
  addi $t2, $t2, 1
   j l1
l2:
  or $a0, $a2, $0
   jr $1
