# Whisper: code that has run before still runs after PMP takes away its execute permission

`make run WHISPER=<whisper>` runs two M-mode programs and fails if either does. Each calls a function,
removes its execute permission, and calls it again. The second call must raise an instruction access fault.

- `pmp-stale.S`: a locked read-only PMP entry covers the function, followed by FENCE.I.
- `mseccfg-stale.S`: `mseccfg.MML` is set, and the function is in an unlocked entry.

Whisper 941ffffa runs the function again in both and stores 5 to tohost (1 is a pass, 7 is another trap).
Both pass with `WHISPER="<whisper> --notriggers --maxinst 500"`, which selects another run loop.

Spike: `spike --isa=rv64ic_zicsr_zifencei_zicntr_smepmp --priv=m <elf>` exits with 0.
