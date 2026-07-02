;========================================================
; 题目：8086 + 8255 灯光控制器设计
; 功能：
; 1. K0~K7 单独控制 8 个 LED 的亮灭
; 2. 支持多个按键组合控制多个 LED
; 3. 扩展功能：全亮、全灭、流水灯、闪烁
; 4. 带软件消抖
;
; 硬件连接：
; PA0~PA7：接 K0~K7，按键低电平有效
; PB0~PB7：接 LED，输出高电平点亮
;
; 端口地址：
; PA口     60H
; PB口     62H
; PC口     64H
; 控制口   66H
;========================================================

DATA SEGMENT
    PORTA       EQU 60H        ; 8255 A口，接按键
    PORTB       EQU 62H        ; 8255 B口，接LED
    PORTC       EQU 64H        ; 8255 C口，本设计未使用
    CTRL_PORT   EQU 66H        ; 8255 控制口

    LED_STATE   DB 00H         ; 保存当前LED状态，1亮，0灭
    TEMP_STATE  DB 00H         ; 临时保存LED状态
DATA ENDS


CODE SEGMENT
    ASSUME CS:CODE, DS:DATA

START:
    MOV AX, DATA
    MOV DS, AX

    ;----------------------------------------
    ; 初始化8255
    ; 控制字 90H = 10010000B
    ; PA口输入，PB口输出，PC口输出，方式0
    ;----------------------------------------
    MOV DX, CTRL_PORT
    MOV AL, 90H
    OUT DX, AL

    ; 初始LED全灭
    MOV BYTE PTR LED_STATE, 00H
    CALL LED_OUT


MAIN_LOOP:
    ;----------------------------------------
    ; 读取按键
    ;----------------------------------------
    CALL READ_KEYS
    CMP AL, 00H
    JE MAIN_LOOP             ; 没有按键按下，继续扫描

    ;----------------------------------------
    ; 软件消抖
    ;----------------------------------------
    CALL DELAY_SHORT
    CALL READ_KEYS
    CMP AL, 00H
    JE MAIN_LOOP             ; 消抖后没有按键，说明是抖动

    MOV BL, AL               ; BL保存当前稳定按键值

    ;----------------------------------------
    ; 判断扩展组合功能
    ;----------------------------------------

    ; K0 + K7：全亮
    CMP BL, 81H              ; 1000 0001B
    JE FUNC_ALL_ON

    ; K1 + K6：全灭
    CMP BL, 42H              ; 0100 0010B
    JE FUNC_ALL_OFF

    ; K2 + K5：流水灯
    CMP BL, 24H              ; 0010 0100B
    JE FUNC_FLOW

    ; K3 + K4：全灯闪烁
    CMP BL, 18H              ; 0001 1000B
    JE FUNC_BLINK

    ;----------------------------------------
    ; 普通控制功能
    ; 单键：翻转对应LED
    ; 多键：同时翻转多个LED
    ;----------------------------------------
    MOV AL, LED_STATE
    XOR AL, BL               ; 按下的位翻转
    MOV LED_STATE, AL
    CALL LED_OUT

    CALL WAIT_RELEASE        ; 等待按键松开，避免连续触发
    JMP MAIN_LOOP


;========================================================
; 扩展功能1：K0 + K7，全部LED点亮
;========================================================
FUNC_ALL_ON:
    MOV BYTE PTR LED_STATE, 0FFH
    CALL LED_OUT
    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; 扩展功能2：K1 + K6，全部LED熄灭
;========================================================
FUNC_ALL_OFF:
    MOV BYTE PTR LED_STATE, 00H
    CALL LED_OUT
    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; 扩展功能3：K2 + K5，流水灯演示一轮
; 流水结束后恢复原来的LED状态
;========================================================
FUNC_FLOW:
    MOV AL, LED_STATE
    MOV TEMP_STATE, AL       ; 保存原状态

    MOV AL, 01H              ; 从 PB0 开始流水
    MOV CX, 8

FLOW_LOOP:
    MOV LED_STATE, AL
    CALL LED_OUT
    CALL DELAY_LONG

    SHL AL, 1
    LOOP FLOW_LOOP

    ; 恢复流水前的状态
    MOV AL, TEMP_STATE
    MOV LED_STATE, AL
    CALL LED_OUT

    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; 扩展功能4：K3 + K4，全部LED闪烁5次
; 闪烁结束后恢复原来的LED状态
;========================================================
FUNC_BLINK:
    MOV AL, LED_STATE
    MOV TEMP_STATE, AL       ; 保存原状态

    MOV CX, 5

BLINK_LOOP:
    MOV BYTE PTR LED_STATE, 0FFH
    CALL LED_OUT
    CALL DELAY_LONG

    MOV BYTE PTR LED_STATE, 00H
    CALL LED_OUT
    CALL DELAY_LONG

    LOOP BLINK_LOOP

    ; 恢复闪烁前的状态
    MOV AL, TEMP_STATE
    MOV LED_STATE, AL
    CALL LED_OUT

    CALL WAIT_RELEASE
    JMP MAIN_LOOP


;========================================================
; 子程序：读取按键
; 原理：
; PA口输入为低电平有效
; 所以读入后取反，使按下的按键对应位为1
;========================================================
READ_KEYS PROC
    MOV DX, PORTA
    IN  AL, DX
    NOT AL
    RET
READ_KEYS ENDP


;========================================================
; 子程序：输出LED状态
; PB口输出高电平点亮LED
;========================================================
LED_OUT PROC
    MOV DX, PORTB
    MOV AL, LED_STATE
    OUT DX, AL
    RET
LED_OUT ENDP


;========================================================
; 子程序：等待所有按键松开
;========================================================
WAIT_RELEASE PROC
WAIT_REL_LOOP:
    CALL READ_KEYS
    CMP AL, 00H
    JNE WAIT_REL_LOOP

    CALL DELAY_SHORT
    RET
WAIT_RELEASE ENDP


;========================================================
; 短延时：用于按键消抖
;========================================================
DELAY_SHORT PROC
    PUSH CX
    MOV CX, 3000
DELAY_SHORT_LOOP:
    LOOP DELAY_SHORT_LOOP
    POP CX
    RET
DELAY_SHORT ENDP


;========================================================
; 长延时：用于流水灯和闪烁
; 如果仿真太快或太慢，可以调节 CX 的数值
;========================================================
DELAY_LONG PROC
    PUSH CX
    MOV CX, 0FFFFH
DELAY_LONG_LOOP:
    LOOP DELAY_LONG_LOOP
    POP CX
    RET
DELAY_LONG ENDP


CODE ENDS
END START