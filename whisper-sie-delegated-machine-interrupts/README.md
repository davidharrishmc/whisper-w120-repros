# Whisper: delegated machine-level interrupts cannot be masked with sie

`make run WHISPER=<whisper>` runs the test on RV64 and RV32 with Whisper's default CSR masks,
and fails if either run does. `sie-mlevel.S` lists the checks and their codes. Whisper
941ffffa stores 0xf (code 7, all three checks) to tohost on both; to see the value, use
`WHISPER="<whisper> --log"`.

For Sail, `--config-override sail-mlevel.json` makes these mideleg bits writable.
