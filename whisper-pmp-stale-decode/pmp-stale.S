# A function runs once.  A locked PMP entry then removes its execute permission.
# Calling it again must raise an instruction access fault (mcause 1).
# tohost: 1 = pass, 5 = the function ran again, 7 = another trap
.globl _start
_start:
  la   t0, trap
  csrw mtvec, t0
  li   s0, 7                # result of an unexpected trap
  li   t0, -1               # entry 1: everything, RWX
  csrw pmpaddr1, t0
  li   t0, 0x1f00
  csrw pmpcfg0, t0
#ifndef CONTROL             /* control: the function has not run before */
  jal  ra, func
#endif
  la   t0, func             # entry 0: 4 KiB NAPOT at func, locked, R only
  srli t0, t0, 2
  ori  t0, t0, 0x1ff
  csrw pmpaddr0, t0
  li   t0, 0x1f99
  csrw pmpcfg0, t0
  fence.i
  li   s0, 1
  jal  ra, func             # must fault
  li   a0, 5
  j    done
.balign 4
trap:
  li   a0, 7
  csrr a1, mcause
  li   a2, 1
  bne  a1, a2, done
  mv   a0, s0
done:
  la   t0, tohost
  sd   a0, 0(t0)
1: j   1b
.balign 4096
func: ret
.balign 4096
.section .tohost, "aw", @progbits
.balign 64
.globl tohost
tohost: .dword 0
.size tohost, 8
.balign 64
.globl fromhost
fromhost: .dword 0
.size fromhost, 8
