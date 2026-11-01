.cseg         
.org 0    rjmp _main
; segment pami?ci kodu programu  
; skok po resecie (do programu g?ównego) 
.org OC1Aaddr  rjmp _timer_isr ; skok do obs?ugi przerwania timera 

_timer_isr:    
; procedura obs?ugi przerwania timera 
    inc R0  
    reti    
; jaki? kod 
; powrót z procedury obs?ugi przerwania (reti zamiast ret)  

.def Segment_0 = R2
.def Segment_1 = R3
.def Segment_2 = R4
.def Segment_3 = R5

.def Digit_0 = R10
.def Digit_1 = R11
.def Digit_2 = R12
.def Digit_3 = R13

.def PulseEdgeCtrL=R0 //zadanie 44
.def PulseEdgeCtrH=R1 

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

.macro SET_DIGIT
    ldi R29, @0
    rcall Select_Segment
.endmacro

.macro Add_Number
    ldi R16, @0
    mov @1, R16
.endmacro

; Main

_main:

ldi R16, $1E
mov R0, R16 ; DDRB
ldi R16, $7F
mov R6, R16 ; DDRD

Add_Number 9, Digit_0
Add_Number 8, Digit_1
Add_Number 7, Digit_2
Add_Number 6, Digit_3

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

clr PulseEdgeCtrL
clr PulseEdgeCtrH

Main_loop:
    mov R16, PulseEdgeCtrL
    mov R17, PulseEdgeCtrH

    rcall NumberToDigits

    mov Digit_0, R16
    mov Digit_1, R17
    mov Digit_2, R18
    mov Digit_3, R19

    SET_DIGIT 0
    SET_DIGIT 1
    SET_DIGIT 2
    SET_DIGIT 3

    ldi R16, 1
    add PulseEdgeCtrL, R16

    clr R16

    adc PulseEdgeCtrH, R16

    mov R16, PulseEdgeCtrL
    mov R17, PulseEdgeCtrH

    LOAD_CONST R19, R18, 10000
    rcall Divide

    mov PulseEdgeCtrL, R16
    mov PulseEdgeCtrH, R17

    clr R16
    clr R17
    clr R18
    clr R19

rjmp Main_loop

nop

; Function
DelayInMs:
    push R27
    push R26
    push R24
    push R25

    LOAD_CONST R27,R26, 5 ; time in ms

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
    
Seg_code: .db 0x3F, 0x06, 0x5B, 0x4F, 0x66, 0x6D, 0x7D, 0x07, 0x7F, 0x67

Select_Segment:
    push R16
    ldi R16, 0

    cp R16, R29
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
        SHOW_DIGIT Segment_0, Digit_0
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

Divide:
    push R24
    push R25

    ;*** Divide *** 
    ; X/Y -> Quotient,Remainder 
    ; Input/Output: R16-19, Internal R24-25 
    ; inputs 
    .def XL=R16 ; divident   
    .def XH=R17  
    .def YL=R18 ; divisor 
    .def YH=R19  
    ; outputs 
    .def RL=R16 ; remainder  
    .def RH=R17  
    .def QL=R18 ; quotient 
    .def QH=R19  
    ; internal 
    .def QCtrL=R24 
    .def QCtrH=R25  

    ldi QCtrH, 0
    ldi QCtrL, 0

    cp XL, YL
    cpc XH, YH
    brlo End_Loop

    Loop:
        sub XL, YL
        sbc XH, YH 

        adiw QCtrH:QCtrL, 1

        cp XL, YL
        cpc XH, YH
        brsh Loop

    End_Loop:

    mov QL, QCtrL
    mov QH, QCtrH
    
    pop R25
    pop R24

    ret
 
NumberToDigits:
    push R22
    push R23
    push R24
    push R25

    ;*** NumberToDigits ***						//zadanie 43
    ;input : Number: R16-17 
    ;output: Digits: R16-19 
    ;internals: X_R,Y_R,Q_R,R_R - see _Divide 
    ;internals 
    .def Dig0=R22 ; Digits temps 
    .def Dig1=R23 ;  
    .def Dig2=R24 ;  
    .def Dig3=R25 ; 

    LOAD_CONST YH, YL, 1000

    rcall Divide

    mov Dig0, QL

    LOAD_CONST YH, YL, 100

    rcall Divide

    mov Dig1, QL

    LOAD_CONST YH, YL, 10

    rcall Divide

    mov Dig2, QL
    mov Dig3, RL

    mov R16, Dig0
    mov R17, Dig1
    mov R18, Dig2
    mov R19, Dig3

    pop R25
    pop R24
    pop R23
    pop R22

    ret