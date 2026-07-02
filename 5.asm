;========================================================
; 课程设计题目：8086 灯光控制器设计
;
; 功能：
; 1. 利用 8086 + 8255 控制 8 个 LED 小灯亮灭
; 2. 使用 K0~K7 共 8 个按键控制 8 个 LED
; 3. 支持单灯控制和组合控制
; 4. 扩展功能：全亮、全灭、流水灯、闪烁灯
;
; 硬件连接：
; PA0~PA7 接 K0~K7，按键低电平有效
; PB0~PB7 接 D8~D1，PB 输出高电平点亮 LED
;
; 8255 端口地址：
; PA口      60H
; PB口      62H
; PC口      64H
; 控制口    66H
;========================================================

DATA SEGMENT
    PORTA      EQU 60H
    PORTB      EQU 62H
    PORTC      EQU 64H
    CTRL_PORT  EQU 66H

    LED_STATE  DB 00H
    TEMP_STATE DB 00H
DATA ENDS

STACK SEGMENT STACK
    DB 256 DUP(?)
STACK ENDS

CODE SEGMENT
    ASSUME CS:CODE, DS:DATA, SS:STACK

START:
    ;-------------------------------
    ; 初始化数据段
    ;-------------------------------
    MOV AX, DATA
    MOV DS, AX

    ;-------------------------------
    ; 初始化堆栈段
    ;-------------------------------
    MOV AX, STACK
    MOV SS, AX
    MOV SP, 0100H

    ;-------------------------------
    ; 初始化 8255
    ; 控制字 90H = 10010000B
    ; PA 输入，PB 输出，PC 输出，方式 0
    ;-------------------------------
    MOV DX, CTRL_PORT
    MOV AL, 90H
    OUT DX, AL

    ;-------------------------------
    ; 初始状态：8 个 LED 全灭
    ;-------------------------------
    MOV LED_STATE, 00H
    CALL LED_OUT

MAIN_LOOP:
    ;-------------------------------
    ; 读取按键
    ;-------------------------------
    CALL READ_KEYS
    CMP AL, 00H
    JE MAIN_LOOP

    ;-------------------------------
    ; 软件消抖
    ;-------------------------------
    CALL DELAY_SHORT
    CALL READ_KEYS
    CMP AL, 00H
    JE MAIN_LOOP

    MOV BL, AL

    ;-------------------------------
    ; 扩展功能判断
    ;-------------------------------

    ; K0 + K7：全亮
    CMP BL, 81H
    JE ALL_ON

    ; K1 + K6：全灭
    CMP BL, 42H
    JE ALL_OFF

    ; K2 + K5：流水灯
    CMP BL, 24H
    JE RUNNING_LIGHT

    ; K3 + K4：闪烁灯
    CMP BL, 18H
    JE BLINK_LIGHT

    ;-------------------------------
    ; 普通控制功能
    ; 单键：翻转对应 LED
    ; 多键：同时翻转多个 LED
    ;-------------------------------
    MOV AL, LED_STATE
    XOR AL, BL
    MOV LED_STATE, AL
    CALL LED_OUT

    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; K0 + K7：8 个 LED 全亮
;========================================================
ALL_ON:
    MOV LED_STATE, 0FFH
    CALL LED_OUT
    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; K1 + K6：8 个 LED 全灭
;========================================================
ALL_OFF:
    MOV LED_STATE, 00H
    CALL LED_OUT
    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; K2 + K5：流水灯
; 流水结束后恢复原来的灯光状态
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
; K3 + K4：全灯闪烁 5 次
; 闪烁结束后恢复原来的灯光状态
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
; 读取按键
; PA 口按键为低电平有效：
; 未按下 = 1
; 按下   = 0
; 取反后：
; 未按下 = 0
; 按下   = 1
;========================================================
READ_KEYS PROC
    MOV DX, PORTA
    IN  AL, DX
    NOT AL
    RET
READ_KEYS ENDP


;========================================================
; 输出 LED 状态
; PB 输出高电平点亮 LED
;========================================================
LED_OUT PROC
    MOV DX, PORTB
    MOV AL, LED_STATE
    OUT DX, AL
    RET
LED_OUT ENDP


;========================================================
; 等待按键全部松开
; 防止一次按键被重复识别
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
; 短延时：用于按键消抖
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
; 长延时：用于流水灯和闪烁
; 如果仿真太慢，可以减小 DX 的值
; 如果仿真太快，可以增大 DX 的值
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