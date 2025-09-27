.intel_syntax noprefix
.code16
#.org 0x7c00 #instruction form gas - only .org, u cannot use org
# есть ощущение, что gcc игнорирует эту инструкцию.. 
# и точно она конфликтует с указанием -Ttext 0x7c00 - что-то не исполняемое получается

.text
.globl _start;
_start: #this is gas - you can not use boot, only _start!
	lea si,hello_str # ; point si register to hello label memory location
	mov ah,0x0e #; 0x0e means 'Write Character in TTY mode'
.loop:
    lodsb
    or al,al # ; is al == 0 ?
	jz halt  #; if (al == 0) jump to halt label
	int 0x10 #; runs BIOS interrupt 0x10 - Video Services
	jmp .loop
halt:
	cli #; clear interrupt flag
	hlt #; halt execution

hello_str:
		.asciz "Hello world!"

. = _start + 510
.word 0xaa55 #; magic bootloader magic - marks this 512 byte sector bootable! u cannot use dw
#.byte 0x55
#.byte 0xaa


#toDo https://blog.nexoscreator.tech/2024/10/how-to-create-simple-operating-system.html - copy c program
#toDo 2 read sometimes https://www.geeksforgeeks.org/operating-systems/guide-to-build-an-operating-system-from-scratch/
#toDo 3 - fat file create with code
#toDo 4 - write used fat sectors to some specific fat disk
#toDo 5 - creat floppy with created fat
#toDo 6 - boot1 write loader of boot2
#toDo 7 - boot2 load from fat sector info about fat location of os
#toDo 8 - boot2 load c os from fat with loaded secret
#toDo 9 - give control to c os 
#toDo 10 - ?? may be A20 need, may be need Protected Mode
