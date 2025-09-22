run_build: boot1.s
	as boot1.s -o boot1.o &&
	ld -Ttext 0x7c00 --oformat=binary boot1.o -o boot1.bin &&
	dd if=/dev/zero of=floppy.img bs=512 count=2880 &&
	dd if=boot1.bin of floppy.img &&
	qemu-system-x86_64 -fda floppy.img

clear:
	rm *.o *.bin *.img
