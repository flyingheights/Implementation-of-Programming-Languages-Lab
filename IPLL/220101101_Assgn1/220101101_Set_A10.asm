section .data
    input_prompt_1 db "Input the 1st string : ", 0
    input_prompt_2 db "Input the 2nd string : ", 0
    indicate_non_existent db "-1", 0
    newline_x db 0xA, 0
    finale db "Index: ", 0

section .bss
    str1 resb 128
    str2 resb 128
    index resb 4

section .text
    global _start

_start:
    mov eax, 4
    mov ebx, 1
    mov ecx, input_prompt_1
    mov edx, 23
    int 0x80

    mov eax, 3
    mov ebx, 0
    mov ecx, str1
    mov edx, 128
    int 0x80

    call strip_newline_x
    mov esi, str1

    mov eax, 4
    mov ebx, 1
    mov ecx, input_prompt_2
    mov edx, 24
    int 0x80

    mov eax, 3
    mov ebx, 0
    mov ecx, str2
    mov edx, 128
    int 0x80

    call strip_newline_x
    mov edi, str2

    call find_substring

    cmp eax, -1
    je not_found

    mov [index], eax
    add eax, '0'
    mov [index], al

    mov eax, 4
    mov ebx, 1
    mov ecx, finale
    mov edx, 7
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, index
    mov edx, 1
    int 0x80
    
    mov eax, 4
    mov ebx, 1
    mov ecx, newline_x
    mov edx, 1
    int 0x80

    jmp exit

not_found:
    mov eax, 4
    mov ebx, 1
    mov ecx, indicate_non_existent
    mov edx, 2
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

strip_newline_x:
    mov ecx, ecx
    xor eax, eax
strip_loop:
    mov al, byte [ecx]
    cmp al, 0xA
    je strip_done
    cmp al, 0
    je strip_done
    inc ecx
    jmp strip_loop

strip_done:
    mov byte [ecx], 0
    ret

find_substring:
    xor ecx, ecx
find_outer_loop:
    mov al, byte [esi]
    cmp al, 0
    je substring_not_found

    push esi
    push edi

    call compare_strings

    pop edi
    pop esi

    cmp eax, 0
    je substring_found

    inc esi
    inc ecx
    jmp find_outer_loop

substring_not_found:
    mov eax, -1
    ret

substring_found:
    mov eax, ecx
    ret

compare_strings:
    xor eax, eax
compare_loop:
    mov al, byte [esi]
    mov bl, byte [edi]
    cmp bl, 0
    je compare_match

    cmp al, 0
    je compare_no_match

    cmp al, bl
    jne compare_no_match

    inc esi
    inc edi
    jmp compare_loop

compare_match:
    xor eax, eax
    ret

compare_no_match:
    mov eax, -1
    ret

