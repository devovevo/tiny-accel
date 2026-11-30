GCC=riscv64-unknown-elf-gcc

%.elf: %.c
	$(GCC) -march=rv32i -mabi=ilp32 -ffreestanding -nostdlib -ffixed-x8 -ffixed-x9 -ffixed-x10 -ffixed-x11 -ffixed-x12 -ffixed-x13 -ffixed-x14 -ffixed-x15 -ffixed-x16 -ffixed-x17 -ffixed-x18 -ffixed-x19 -ffixed-20 -ffixed-x21 -ffixed-x22 -ffixed-x23 -ffixed-x24 -ffixed-x25 -ffixed-x26 -ffixed-x27 -ffixed-x28 -ffixed-x29 -ffixed-x30 -ffixed-x31 -T link.ld -o $@ start.s $<

clean:
	rm -rf *.elf
