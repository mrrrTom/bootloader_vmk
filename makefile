run_build: boot1.s boot2.s build_first build_second create_img
	sudo qemu-system-x86_64 -fda disk.img

build_first: boot1.s
	as boot1.s -o boot1.o
	ld -Ttext 0x7c00 --oformat=binary boot1.o -o boot1.bin

build_second: boot2.s
	as boot2.s -o boot2.o
	ld -Ttext 0x7c00 --oformat=binary boot2.o -o boot2.bin
	#	ld --dynamic-linker=/lib64/ld-linux-x86-64.so.2 boot2.o -lc -o boot2.bin

create_img: boot1.bin boot2.bin
	sudo dd if=/dev/zero of=disk.img bs=1M count=1024
	sudo parted --script disk.img mklabel msdos
	sudo parted disk.img mkpart primary fat32 0% 100%
	sudo losetup --offset 1048576 --sizelimit 1072693248 --show --find disk.img
	sudo mkfs -t vfat /dev/loop0
	sudo mkdir -p /mnt/img1
	sudo mount /dev/loop0 /mnt/img1/
	sudo dd if=boot1.bin of=disk.img bs=446 count=1 conv=notrunc
	sudo cp boot2.bin /mnt/img1/boot2.bin

	sudo umount /mnt/img1
	sudo losetup -d /dev/loop0
	sudo rm -r /mnt/img1
#sudo fdisk disk.img p
clear:
	rm -f *.o *.bin *.img fat.fs a.out
