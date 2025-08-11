;Name: Tanush Reddy Kolagatla
;Roll No: 220101101
;Question: 13a
;Date: 16/01/2025

section .data
    inputf db "Input number 1: ", 0
    inputs db "Input number 2: ", 0
    outputp db "Required HCF: ", 0
    newline_x db 10
    use_case db "Must be a positive number", 0

section .bss
    x resd 1           ; First number
    y resd 1           ; Second number
    spac resb 32       ; Buffer for reading input
    finale resb 32     ; Buffer for writing output
    error_case resd 32 ; For handling errors

section .text
    global _start

_start:
    ; First prompt and input
    xor eax, eax
    mov eax, 4
    xor ebx, ebx
    mov ebx, 1
    xor ecx, ecx
    mov ecx, inputf
    xor edx, edx
    mov edx, 16
    int 0x80
    call take_input
    mov [x], eax

    ; Second prompt and number
    xor eax, eax
    mov eax, 4
    xor ebx, ebx
    mov ebx, 1
    xor ecx, ecx
    mov ecx, inputs
    xor edx, edx
    mov edx, 16
    int 0x80
    call take_input
    mov [y], eax

    mov ebx, [y]
    mov eax, [x]


.hcf_calc:
    ; Check if b == 0, if 0 return a
    test ebx, ebx      
    jz .done           

    mov edx, 0         ; Clear edx for division
    div ebx            ; Divide a by b, remainder in edx
    mov eax, ebx       ; required switch of numbers
    mov ebx, edx       
    jmp .hcf_calc

.done:
    ;saving and printing
    push eax
    xor eax, eax
    mov eax, 4
    xor ebx, ebx
    mov ebx, 1
    xor ecx, ecx
    mov ecx, outputp
    xor edx, edx
    mov edx, 14
    int 0x80

    ; Print result
    pop eax
    call return_out

    ; Print newline
    mov eax, 4
    mov ebx, 1
    mov ecx, newline_x
    mov edx, 1
    int 0x80

    ; Exit
    mov eax, 1
    mov ebx, 0
    int 0x80

; Function to read integer from stdin
take_input:
    ; Read input
    mov eax, 3
    xor ebx, ebx
    mov ecx, spac
    mov edx, 32
    int 0x80

    ; Convert string to integer
    mov eax, 0       ; Clear result
    mov esi, spac    ; Point to input spac
    mov ecx, 0       ; Clear counter

.convert_loop:
    movzx edx, byte [esi + ecx]  ; Get current character
    cmp dl, 10                   ; Check for newline_x
    je .done
    cmp dl, '0'                  ; Check if below '0'
    jl .done
    cmp dl, '9'                  ; Check if above '9'
    jg .done

    ; Multiply current result by 10
    imul eax, 10

    ; Add new digit
    sub dl, '0'
    add eax, edx

    inc ecx
    jmp .convert_loop

.done:
    ret

; Function to print integer in eax
return_out:
    mov ecx, finale    ; Point to output spac
    add ecx, 31        ; Move to end of spac
    mov byte [ecx], 0  ; Null terminate string
    mov ebx, 10        ; Divisor

    ; Handle zero case
    test eax, eax
    jnz .convert_loop
    dec ecx
    mov byte [ecx], '0'
    jmp .print

.convert_loop:
    test eax, eax      ; Check if number is zero
    jz .print          ; If zero, we're done converting

    mov edx, 0       ; Clear edx for division
    div ebx            ; Divide by 10
    add dl, '0'        ; Convert remainder to ASCII
    dec ecx            ; Move spac pointer
    mov [ecx], dl      ; Store digit
    jmp .convert_loop

.print:
    ; Calculate length
    mov edx, finale
    add edx, 31
    sub edx, ecx
    
    ; Print the number
    mov eax, 4        ; sys_write
    mov ebx, 1        ; stdout
    push ecx          ; Save string pointer
    mov ecx, ecx      ; Point to start of string
    int 0x80
    pop ecx           ; Restore string pointer

    ret
