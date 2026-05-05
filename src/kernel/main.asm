org 0x7C00
bits 16 
; //bios should work in 16 bits (directive)

%define ENDL 0x0D, 0x0A

start:
    jmp main
;Prints a string to the screen
;params: ds:si points to the string

puts:
    ; save registers we will modify
    push si
    push ax
    push bx

.loop:
    lodsb               ; loads next character in al
    or al, al           ; verify if next character is null?
    jz .done

    mov ah, 0x0E        ; call bios interrupt
    mov bh, 0           ; set page number to 0
    int 0x10

    jmp .loop

.done:
    pop bx
    pop ax
    pop si    
    ret
    

main:
    ; setup data segments
    mov ax, 0           ; can't set ds/es directly
    mov ds, ax
    mov es, ax
    
    ; setup stack
    mov ss, ax
    mov sp, 0x7C00      ; stack grows downwards from where we are loaded in memory

    ; print hello world message
    mov si, msg_hello
    call puts

    hlt

.halt:
    jmp .halt

msg_hello: db 'Hello world!', ENDL, 0

times 510-($-$$) db 0 
dw 0AA55h
; # 	/repeats whole code 510 times

; # //modern processors are backwards compatible, so they can run older programs on newer hardware
; # //our code is for X86 architecture CPU
; # //BIOS on startup: initializes hardware and starts booting up the OS
; # //How BIOS finds an OS
; # //Legacy Booting -> BIOS loads first sector of bootable device into memory(ar 0x7C00) and it checks for 0XAA55 signature which if found it starts executing code
; # //EFI Booting -> BIOS looks into special EFI Partitions, the OS must be in EFI Format
; # //directive -> a clue to assembler about how to work
; # //instruction-> gets converted to mmachine code
; # //db define byte, dw-define word