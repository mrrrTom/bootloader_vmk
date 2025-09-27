void print_string(char* str) {
	unsigned short* video_memory = (unsigned short*) 0xb8000;
	while(*str != 0) {
		*video_memory = (*str | (15 << 8));
		str++;
		video_memory++;
	} 
}

void kernel_main() {
	print_string("Hello from kernel!");
}

