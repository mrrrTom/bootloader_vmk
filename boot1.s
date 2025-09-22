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
