.def Segment_0 = R2
.def Segment_1 = R3
.def Segment_2 = R4
.def Segment_3 = R5

.def Digit_0 = R10
.def Digit_1 = R11
.def Digit_2 = R12
.def Digit_3 = R13

.equ Segments_P = PORTB
.equ Digits_P = PORTD

.macro LOAD_CONST
    ldi @1, low(@2)
    ldi @0, high(@2)
.endmacro

.macro SHOW_DIGIT
    out Segments_P, @0
    mov R16, @1
    rcall DigitTo7segCode
    out Digits_P, R16
    rcall DelayInMs
.endmacro

.macro Add_Number  // zapisuje wartosc z rejestru 16 i zczytuje jej masek bitowa z hex na binarny i rozpoznaje liczbe, potem add number wysle wskazany argumenty do digit 
    ldi R16, @0
    mov @1, R16
.endmacro

; Main

ldi R16, $1E
mov R0, R16 ; DDRB
ldi R16, $7F
mov R6, R16 ; DDRD

Add_Number 0, Digit_0 // add number wskazuje liczbe digit wskazuje miejsce 
Add_Number 0, Digit_1
Add_Number 0, Digit_2
Add_Number 0, Digit_3

ldi R16, $2
mov Segment_0, R16
ldi R16, $4
mov Segment_1, R16
ldi R16, $8
mov Segment_2, R16
ldi R16, $10
mov Segment_3, R16
 
out DDRB, R0
out DDRD, R6

Main_loop:
    SHOW_DIGIT Segment_0, Digit_0

    SHOW_DIGIT Segment_1, Digit_1

    SHOW_DIGIT Segment_2, Digit_2

    SHOW_DIGIT Segment_3, Digit_3
 ldi R16, 10
    inc Digit_3
    cp Digit_3, R16
    brne Main_loop
    clr Digit_3

    inc Digit_2
    cp Digit_2, R16
    brne Main_loop
    clr Digit_2

    inc Digit_1
    cp Digit_1, R16
    brne Main_loop
    clr Digit_1

    inc Digit_0
    cp Digit_0, R16
    brne Main_loop
    clr Digit_0
rjmp Main_loop

nop

; Function
DelayInMs:
    push R27
    push R26
    push R24
    push R25

    LOAD_CONST R27,R26, 5 ; czas w ms

    Sleep_loop:

        LOAD_CONST R25,R24, $063F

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

DigitTo7segCode:
    push R17
    push R30
    push R31

    ldi R17, 0
    ldi R30, low(Seg_code<<1)
    ldi R31, high(Seg_code<<1)

    cp R16, R17
    brne Continue
    End:
        lpm R16, Z

        pop R31
        pop R30
        pop R17

        ret
    Continue:
        adiw R30:R31,1
        inc R17
        cp R16, R17
        breq End
        rjmp Continue
    
Seg_code: .db 0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x67 // po kolei zapisane w hexie maski bitowe cyfr 0-9 

Select_Segment:
    push R16
    ldi R16, 0

    cp R16, R29 // sprawdzanie czy wybrana cyfra jest na 0 miejscu jesli nie to kod wraca analogicznie do breq one breq two itd
    breq Zero
    inc R16
    cp R16, R29
    breq One
    inc R16
    cp R16, R29
    breq Two
    inc R16
    cp R16, R29
    breq Three

    pop R16
    ret

    Zero:
        pop R16
        SHOW_DIGIT Segment_0, Digit_0 // zapis wybranej liczby z maski do digit 0 
        ret
    One:
        pop R16
        SHOW_DIGIT Segment_1, Digit_1
        ret
    Two:
        pop R16
        SHOW_DIGIT Segment_2, Digit_2
        ret
    Three:
        pop R16
        SHOW_DIGIT Segment_3, Digit_3
        ret

