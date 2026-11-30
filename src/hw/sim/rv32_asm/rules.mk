AS=riscv64-unknown-elf-as

%.o: %.s
	$(AS) -march=rv32i -mabi=ilp32 -o $@ $<

clean:
	rm -rf *.o

