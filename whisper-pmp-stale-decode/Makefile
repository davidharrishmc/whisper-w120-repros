CC = riscv64-unknown-elf-gcc
WHISPER = whisper

all: pmp-stale.elf mseccfg-stale.elf

%.elf: %.S link.ld
	$(CC) -march=rv64ic_zicsr_zifencei -mabi=lp64 -nostdlib -Wl,-n -T link.ld -o $@ $<

# Both must exit with 0.
run: all
	$(WHISPER) --isa rv64ic_zicsr_zifencei pmp-stale.elf; r=$$?; \
	$(WHISPER) --isa rv64ic_zicsr_zifencei_smepmp mseccfg-stale.elf && exit $$r

clean:
	rm -f *.elf
