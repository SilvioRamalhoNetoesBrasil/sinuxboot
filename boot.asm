; ==============================================
; Sinux Basic Bootloader v1.0.26S2.2026.02.11
; Autor: Silvio
; ==============================================

org 0x7C00
bits 16

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    call limpar_tela
    call mostrar_tela

    call ler_senha
    call verificar_senha

    jmp $

; ===============================
; LIMPAR TELA
; ===============================
limpar_tela:
    mov ah, 0x00
    mov al, 0x03
    int 0x10
    ret

; ===============================
; MOSTRAR TELA INICIAL
; ===============================
mostrar_tela:
    mov si, msg_titulo
    call print_string
    mov si, msg_senha
    call print_string
    ret

; ===============================
; PRINT STRING
; ===============================
print_string:
.next:
    lodsb
    cmp al, 0
    je .done
    mov ah, 0x0E
    int 0x10
    jmp .next
.done:
    ret

; ===============================
; LER SENHA (10 caracteres)
; ===============================
ler_senha:
    mov di, buffer
    mov cx, 10

.ler:
    mov ah, 0x00
    int 0x16
    mov [di], al

    ; Mostrar *
    mov ah, 0x0E
    mov al, '*'
    int 0x10

    inc di
    loop .ler
    ret

; ===============================
; VERIFICAR SENHA
; ===============================
verificar_senha:
    mov si, senha_padrao
    mov di, buffer
    mov cx, 10

.comparar:
    mov al, [si]
    cmp al, [di]
    jne senha_errada
    inc si
    inc di
    loop .comparar

senha_correta:
    call limpar_tela
    mov si, msg_inicializar
    call print_string
    ret

senha_errada:
    mov si, msg_erro
    call print_string

    ; Espera tecla
    mov ah, 0
    int 0x16

    ; Reinicia
    int 0x19

; ===============================
; DADOS
; ===============================

msg_titulo db 13,10
           db "==============================================",13,10
           db "Sinux Basic Bootloader v1.0.26S2.2026.02.11",13,10
           db "==============================================",13,10,0

msg_senha db "senha: ",0

msg_inicializar db 13,10
                db "=============================================",13,10
                db "Sinux Basic Bootloader v1.0.26S2.2026.02.11",13,10
                db "=============================================",13,10
                db "inicializar:",13,10,0

msg_erro db 13,10
         db "Senha incorreta! Reiniciando...",13,10,0

senha_padrao db "0123456789"

buffer times 10 db 0

; ===============================
; PREENCHER ATÉ 512 BYTES
; ===============================

times 510-($-$$) db 0
dw 0xAA55

