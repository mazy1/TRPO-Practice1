format binary
use16
org 7C00h

SCREEN_WIDTH = 320
TEXT_BG      = 01h
TEXT_FG      = 0Eh
TRIANGLE_FG  = 0Bh

    db 0EAh
    dw boot_start, 0

boot_start:
    cli
    xor ax, ax
    mov ss, ax
    mov sp, 7C00h
    sti

    mov ax, 0013h                 ; VGA: 320 x 200, one byte per pixel
    int 10h
    xor ax, ax
    mov ds, ax
    mov ax, 0A000h
    mov es, ax
    cld

    mov di, 76 * SCREEN_WIDTH + 8
    mov dx, 48
    mov al, TEXT_BG
.panel_row:
    mov cx, 112
    rep stosb
    add di, SCREEN_WIDTH - 112
    dec dx
    jnz .panel_row

    mov si, line_1
    mov di, 84 * SCREEN_WIDTH + 16
    call draw_text
    mov si, line_2
    mov di, 96 * SCREEN_WIDTH + 16
    call draw_text
    mov si, line_3
    mov di, 108 * SCREEN_WIDTH + 16
    call draw_text

    ; Triangle apex (240, 54). The row grows by one pixel on each side every two scanlines.
    mov di, 54 * SCREEN_WIDTH + 240
    mov bx, 1
    mov dx, 92
    mov al, TRIANGLE_FG
.triangle_row:
    push di
    mov cx, bx
    rep stosb
    pop di
    add di, SCREEN_WIDTH
    test dl, 1
    jnz .next_row
    dec di
    add bx, 2
.next_row:
    dec dx
    jnz .triangle_row

.wait:
    hlt
    jmp .wait

; DS:SI = glyph indices terminated by FFh, ES:DI = text origin.
draw_text:
.next:
    lodsb
    cmp al, 0FFh
    je .done
    xor ah, ah
    shl ax, 3
    mov bx, glyphs
    add bx, ax
    push di
    mov dx, 8
.row:
    mov ah, [bx]
    inc bx
    mov cx, 8
.pixel:
    shl ah, 1
    jnc .blank
    mov byte [es:di], TEXT_FG
.blank:
    inc di
    loop .pixel
    add di, SCREEN_WIDTH - 8
    dec dx
    jnz .row
    pop di
    add di, 8
    jmp .next
.done:
    ret

; Glyph order: SPACE G A L K I N Z R O E V CH M T DASH 3 4 9 0 1.
; Strings: "ГАЛКИН НАЗАР", "ИГОРЕВИЧ", "НМТ-343901".
line_1 db 1,2,3,4,5,6,0,6,2,7,2,8,0FFh
line_2 db 5,1,9,8,10,11,5,12,0FFh
line_3 db 6,13,14,15,16,17,16,18,19,20,0FFh

glyphs:
    db 00h,00h,00h,00h,00h,00h,00h,00h ; space
    db 7Ch,40h,40h,40h,40h,40h,40h,00h ; G
    db 38h,44h,44h,7Ch,44h,44h,44h,00h ; A
    db 1Ch,24h,24h,24h,24h,24h,44h,00h ; L
    db 44h,48h,50h,60h,50h,48h,44h,00h ; K
    db 44h,44h,4Ch,54h,64h,44h,44h,00h ; I
    db 44h,44h,44h,7Ch,44h,44h,44h,00h ; N
    db 38h,44h,04h,18h,04h,44h,38h,00h ; Z
    db 78h,44h,44h,78h,40h,40h,40h,00h ; R
    db 38h,44h,44h,44h,44h,44h,38h,00h ; O
    db 7Ch,40h,40h,78h,40h,40h,7Ch,00h ; E
    db 78h,44h,44h,78h,44h,44h,78h,00h ; V
    db 44h,44h,44h,3Ch,04h,04h,04h,00h ; CH
    db 44h,6Ch,54h,54h,44h,44h,44h,00h ; M
    db 7Ch,10h,10h,10h,10h,10h,10h,00h ; T
    db 00h,00h,00h,7Ch,00h,00h,00h,00h ; dash
    db 38h,44h,04h,18h,04h,44h,38h,00h ; 3
    db 08h,18h,28h,48h,7Ch,08h,08h,00h ; 4
    db 38h,44h,44h,3Ch,04h,44h,38h,00h ; 9
    db 38h,44h,4Ch,54h,64h,44h,38h,00h ; 0
    db 10h,30h,10h,10h,10h,10h,38h,00h ; 1

times 510 - ($ - $$) db 0
dw 0AA55h