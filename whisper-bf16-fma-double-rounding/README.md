# Whisper: BF16 fused multiply-add rounds twice (Zvfbfa)

`make run WHISPER=<whisper>` computes 1.5 * 1.359375 + 2^-34 with `vfmacc.vv` on BF16 elements.
The exact sum is just above the midpoint of 0x4002 and 0x4003, so the result must be 0x4003.
Whisper 941ffffa gives 0x4002 and stores 3 to tohost (1 is a pass).

Spike: `spike --isa=rv64gcv_zfbfmin_zvfbfmin_zvfbfa bf16-fma.elf` exits with 0.
