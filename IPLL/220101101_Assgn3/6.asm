section .data
    prompt_timestep db "Enter value of timestep: ", 0
    prompt_processes db "Number of processes: ", 0
    prompt_time db "Enter amount of time required to complete process %d : ", 0
    prompt_order db "Order of processes: ", 0
    format_input db "%d", 0
    format_output db "p%d ", 0    
    newline db 10, 0    
    error_timestep db "Error: Timestep cannot be 0.", 10, 0

section .bss
    timestep resd 1     
    num_processes resd 1 
    processes resq 100   
    current_process resd 1 

section .text
    extern printf
    extern scanf
    global main

main:
    push rbp
    mov rbp, rsp

    mov rdi, prompt_timestep
    xor rax, rax
    call printf

    mov rdi, format_input
    mov rsi, timestep
    xor rax, rax
    call scanf

    mov eax, [timestep]
    test eax, eax
    jnz valid_timestep

    mov rdi, error_timestep
    xor rax, rax
    call printf
    mov eax, 60          
    xor edi, edi         
    syscall              

valid_timestep:
    mov rdi, prompt_processes
    xor rax, rax
    call printf

    mov rdi, format_input
    mov rsi, num_processes
    xor rax, rax
    call scanf

    xor r12, r12        
input_loop:
    mov eax, r12d
    cmp eax, [num_processes]    
    jge input_done

    mov rdi, prompt_time
    mov esi, r12d      
    inc esi             
    xor rax, rax
    call printf

    mov rdi, format_input
    lea rsi, [processes + r12 * 4]
    xor rax, rax
    call scanf

    inc r12
    jmp input_loop

input_done:
    mov rdi, prompt_order
    xor rax, rax
    call printf

    mov dword [current_process], 0

process_loop:
    mov ecx, [num_processes]    
    mov rcx, 0          
    mov ecx, [num_processes]    
    xor rax, rax        
    xor r12, r12        

sum_loop:
    cmp r12, rcx
    jge sum_done
    add eax, [processes + r12 * 4]
    inc r12
    jmp sum_loop

sum_done:
    test eax, eax
    jz process_done     

    mov r12d, [current_process]
    mov eax, [processes + r12 * 4]
    test eax, eax
    jle next_process

    mov rdi, format_output
    mov esi, r12d       
    inc esi             
    xor rax, rax
    call printf

    mov eax, [processes + r12 * 4]
    mov ecx, [timestep]
    cmp eax, ecx
    jl zero_process     

    sub eax, ecx
    mov [processes + r12 * 4], eax
    jmp next_process

zero_process:
    mov dword [processes + r12 * 4], 0

next_process:
    mov eax, [current_process]
    inc eax
    xor edx, edx
    div dword [num_processes]
    mov [current_process], edx
    jmp process_loop

process_done:
    mov rdi, newline
    xor rax, rax
    call printf

    mov rsp, rbp
    pop rbp
    xor eax, eax
    ret

