section .data

complex1:
    complex1_name db 'a'
    complex1_pad  db 7 dup(0)  
    complex1_real dq 1.0
    complex1_img  dq 2.5

complex2:
    complex2_name db 'b'
    complex2_pad  db 7 dup(0)  
    complex2_real dq 3.5
    complex2_img  dq 4.0

polar_complx:
    polar_complx_name db 'c'
    polar_complx_pad db 7 dup(0)
    polar_complx_mag dq 10.0
    polar_complx_ang dq 0.0001

fmt db "%s => %f %f", 10, 0     ;
label_polar2rect db "Testing polars to rectangular",0
label_exp db "Testing exp",0
label_sin db "Testing sin",0
label_cos db "Testing cos",0

;;;;;;;;;;;;;
six dq 6.0
two dq 2.0
one dq 1.0
temp dq 0.0
temp_padding dq 0.0
temp2 dq 120.0
temp3 dq 5040.0
temp4 dq 24.0
temp5 dq 720.0
;;;; Fill other constants needed 
;;;;;;;;;;;;;

temp_cmplx:
    temp_name db 'r'
    temp_pad  db 7 dup(0)
    temp_real dq 0.0
    temp_img  dq 0.0

section .text
    default rel
    extern print_cmplx,print_float
    global main

main:
    push rbp
    
    ; --- Test: Polar to Rectangular ---
    lea rdi, [polar_complx]         ; pointer to input polar struct
    lea rsi, [temp_cmplx]     ; pointer to output rect struct
    
    call polars_to_rect

    lea rdi, [label_polar2rect]
    lea rsi, [temp_cmplx]
    call print_cmplx          ; should show converted rectangular form

    ; --- Test: exp ---
    movups xmm0, [two]
    mov rdi, 0x6

    call exp

    movups [temp],xmm0 
    lea rdi, [label_exp]
    lea rsi , [temp]
    call print_float

    ; --- Test: sin ---
    movups xmm0, [two]

    call sin

    movups [temp],xmm0 
    lea rdi, [label_sin]
    lea rsi , [temp]
    call print_float

    ; --- Test: cos ---
    movups xmm0, [two]
    call cos

    movups [temp],xmm0 
    lea rdi, [label_cos]
    lea rsi , [temp]
    call print_float

    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall




;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; FILL FUNCTIONS BELOW ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
polars_to_rect:
;-------------------------------------------------
    push rbp

    movq xmm1, qword[rdi+8] ;r
    movq xmm5, qword[rdi + 8]
    movq xmm2, qword[rdi+16] 
    movq xmm4, qword[rdi+16];angle
    
    movsd xmm0, xmm4
    call cos
    mulsd xmm5, xmm0
    movq qword[rsi+8], xmm5
    
    movsd xmm0, xmm4
    call sin
    mulsd xmm5, xmm0
    movq qword[rsi+16], xmm5

    pop rbp
    ret


exp:
    push rbp
    push rbx

    movsd xmm1, xmm0      
    movsd xmm0, [one]     
    mov rbx, rdi        
exp_loop:
    cmp rbx, 0
    je .exit
    mulsd xmm0, xmm1     
    sub rbx, 1
    jmp exp_loop
.exit:

    pop rbx
    pop rbp 
    ret
;-------------------------------------------------
sin:
    push rbp
    push rdi 

    movsd xmm1, xmm0
    movsd xmm2, xmm0
    mov rdi, 3
    call exp
    divsd xmm0, [six]
    subsd xmm2, xmm0
    movsd xmm0, xmm1
    mov rdi, 5
    call exp

    divsd xmm0, [temp2]
    movsd xmm3, xmm0
    
    movsd xmm0, xmm1
    mov rdi, 7
    call exp

    divsd xmm0, [temp3]
    addsd xmm2, xmm3
    subsd xmm2, xmm0
    movsd xmm0, xmm2

    pop rdi
    pop rbp
    ret
    
cos:
;-------------------------------------------------
    push rbp
    push rdi
    

    movsd xmm1, xmm0
    movsd xmm2, [one]
    mov rdi, 2
    call exp
    divsd xmm0, [two]
    subsd xmm2, xmm0
    movsd xmm0, xmm1
    mov rdi, 4
    call exp

    divsd xmm0, [temp4]
    movsd xmm3, xmm0
    
    movsd xmm0, xmm1
    mov rdi, 6
    call exp

    divsd xmm0, [temp5]
    addsd xmm2, xmm3
    subsd xmm2, xmm0
    movsd xmm0, xmm2

    pop rdi
    pop rbp
    ret

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CODE ENDS HERE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
