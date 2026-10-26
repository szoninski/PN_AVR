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

//.macro DELAY_MS
//    LOAD_CONST R17,R16, @0 30 zadanie juz nie sa potrzebne load na 17 i 16 bo przechodzi na 27 i 26 
//    rcall  DelayInMs
//.endmacro

.macro SHOW_DIGIT
	out Segments_P, R16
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
mov R10, R16; PORTD for 0
ldi R16, $6
mov R11, R16 ;PORTD FOR 1
ldi R16, $5B
mov R12, R16; PORTD for 2
ldi R16, $4F
mov R13, R16; PORTD for 3

ldi R16, $2
mov Digit_0, R16; Digit 0
ldi R16, $4
mov Digit_1, R16; Digit 1
ldi R16, $8
mov Digit_2, R16; Digit 2
ldi R16, $10
mov Digit_3, R16; Digit 3




out DDRB, R0
out DDRD, R6

clr R16

Main_loop:
    SHOW_DIGIT Digit_0, R10
    //LSL R4 funckja LSL nie jest juz potrzebna bo kazda petla ma wlasny rejestr z przygotowana maska dlatego rezgynujemy z LSL

    SHOW_DIGIT Digit_1, R11
  

    SHOW_DIGIT Digit_2, R12
 

    SHOW_DIGIT Digit_3, R13
 

   // ldi R20, $2 nie pracujemy juz na rejestrach masek wiec nie jest to potrzebne ( kazdy rejestr ma wlasna gotowa maske )
    //mov R4, R20


rjmp Main_loop

nop

; Function
DelayInMs:
        push R27
        push R26
        push R24
        push R25
			
		LOAD_CONST R27,R26, 5 ; DELAY 1000 MS zmiana 1000 na 20 bo wtedy wyswietlacz ma 50 hz odswiezania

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
	//jasnosc cyfr jest problemem