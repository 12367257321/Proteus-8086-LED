; ============================================
;   Hello World - DOS ????
;   ??: masm hello.asm
;   ??: link hello.obj
;   ??: hello.exe
; ============================================

DATA SEGMENT
    MSG  DB  "Hello, World!", 0DH, 0AH, "$"
DATA ENDS

CODE SEGMENT
    ASSUME CS:CODE, DS:DATA

START:
    MOV  AX, DATA
    MOV  DS, AX

    MOV  DX, OFFSET MSG
    MOV  AH, 09H
    INT  21H

    MOV  AH, 4CH
    INT  21H

CODE ENDS
    END START
