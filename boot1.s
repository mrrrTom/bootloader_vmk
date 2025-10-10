.intel_syntax noprefix
.code16 # we need this, because we start proc in 16bit (real) mode

#.org 0x7c00 #instruction form gas - only .org, u cannot use org
# есть ощущение, что gcc игнорирует эту инструкцию.. 
# и точно она конфликтует с указанием -Ttext 0x7c00 - что-то не исполняемое
# получается

.text
.global _start;
_start: # you can not use 'boot', only '_start'
	mov [boot_drive], dl
	lea si, hello_str # point si register to hello label memory location
	call print_string

load_floppy_data:
	mov ah, 0x02 
	mov al, 2 # number of sectors to read
	mov ch, 0 # track/cylinder number
	mov dh, 0 # head number
	mov cl, 2 # 2048 - sector size 1024 sector number
	mov dl, [boot_drive] # drive number
	mov bx, 0x8000# [boot2_code] # memory adress to load data
	int 0x13 #; 13h bios utility
#	jc load_floppy_data # retry on error

print_loading_info:
	mov dh, ah # saving status
	mov dl, al # saving disk read count
	lea si, disk_data_str
	call print_string
	#i can do dirt - no os, no restrict for writting in text section
	lea si, status_str
	call print_string
	mov al, dh
	call print_hex_num
	lea si, sectors_read_str
	call print_string
	mov al, dl
	call print_hex_num

	jmp boot2_code

halt:
	#cli # clear interrupt flag
	hlt # halt execution

hello_str:
	.asciz "Great hello from 1`st stage bootloader\n"
disk_data_str:
	.asciz " Loading from floppy:\n"
status_str:
	.asciz "\nstatus: "
success_str:
	.asciz "\nsuccess: "
sectors_read_str:
	.asciz "\nsectors read: "
hex_str:
	.asciz "0x"
boot_drive:
	.byte 0
boot2_code:
	.8byte 0, 0, 0, 0, 0, 0
#-------------------------------------------------------------------------------
# print al 8bit number
print_hex_num:
	mov ch, al
	lea si, hex_str
	call print_string
	mov al, ch # as we print from al - we`ll get result there
	shr al, 4
	call print_al_hex_digit
	mov al, ch
	shl al, 4
	shr al, 4
	call print_al_hex_digit
	ret

#-------------------------------------------------------------------------------
# print 1 hex digit from al lowest 4 bit
print_al_hex_digit:
	cmp al, 9
	jg print_letter
	add al, 48 #use 'a'
	call print_ascii
	ret
print_letter:
# switch case
# can be done simplier - check, thath not greater than 15 and add 97
case_10:	
	cmp al, 10
	jne case_11
	mov al, 0x61
	call print_ascii
	ret
case_11:
	cmp al, 11
	jne case_12
	mov al, 0x62
	call print_ascii
	ret
case_12:
	cmp al, 12
	jne case_13
	mov al, 0x63
	call print_ascii
	ret
case_13:
	cmp al, 13
	jne case_14
	mov al, 0x64
	call print_ascii
	ret
case_14:
	cmp al, 14
	jne case_15
	mov al, 0x65
	call print_ascii
	ret
case_15:
	cmp al, 15
	jne case_default
	mov al, 0x66
	call print_ascii
	ret
case_default:
	mov al, 0x3f # unknown symbol
	call print_ascii
	ret

#-------------------------------------------------------------------------------
# print c-string from si
print_string:
loop_char:
    lodsb
    or al, al # is al == 0 ?
	jz finish  #; if (al == 0) we end at zero symb => reading finished
	call print_ascii
	jmp loop_char
finish:
	ret

#------------------------------------------------------------------------------
# print ascii symb al
print_ascii:
	mov ah, 0x0e # write character in TTY mode
	int 0x10 #; 10h BIOS utility call - interrupt 0x10 - Video Services
	ret
	
#-------------------------------------------------------------------------------
# we dont need to set last bytes - they are created when mbr is created with
#parted util

#. = _start + 510
#.word 0xaa55 #; magic bootloader magic - marks this 512 byte sector bootable!
# u cannot use dw - for gas another derectives
#.byte 0x55
#.byte 0xaa
