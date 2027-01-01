CC = riscv64-unknown-elf-gcc
WHISPER = whisper

all: bf16-fma.elf

bf16-fma.elf: bf16-fma.S link.ld
	$(CC) -march=rv64gcv -mabi=lp64d -nostdlib -Wl,-n -T link.ld -o $@ $<

# Must exit with 0.
run: all
	$(WHISPER) --isa rv64gcv_zfbfmin_zvfbfmin_zvfbfa --tohostsym tohost --maxinst 200 bf16-fma.elf

clean:
	rm -f *.elf
