include rv32_c/rules.mk
include rv32_asm/rules.mk

LD=riscv64-unknown-elf-ld
OBJCOPY=riscv64-unknown-elf-objcopy

%.elf: %.o
	$(LD) -m elf32lriscv -Ttext=0x00000000 -o $@ $<

%.bin: %.elf
	$(OBJCOPY) -O binary -j .text $< $@

%.hex: %.bin
	./bin_to_hex.py $<
