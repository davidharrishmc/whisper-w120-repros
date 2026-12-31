# An interrupt delegated with mideleg must be maskable with sie, machine-level interrupts
# (MSI 3, MTI 7, MEI 11) included. Exit code: 0 = pass, else the sum of
#   1: csrw sie, zero left a delegated machine-level bit of sie set
#   2: csrw sie could not set a delegated machine-level bit
#   4: S-mode took the delegated MSI although sie.MSIE had been written with 0
# A hart where these bits of mideleg are read-only zero passes: there is nothing to mask.
# The test expects a CLINT at 0x2000000 for check 4.
#define MBITS 0x888
#define MSI   0x8
#define MSIP  0x2000000

.globl _start
_start:
  li    s0, 0                   # exit code
  la    t0, 1f                  # skip the PMP setup if there is no PMP
  csrw  mtvec, t0
  li    t0, -1
  csrw  pmpaddr0, t0
  li    t0, 0x1f
  csrw  pmpcfg0, t0
.balign 4
1:
  la    t0, mtrap
  csrw  mtvec, t0
  la    t0, strap
  csrw  stvec, t0
  csrw  mstatus, zero

  li    s1, MBITS
  csrw  mideleg, s1
  csrr  t0, mideleg
  and   s1, s1, t0              # s1 = machine-level interrupts that can be delegated
  beqz  s1, exit

  csrw  mie, s1
  csrw  sie, zero
  csrr  t0, sie
  and   t0, t0, s1
  beqz  t0, 2f
  ori   s0, s0, 1
2:
  csrw  mie, zero
  csrw  sie, s1
  csrr  t0, sie
  and   t0, t0, s1
  beq   t0, s1, 3f
  ori   s0, s0, 2
3:
  andi  t0, s1, MSI
  beqz  t0, exit
  li    t0, MSI
  csrw  mie, t0
  csrw  sie, zero
  li    t1, MSIP
  li    t0, 1
  sw    t0, 0(t1)
4:
  csrr  t0, mip                 # wait until the interrupt is pending
  andi  t0, t0, MSI
  beqz  t0, 4b
  li    t0, 1 << 11             # MPP = S
  csrs  mstatus, t0
  csrsi mstatus, 2              # SIE = 1
  la    t0, smode
  csrw  mepc, t0
  mret
smode:
  nop
  nop
  nop
  ecall

.balign 4
strap:
  ori   s0, s0, 4
  ecall
.balign 4
mtrap:
exit:
  slli  t0, s0, 1
  ori   t0, t0, 1
  la    t1, tohost
  sw    t0, 0(t1)
  sw    zero, 4(t1)
5:
  j     5b

.data
.balign 64
.globl tohost
.type tohost, @object
.size tohost, 8
tohost: .dword 0
.globl fromhost
.type fromhost, @object
.size fromhost, 8
fromhost: .dword 0
