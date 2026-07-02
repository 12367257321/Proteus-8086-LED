;========================================================
; 8086 + 8255 全亮测试程序
; 功能：启动后直接让 PB0~PB7 输出高电平，使 8 个 LED 全亮
;
; PA口      60H
; PB口      62H
; PC口      64H
; 控制口    66H
;========================================================

DATA SEGMENT
    PORTA     EQU 60H
    PORTB     EQU 62H
    PORTC     EQU 64H
    CTRL_PORT EQU 66H
DATA ENDS

STACK SEGMENT STACK
    DB 256 DUP(?)
STACK ENDS

CODE SEGMENT
    ASSUME CS:CODE, DS:DATA, SS:STACK

START:
    ; 初始化数据段
    MOV AX, DATA
    MOV DS, AX

    ; 初始化堆栈段
    MOV AX, STACK
    MOV SS, AX
    MOV SP, 0100H

    ; 初始化 8255
    ; 90H = 10010000B
    ; PA输入，PB输出，PC输出，方式0
    MOV DX, CTRL_PORT
    MOV AL, 90H
    OUT DX, AL

    ; PB口输出 FFH
    ; PB0~PB7 全部为 1
    ; 8个LED全亮
    MOV DX, PORTB
    MOV AL, 0FFH
    OUT DX, AL

HERE:
    JMP HERE

CODE ENDS
END START