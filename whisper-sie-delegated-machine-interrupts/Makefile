CC = riscv64-unknown-elf-gcc
WHISPER = whisper
RUN = $(WHISPER) --clint 0x2000000 --tohostsym tohost --maxinst 1000

all: sie-mlevel64.elf sie-mlevel32.elf

sie-mlevel64.elf: sie-mlevel.S
	$(CC) -march=rv64i_zicsr -mabi=lp64 -nostdlib -Wl,-n -Wl,-Ttext=0x80000000 -o $@ $<
sie-mlevel32.elf: sie-mlevel.S
	$(CC) -march=rv32i_zicsr -mabi=ilp32 -nostdlib -Wl,-n -Wl,-Ttext=0x80000000 -o $@ $<

# Both must exit with 0.
run: all
	$(RUN) --isa rv64isu_zicsr sie-mlevel64.elf; r=$$?; \
	$(RUN) --isa rv32isu_zicsr sie-mlevel32.elf && exit $$r

clean:
	rm -f *.elf
