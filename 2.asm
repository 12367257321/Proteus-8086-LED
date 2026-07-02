;========================================================
; 8086 + 8255 LED Controller
; PA0~PA7 : keys K0~K7, low active
; PB0~PB7 : LEDs, high active
;
; Port address:
; PA      = 60H
; PB      = 62H
; PC      = 64H
; CONTROL = 66H
;
; Function:
; K0~K7     : toggle corresponding LED
; multi-key : toggle multiple LEDs
; K0 + K7   : all LEDs ON
; K1 + K6   : all LEDs OFF
; K2 + K5   : running light
; K3 + K4   : blink all LEDs
;========================================================

DATA SEGMENT
    PORTA     EQU 60H
    PORTB     EQU 62H
    PORTC     EQU 64H
    CTRL_PORT EQU 66H

    LED_STATE DB 00H
    TEMP_STATE DB 00H
DATA ENDS

STK SEGMENT STACK
    DB 256 DUP(?)
STK ENDS

CODE SEGMENT
    ASSUME CS:CODE, DS:DATA, SS:STK

START:
    ; initialize stack
    MOV AX, STK
    MOV SS, AX
    MOV SP, 0100H

    ; initialize data segment
    MOV AX, DATA
    MOV DS, AX

    ; initialize 8255
    ; 90H = 10010000B
    ; mode 0, PA input, PB output, PC output
    MOV DX, CTRL_PORT
    MOV AL, 90H
    OUT DX, AL

    ; all LEDs off at beginning
    MOV LED_STATE, 00H
    CALL LED_OUT

MAIN_LOOP:
    ; read keys
    CALL READ_KEYS
    CMP AL, 00H
    JE MAIN_LOOP

    ; debounce
    CALL DELAY_SHORT
    CALL READ_KEYS
    CMP AL, 00H
    JE MAIN_LOOP

    MOV BL, AL

    ; K0 + K7 : all LEDs on
    CMP BL, 81H
    JE ALL_ON

    ; K1 + K6 : all LEDs off
    CMP BL, 42H
    JE ALL_OFF

    ; K2 + K5 : running light
    CMP BL, 24H
    JE RUNNING_LIGHT

    ; K3 + K4 : blink all LEDs
    CMP BL, 18H
    JE BLINK_LIGHT

    ; normal mode:
    ; one key toggles one LED
    ; multiple keys toggle multiple LEDs
    MOV AL, LED_STATE
    XOR AL, BL
    MOV LED_STATE, AL
    CALL LED_OUT

    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; K0 + K7 : all LEDs on
;========================================================
ALL_ON:
    MOV LED_STATE, 0FFH
    CALL LED_OUT
    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; K1 + K6 : all LEDs off
;========================================================
ALL_OFF:
    MOV LED_STATE, 00H
    CALL LED_OUT
    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; K2 + K5 : running light
;========================================================
RUNNING_LIGHT:
    MOV AL, LED_STATE
    MOV TEMP_STATE, AL

    MOV AL, 01H
    MOV CX, 8

RUN_LOOP:
    MOV LED_STATE, AL
    CALL LED_OUT
    CALL DELAY_LONG
    SHL AL, 1
    LOOP RUN_LOOP

    MOV AL, TEMP_STATE
    MOV LED_STATE, AL
    CALL LED_OUT

    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; K3 + K4 : blink all LEDs 5 times
;========================================================
BLINK_LIGHT:
    MOV AL, LED_STATE
    MOV TEMP_STATE, AL

    MOV CX, 5

BLINK_LOOP:
    MOV LED_STATE, 0FFH
    CALL LED_OUT
    CALL DELAY_LONG

    MOV LED_STATE, 00H
    CALL LED_OUT
    CALL DELAY_LONG

    LOOP BLINK_LOOP

    MOV AL, TEMP_STATE
    MOV LED_STATE, AL
    CALL LED_OUT

    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; Read keys from PA
; PA input is low active:
; not pressed = 1
; pressed     = 0
; After NOT:
; pressed     = 1
; not pressed = 0
;========================================================
READ_KEYS PROC
    MOV DX, PORTA
    IN AL, DX
    NOT AL
    RET
READ_KEYS ENDP


;========================================================
; Output LED state to PB
; PB output high = LED on
;========================================================
LED_OUT PROC
    MOV DX, PORTB
    MOV AL, LED_STATE
    OUT DX, AL
    RET
LED_OUT ENDP


;========================================================
; Wait until all keys are released
;========================================================
WAIT_RELEASE PROC
WAIT_REL:
    CALL READ_KEYS
    CMP AL, 00H
    JNE WAIT_REL

    CALL DELAY_SHORT
    RET
WAIT_RELEASE ENDP


;========================================================
; Short delay for debounce
;========================================================
DELAY_SHORT PROC
    PUSH CX
    MOV CX, 3000
DS_LOOP:
    LOOP DS_LOOP
    POP CX
    RET
DELAY_SHORT ENDP


;========================================================
; Long delay for running light and blink
;========================================================
DELAY_LONG PROC
    PUSH CX
    PUSH DX

    MOV DX, 20

DL_OUTER:
    MOV CX, 0FFFFH

DL_INNER:
    LOOP DL_INNER

    DEC DX
    JNZ DL_OUTER

    POP DX
    POP CX
    RET
DELAY_LONG ENDP


CODE ENDS
END START