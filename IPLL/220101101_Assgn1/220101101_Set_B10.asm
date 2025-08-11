section .data
    input_n: db "Value of n (size of array) (<=12): ", 0
    input_k: db "Value of k (<=n): ", 0  
    scan_n: db "%d", 0
    input_number: db "Input float number %d: ", 0
    scan_float: db "%lf", 0           
    output_array: db "Elements after insertion sort: ", 0
    output_element: db "%.2lf ", 0     
    output_k: db "Required element number %d: %.2lf", 10, 0  
    newline: db 10, 0
    suffix_st: db "st", 0
    suffix_nd: db "nd", 0
    suffix_rd: db "rd", 0
    suffix_th: db "th", 0

section .bss
    n: resd 1
    k: resd 1        
    array: resq 12   

section .text
    extern printf
    extern scanf
    global main

main:
    push ebp
    mov ebp, esp
    sub esp, 8      

    push input_n
    call printf
    add esp, 4

    push n
    push scan_n
    call scanf
    add esp, 8

    mov eax, [n]
    cmp eax, 12
    jg .done        
    cmp eax, 0
    jle .done       

    push input_k
    call printf
    add esp, 4

    push k
    push scan_n
    call scanf
    add esp, 8

    mov eax, [k]
    cmp eax, 0
    jle .done           
    cmp eax, [n]
    jg .done           

    xor esi, esi
    inc esi      
    mov esi, 1            

.input_loop:
    cmp esi, [n]          
    jg .sort_prep         

    push esi              
    push input_number
    call printf
    add esp, 8

    lea eax, [array + (esi-1)*8]  
    push eax
    push scan_float
    call scanf
    add esp, 8

    inc esi               
    jmp .input_loop

.sort_prep:
    mov ecx, [n]                   
    dec ecx                        

.outer_loop:
    test ecx, ecx
    jz .print_prep                 
    
    xor esi, esi                   

.inner_loop:
    mov eax, [n]
    dec eax
    cmp esi, eax
    jge .outer_loop_continue

    fld qword [array + esi*8]        
    fld qword [array + esi*8 + 8]    
    fcomip st0, st1                  
    fstp st0                         
    jb .no_swap                      

    fld qword [array + esi*8]
    fld qword [array + esi*8 + 8]
    fstp qword [array + esi*8]
    fstp qword [array + esi*8 + 8]

.no_swap:
    inc esi
    jmp .inner_loop

.outer_loop_continue:
    dec ecx
    jmp .outer_loop

.print_prep:
    push output_array
    call printf
    add esp, 4

    xor esi, esi                   

.print_loop:
    cmp esi, [n]
    jge .output_k_element

    fld qword [array + esi*8]
    sub esp, 8
    fstp qword [esp]               
    push output_element
    call printf
    add esp, 12

    inc esi
    jmp .print_loop

.output_k_element:
    push newline
    call printf
    add esp, 4

    mov eax, [k]
    dec eax             
    fld qword [array + eax*8]  
    sub esp, 8
    fstp qword [esp]    
    push dword [k]      
    push output_k
    call printf
    add esp, 16

.done:
    mov esp, ebp
    pop ebp
    ret

