.intel_syntax noprefix
.code16

.text
.global _start;
_start: #this is gas - you can not use boot, only _start!
	lea si, hello_str # ; point si register to hello label memory location
	mov ah, 0x0e #; 0x0e means 'Write Character in TTY mode'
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
		.asciz "Boot2 hello!\n"

. = _start + 510
.word 0xaa55
