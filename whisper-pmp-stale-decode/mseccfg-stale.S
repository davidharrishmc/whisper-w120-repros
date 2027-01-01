# mseccfg.MML takes M-mode execute permission from an unlocked entry.  The code that set it runs under a locked RX entry.
.globl _start
_start: la t0, trap; csrw mtvec, t0; li s0, 7
  la t0, _start; srli t0, t0, 2; ori t0, t0, 0x1ff; csrw pmpaddr0, t0      # entry 0: this page, locked RX
  la t0, data; srli t0, t0, 2; ori t0, t0, 0x1ff; csrw pmpaddr1, t0         # entry 1: tohost page, locked RW
  la t0, func; srli t0, t0, 2; ori t0, t0, 0x1ff; csrw pmpaddr2, t0         # entry 2: func, unlocked RWX
  li t0, 0x1f9b9d; csrw pmpcfg0, t0
  jal ra, func
  csrwi 0x747, 1
  csrr a3, 0x747
  li s0, 1
  jal ra, func
  li a0, 5
  j done
.balign 4
trap: li a0, 7; csrr a1, mcause; li a2, 1; bne a1, a2, done; mv a0, s0
done: la t0, tohost; sd a0, 0(t0)
1: j 1b
.balign 4096
func: ret
.balign 4096
.section .tohost, "aw", @progbits
data:
.balign 64
.globl tohost
tohost: .dword 0
.size tohost, 8
.balign 64
.globl fromhost
fromhost: .dword 0
.size fromhost, 8
