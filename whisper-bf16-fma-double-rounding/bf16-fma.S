# vfmacc.vv with BF16 elements (Zvfbfa): 1.5 * 1.359375 + 2^-34, round to nearest even
# The exact sum is just above the midpoint of 0x4002 and 0x4003, so the result is 0x4003.
.section .text.init,"ax"
.globl _start
_start:
  li t0, 0x2200          # mstatus.FS, VS = Initial
  csrs mstatus, t0
  csrwi fcsr, 0
  li a0, 1
  li t1, 0x108           # altfmt = 1, SEW = 16, LMUL = 1
  vsetvl t2, a0, t1
  csrr s1, vtype
  li t3, 0x3fc0
  vmv.v.x v1, t3
  li t3, 0x3fae
  vmv.v.x v2, t3
  li t3, 0x2e80
  vmv.v.x v3, t3
  vfmacc.vv v3, v1, v2
  vmv.x.s s0, v3
  slli s0, s0, 48
  srli s0, s0, 48
  li t4, 0x4003
  li t5, 1
  beq s0, t4, 1f
  li t5, 3
1: la t6, tohost
  sd t5, 0(t6)
2: j 2b
.section .tohost,"aw",@progbits
.balign 64
.globl tohost
tohost: .dword 0
.size tohost, 8
.balign 64
.globl fromhost
fromhost: .dword 0
.size fromhost, 8
