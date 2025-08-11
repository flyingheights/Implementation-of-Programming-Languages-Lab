section .data
    input_prompt db "Input decimal number: ", 0
    buffer db 64 dup(0)
    newline_x db 0xA, 0
    indicate_true db "TRUE", 0
    indicate_false db "FALSE", 0

section .bss
    input resb 10
    number resd 1

section .text
    global _start

_start:
    mov eax, 4
    mov ebx, 1
    mov ecx, input_prompt
    mov edx, 22
    int 0x80

    mov eax, 3
    mov ebx, 0
    mov ecx, input
    mov edx, 10
    int 0x80

    mov esi, input
    xor eax, eax
    xor ebx, ebx

parse_input:
    movzx ecx, byte [esi]
    cmp ecx, 0xA
    je convert_done
    sub ecx, '0'
    imul eax, eax, 10
    add eax, ecx
    inc esi
    jmp parse_input

convert_done:
    mov [number], eax

    cmp eax, 0
    jne convert_binary
    mov byte [buffer], '0'
    mov byte [buffer + 1], 0

    mov eax, 4
    mov ebx, 1
    lea ecx, buffer
    mov edx, 1
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, newline_x
    mov edx, 1
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, indicate_true
    mov edx, 4
    int 0x80
    jmp exit

convert_binary:
    mov ebx, [number]
    lea ecx, buffer + 63
    xor edx, edx

convert_loop:
    test ebx, ebx
    jz reverse_binary
    shr ebx, 1
    adc dl, 0
    add dl, '0'
    mov [ecx], dl
    dec ecx
    xor dl, dl
    jmp convert_loop

reverse_binary:
    lea esi, [ecx + 1]
    lea edi, buffer
    mov ecx, buffer + 64
    sub ecx, esi
    mov edx, ecx

copy_binary:
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    loop copy_binary

    mov byte [edi], 0

    lea esi, buffer
    lea edi, [buffer + edx - 1]

palindrome_loop:
    cmp esi, edi
    jge print_result
    mov al, [esi]
    mov bl, [edi]
    cmp al, bl
    jne print_false
    inc esi
    dec edi
    jmp palindrome_loop

print_result:
    mov eax, 4
    mov ebx, 1
    lea ecx, buffer
    mov edx, edx
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, newline_x
    mov edx, 1
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, indicate_true
    mov edx, 4
    int 0x80
    
    mov eax, 4
    mov ebx, 1
    mov ecx, newline_x
    mov edx, 1
    int 0x80
    
    jmp exit

print_false:
    mov eax, 4
    mov ebx, 1
    lea ecx, buffer
    mov edx, edx
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, newline_x
    mov edx, 1
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, indicate_false
    mov edx, 5
    int 0x80
    
    mov eax, 4
    mov ebx, 1
    mov ecx, newline_x
    mov edx, 1
    int 0x80

exit:
    mov eax, 1
    xor ebx, ebx
    int 0x80

