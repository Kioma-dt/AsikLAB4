.model small

.stack 100h

.data
    mes_input_1 db "Input First Number: $"
    mes_input_2 db "Input Second Number: $"
    new_line db 0Dh,0Ah,'$'
    ten dw 10
    max_pos_str db "32767"
    max_neg_str db "32768" 
    
    number_str_buff db 7
    number_str_length db ?
    number_str 7 dup('0') 
    
    first_num dw ?
    second_num dw ? 
    output_num_str db 6 dup('0'),'$'
    
.code

start:
    mov ax,@data
    mov ds,ax
    mov es,ax 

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
    
    call itoa          
    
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
        loop check_overflow_loop
     
    check_num_end:    
    ret
    
        
    digits_error:
    call error
    
    overflow_error:
    call error
  
error:    
end start    

