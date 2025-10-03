section .data
    shifted_disk db "Shifted disk "
    from_str db " from "
    to_str db " to "
    a_rod db 'A'
    b_rod db 'B'
    c_rod db 'C'
    newline db 10
    shifted_len equ 13
    from_len equ 6
    to_len equ 4
    buffer db 100 dup(0) ; Output buffer for result string

section .bss
    input_buf resb 20  ; Reserve 20 bytes for input
    num resq 1         ; 64-bit integer

section .text
    global printNum
    global hanoi
    global _start 
    global printFromAndTo

printNum:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print an arbitary number stored in rax
    push r10
    push rbx 

    mov r10, 63
    mov rbx, rax
.loop2:
    cmp rbx, 0
    jle .print
    mov rax, rbx
    xor rdx, rdx
    mov rcx, 10
    div rcx
    mov rbx, rax
    add dl, '0'
    mov [buffer + r10], dl
    dec r10
    jmp .loop2

.print:
    mov rax, 1
    mov rdi, 1
    mov rsi, buffer
    add rsi, r10
    add rsi, 1
    mov rdx, 63
    sub rdx , r10
    syscall
    pop rbx
    pop r10
    ret
    
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

printFromAndTo:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to print " from " *rax " to " *rdi
    push r8
    push r9

    mov r8, rax
    mov r9, rdi

    mov rax, 1
    mov rdi, 1
    mov rsi, from_str
    mov rdx, from_len
    syscall

    mov rax, 1
    mov rdi, 1
    lea rsi, [r8]
    mov rdx, 1
    syscall

    mov rax, 1
    mov rdi, 1
    mov rsi, to_str
    mov rdx, to_len
    syscall

    mov rax, 1
    mov rdi, 1
    lea rsi, [r9]
    mov rdx, 1
    syscall

    pop r9
    pop r8
    ret



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
hanoi:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; C code for function
;;;; void hanoi(int n, char from, char to, char aux) {
;;;;     if (n == 1) {
;;;;         printf("Shifted disk 1 from %c to %c\n", from, to);
;;;;         return;
;;;;     }
;;;;     hanoi(n - 1, from, aux, to);
;;;;     printf("Shifted disk %d from %c to %c\n", n, from, to);
;;;;     hanoi(n - 1, aux, to, from);
;;;; }
    push r12    
    push r13
    push r14
    push r15

    mov r12, rdi    
    mov r13, rsi    
    mov r14, rdx    
    mov r15, rcx    

    cmp rdi, 1
    je .print1

    mov rdi, r12
    dec rdi
    mov rsi, r13    
    mov rdx, r15    
    mov rcx, r14    
    call hanoi

    mov rax, 1
    mov rdi, 1
    mov rsi, shifted_disk
    mov rdx, shifted_len
    syscall 

    mov rax, r12    
    call printNum

    mov rax, r13    
    mov rdi, r14    
    call printFromAndTo

    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall

    mov rdi, r12
    dec rdi
    mov rsi, r15    
    mov rdx, r14    
    mov rcx, r13    
    call hanoi

    jmp .return

.print1:
    mov rax, 1
    mov rdi, 1
    mov rsi, shifted_disk
    mov rdx, shifted_len
    syscall 

    mov rax, 1
    call printNum

    mov rax, r13    ; from rod
    mov rdi, r14    ; to rod
    call printFromAndTo

    mov rax, 1
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall

.return:
    pop r15
    pop r14
    pop r13
    pop r12
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

_start:
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; Start of your code ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Write code to take in number as input, then call hanoi(num, 'A','B','C')
    mov rax, 0          ; sys_read
    mov rdi, 0          ; stdin
    mov rsi, input_buf
    mov rdx, 20
    syscall
    
    xor rax, rax
    mov rsi, input_buf

.convert1:
    movzx rcx, byte [rsi] ; load byte
    cmp rcx, 10           ; check for newline
    je .hanoi
    sub rcx, '0'          ; convert ASCII to digit
    imul rax, rax, 10
    add rax, rcx
    inc rsi
    jmp .convert1

.hanoi:
    mov rdi, rax
    mov rsi, a_rod
    mov rdx, b_rod
    mov rcx, c_rod
    call hanoi
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;  End of your code  ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall