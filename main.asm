.def Digit_0 = R2
.def Digit_1 = R3
.def Digit_2 = R4
.def Digit_3 = R5

.equ Digits_P = PORTB
.equ Segments_P = PORTD

.macro LOAD_CONST
    ldi @1, low(@2)
    ldi @0, high(@2)
.endmacro

.macro SHOW_DIGIT
    out Segments_P, R16     ; R16 = 0 -> wygas segmenty (brak ghostingu)
    out Digits_P, @0        ; wybierz cyfre
    out Segments_P, @1      ; ustaw segmenty
    rcall DelayInMs
.endmacro

; Main 

;kierunki pinow
ldi R16, $1E
out DDRB, R16               ; PB1..PB4 jako wyjscia (wybor cyfr)
ldi R16, $7F
out DDRD, R16               ; PD0..PD6 jako wyjscia (segmenty)

; kody segmentow
ldi R16, $3F
mov R10, R16                ; "0"

ldi R16, $06
mov R11, R16                ; "1"

ldi R16, $5B
mov R12, R16                ; "2"

ldi R16, $4F
mov R13, R16                ; "3"

; Maski cyfr
ldi R16, $02
mov Digit_0, R16            ; PB1
ldi R16, $04
mov Digit_1, R16            ; PB2
ldi R16, $08
mov Digit_2, R16            ; PB3
ldi R16, $10
mov Digit_3, R16            ; PB4

clr R16                     ; R16 = 0 uzywane w SHOW_DIGIT

Main_loop:
    SHOW_DIGIT Digit_0, R10
    SHOW_DIGIT Digit_1, R11
    SHOW_DIGIT Digit_2, R12
    SHOW_DIGIT Digit_3, R13
    rjmp Main_loop

;  Funkcje 

DelayInMs:
    push R27
    push R26
    push R24
    push R25

    LOAD_CONST R27, R26, 5  ; 2 ms na cyfre -> cykl 8 ms (125 Hz), brak migotania, dla zegara 8 MHz

Sleep_loop:
    LOAD_CONST R25, R24, $063F
    rcall DelayOneMs
    nop
    sbiw R27:R26, 1
    brne Sleep_loop

    pop R25
    pop R24
    pop R26
    pop R27
    ret

DelayOneMs:
    push R24
    push R25

Delay_loop:
    nop
    sbiw R25:R24, 1
    brne Delay_loop

    pop R25
    pop R24
    ret