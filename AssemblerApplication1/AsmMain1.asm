.macro LOAD_CONST
    ldi @1, low(@2)
    ldi @0, high(@2)
.endmacro

.macro DELAY_MS
    LOAD_CONST R17,R16, @0
    rcall  DelayInMs
.endmacro

; Main

ldi R16, $1E
mov R0, R16
ldi R17, 0
mov R1, R17
 
out DDRB, R0

Main_loop:

    out PORTB, R0
    DELAY_MS 500
    out PORTB, R1
    DELAY_MS 500

rjmp Main_loop

nop

; Function
DelayInMs:
        push R16
        push R17
        push R24
        push R25

    Sleep_loop:

        LOAD_CONST R25,R24, $063F

        rcall DelayOneMs

        nop

        subi R16, 1
        sbci R17, 0
        brne Sleep_loop

    pop R25
    pop R24
    pop R17
    pop R16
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