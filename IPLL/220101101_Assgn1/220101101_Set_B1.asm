segment .data
    vertex_input db "Number of vertices: ", 0
    adjacency_input db "Rows of adjacency matrix:", 10, 0
    indicate_connected db "CONNECTED", 10, 0
    indicate_disconnected db "NOT CONNECTED", 10, 0
    int_x db "%d", 0
    str_x db "%s", 0
    space_x db " ", 0
    newline_x db 10, 0

segment .bss
    n resd 1
    matrix resb 400
    visited resb 20
    dfs_stack resb 80
    stack_top resd 1

segment .text
    extern printf
    extern scanf
    global main

main:
    push ebp
    mov ebp, esp
    sub esp, 8

    push vertex_input
    call printf
    add esp, 4

    push n
    push int_x
    call scanf
    add esp, 8

    push adjacency_input
    call printf
    add esp, 4

    mov ecx, 0
read_matrix_row:
    cmp ecx, dword [n]
    jge read_done
    
    mov ebx, 0
read_matrix_col:
    cmp ebx, dword [n]
    jge read_next_row

    push ecx
    push ebx
    
    mov eax, ecx
    mul dword [n]
    add eax, ebx
    lea edi, [matrix + eax]
    
    push edi
    push int_x
    call scanf
    add esp, 8
    
    pop ebx
    pop ecx
    
    inc ebx
    jmp read_matrix_col

read_next_row:
    inc ecx
    jmp read_matrix_row

read_done:
    mov ecx, 0
    mov dword [stack_top], 0

init_visited:
    cmp ecx, dword [n]
    jge start_dfs
    mov byte [visited + ecx], 0
    inc ecx
    jmp init_visited

start_dfs:
    mov byte [visited], 1
    mov eax, 0
    call push_vertex

dfs_loop:
    cmp dword [stack_top], 0
    je check_connectivity
    
    call pop_vertex
    mov ebx, eax

    mov ecx, 0

check_neighbors:
    cmp ecx, dword [n]
    jge dfs_loop
    
    push ebx
    mov eax, ebx
    mul dword [n]
    add eax, ecx
    movzx eax, byte [matrix + eax]
    pop ebx
    
    cmp al, 1
    jne next_neighbor
    
    cmp byte [visited + ecx], 0
    jne next_neighbor
    
    mov byte [visited + ecx], 1
    push ebx
    mov eax, ebx
    call push_vertex
    mov eax, ecx
    call push_vertex
    pop ebx
    jmp dfs_loop
    
next_neighbor:
    inc ecx
    jmp check_neighbors

check_connectivity:
    mov ecx, 0
check_visited:
    cmp ecx, dword [n]
    jge is_connected
    
    cmp byte [visited + ecx], 0
    je not_connected
    
    inc ecx
    jmp check_visited

is_connected:
    push indicate_connected
    call printf
    add esp, 4
    jmp exit_program

not_connected:
    push indicate_disconnected
    call printf
    add esp, 4

exit_program:
    mov esp, ebp
    pop ebp
    xor eax, eax
    ret

push_vertex:
    mov ebx, dword [stack_top]
    mov [dfs_stack + ebx * 4], eax
    inc dword [stack_top]
    ret

pop_vertex:
    dec dword [stack_top]
    mov ebx, dword [stack_top]
    mov eax, [dfs_stack + ebx * 4]
    ret

