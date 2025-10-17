.model small

.stack 100h

.data
    mes_input_1 db "Input First Number: $"
    mes_input_2 db "Input Second Number: $"  
    mes_Add db "Add: $"
    mes_sub db "Sub: $"
    mes_mul db "Mul: $"
    mes_div db "Div: $"
    mes_over db " Overflow! $"
    
    mes_error_offset dw ?
    mes_error_digit db "Input is not a Number!$"
    mes_error_overflow db "Input greater than 16 bit!$"
    new_line db 0Dh,0Ah,'$'
    
    ten dw 10
    max_pos_str db "32767"
    max_neg_str db "32768" 
    
    number_str_buff db 7
    number_str_length db ?
    number_str 7 dup('0') 
    
    first_num dw ?
    second_num dw ? 
    output_num_str db 6 dup('0')
    output_num_str_length db ?
    
.code

start:
    mov ax,@data
    mov ds,ax
    mov es,ax 
    
    ; First Number
    mov ah,09h
    lea dx,mes_input_1
    int 21h
             
    mov ah,0Ah
    lea dx, number_str_buff
    int 21h  
    
    mov ah,09h
    lea dx,new_line
    int 21h 
    
    call check_num 
    
    call atoi
    
    mov first_num, bx
    
    ;Second Number
    mov ah,09h
    lea dx,mes_input_2
    int 21h
             
    mov ah,0Ah
    lea dx, number_str_buff
    int 21h  
    
    mov ah,09h
    lea dx,new_line
    int 21h 
    
    call check_num 
    
    call atoi
    
    mov second_num, bx 
    
    ; Add
    mov ax,0900h
    lea dx, mes_add
    int 21h   
    
    mov ax, first_num
    mov bx, second_num 
    add ax, bx
    xchg ax, bx
    call print_overflow
    call itoa
    call print_num
    
    ;Sub
    mov ax,0900h  
    lea dx, new_line
    int 21h
    lea dx, mes_sub
    int 21h   
    
    mov ax, first_num
    mov bx, second_num 
    sub ax, bx
    xchg ax, bx 
    call print_overflow
    call itoa
    call print_num
    
    ; Mul
    mov ax,0900h  
    lea dx, new_line
    int 21h
    lea dx, mes_mul
    int 21h   
    
    mov ax, first_num
    mov bx, second_num 
    xor dx, dx
    imul bx
    xchg ax, bx
    call print_overflow
    call itoa
    call print_num
    
    ; Div
    mov ax,0900h  
    lea dx, new_line
    int 21h
    lea dx, mes_div
    int 21h   
    
    mov ax, first_num
    mov bx, second_num 
    xor dx, dx
    idiv bx   
    call print_overflow
    xchg ax, bx
    call itoa
    call print_num
          
    
    mov ax,4C00h
    int 21h 

atoi:
    xor bx,bx
    xor ax,ax 
    
    std  
    
    lea si, number_str 
    mov al, number_str_length   
    dec ax
    add si, ax 
    xor al, al 
    
    mov cx, 1 
    atoi_loop:    
        lodsb
    
        cmp al,'-' 
        jne atoi_number
        neg bx
        ret
    
        atoi_number:

        sub al,'0'
        mul cx
        add bx, ax
        mov ax, cx
        mul ten
        mov cx, ax
        xor ax,ax
        cmp si, offset number_str
        jae  atoi_loop  
    
ret
 
 
itoa:
    mov cx, 6
    lea di,output_num_str 
    clear_loop:
        mov [di],0
        inc di
        loop clear_loop
    mov output_num_str_length, 0
    cmp bx, 0
    jge itoa_positive
    mov output_num_str,'-'
    neg bx
    
    itoa_positive: 
    mov cx, ten 
    mov ax, bx 
    xor dx, dx
    std
    lea di, output_num_str
    add di, 5
       
    itoa_loop:
        xor dx,dx
        div cx
        xchg dx,ax
        add ax, '0'
        stosb  
        xchg dx,ax 
        inc output_num_str_length
        cmp ax, 0 
        jg itoa_loop 
        
ret 
    
check_num: 
    cld   
    xor bx,bx    
    lea si, number_str 
    xor ch,ch
    mov cl, number_str_length   
     
    lodsb
    lea si, number_str   
    cmp al, '-'
    jne positive  
    inc si
    dec cl
    mov bl, 1
    jmp check_digits_loop  
    
    positive:
    cmp number_str_length, 6
    jge overflow_error
          
           
    check_digits_loop:
        lodsb
        cmp al, '0'
        jb digits_error
        cmp al, '9'
        ja digits_error
        loop check_digits_loop 
        
    
    mov cx, 5    
    mov bh, number_str_length
    sub bh, bl
    cmp bh, 5
    jl check_num_end  
        
    lea si, number_str 
    lea di, max_pos_str
    
    cmp bl, 1
    jne check_overflow_loop  
    lea di,max_neg_str 
    inc si
    
    
    check_overflow_loop:
        cmpsb
        ja overflow_error
        jne check_num_end
        loop check_overflow_loop
     
    check_num_end:    
    ret
    
        
    digits_error: 
    mov mes_error_offset,offset mes_error_digit
    pop ax 
    jmp error
    
    overflow_error:
    mov mes_error_offset, offset mes_error_overflow
    pop ax
    jmp error  
    
print_num: 
  cld
  xor dx, dx
  lea si, output_num_str
  xor ch,ch 
  mov cl, output_num_str_length
  
  lodsb
  mov dl, al 
  dec si
  cmp dl, '-'  
  jne pos_output
  mov ax, 0200h
  int 21h
  
  
  pos_output:
  add si, 6  
  xor bh,bh
  mov bl, output_num_str_length
  sub si, bx
  
  print_loop:
    lodsb
    mov dl, al
    mov ax, 0200h
    int 21h
    loop print_loop
    
  ret 
  
print_overflow: 
    jno no_overflow
    mov ax, 0900h
    lea dx, mes_over
    int 21h
    no_overflow:
    ret  
  
error: 
    mov ax, 0900h
    mov dx, mes_error_offset
    int 21h 
    lea dx, new_line
    int 21h
    jmp start       
end start    

