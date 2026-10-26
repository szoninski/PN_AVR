.equ Digits_P = PORTB
.equ Segments_P = PORTD

.macro LOAD_CONST
    ldi @1, low(@2)
    ldi @0, high(@2)
.endmacro

//.macro DELAY_MS
//    LOAD_CONST R17,R16, @0 30 zadanie juz nie sa potrzebne load na 17 i 16 bo przechodzi na 27 i 26 
//    rcall  DelayInMs
//.endmacro

.macro SHOW_DIGIT
	out Digits_P, @0
	out Segments_P, @1
	rcall DelayInMs
.endmacro

; Main

//ldi R16, $1E
//mov R0, R16 ; DDRB
//ldi R16, $7F
//mov R2, R16 ; DDRD
//ldi R16, $3F											wyswietlanie do 33 zadania ( 4 zera )
//mov R3, R16; PORTD for 0
//ldi R16, $2
//mov R4, R16
//ldi R19, $20

ldi R16, $1E
mov R0, R16 ; DDRB
ldi R16, $7F
mov R2, R16 ; DDRD
ldi R16, $3F
mov R3, R16; PORTD for 0

ldi R16, $2
mov R4, R16
ldi R19, $20
ldi R16, $6
mov R5, R16 ;PORTD FOR 1
ldi R16, $5B
mov R6, R16; PORTD for 2
ldi R16, $4F
mov R7, R16; PORTD for 3

out DDRB, R0
out DDRD, R2



Main_loop:
    SHOW_DIGIT R4, R3
    LSL R4

    SHOW_DIGIT R4, R5
    LSL R4

    SHOW_DIGIT R4, R6
    LSL R4

    SHOW_DIGIT R4, R7
    LSL R4

    ldi R20, $2
    mov R4, R20


rjmp Main_loop

nop

; Function
DelayInMs:
        push R27
        push R26
        push R24
        push R25
			
		LOAD_CONST R27,R26, 1000 ; DELAY 1000 MS zmiana 1000 na 20 bo wtedy wyswietlacz ma 50 hz odswiezania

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