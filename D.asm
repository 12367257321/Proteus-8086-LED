; ============================================
;   ④ 多位BCD码(0506H) —— 移位输出
;   程序功能：把16位BCD码 0506H 循环左移16次
;            每次移1位，输出进位标志位（0或1）
;            得到完整二进制表示，并显示十进制各位
;   ROL: 每执行一次，最高位移入CF，同时该位移到最低位
; ============================================

; -------- 数据段 --------
DATA SEGMENT
    BCD16    DW   0506H              ; 高字节=05H, 低字节=06H
    MSG1     DB   '16-bit BCD = 0506H', 0DH, 0AH, '$'
    MSG2     DB   'Shift output (binary): $'
    MSG3     DB   0DH, 0AH, 'Decimal digits: $'
DATA ENDS

; -------- 代码段 --------
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA

START:
    MOV  AX, DATA
    MOV  DS, AX

    ; ----- 显示标题 -----
    MOV  DX, OFFSET MSG1
    MOV  AH, 09H
    INT  21H

    ; ----- 显示移位输出的二进制形式 -----
    MOV  DX, OFFSET MSG2
    MOV  AH, 09H
    INT  21H

    ; 加载BCD码，准备循环左移16次
    MOV  AX, BCD16              ; AX = 0506H
    MOV  CX, 16                 ; 循环16次（16位数据）

SHIFT_LOOP:
    ROL  AX, 1                  ; 循环左移1位，最高位 → CF
    PUSH AX                     ; 保存 AX

    ; 根据 CF 输出 '1' 或 '0'
    MOV  DL, '0'                ; 默认输出 '0'
    JNC  PRINT_BIT              ; CF=0 → 跳转
    MOV  DL, '1'                ; CF=1 → 改为输出 '1'
PRINT_BIT:
    MOV  AH, 02H                ; 显示单个字符
    INT  21H

    POP  AX                     ; 恢复 AX
    LOOP SHIFT_LOOP             ; CX--, CX≠0 → 继续

    ; ----- 显示十进制各位（千位5、百位0、十位0、个位6）-----
    MOV  DX, OFFSET MSG3
    MOV  AH, 09H
    INT  21H

    MOV  AX, BCD16              ; AX = 0506H

    ; 千位 = 高字节(05H)的高4位 = 0
    MOV  AL, AH                 ; AL = 05H
    MOV  CL, 4                  ; 移位次数放入 CL（8086要求移位次数>1时必须用CL）
    SHR  AL, CL                 ; AL 逻辑右移4位 = 00H
    ADD  AL, '0'                ; 转 ASCII
    MOV  DL, AL
    MOV  AH, 02H
    INT  21H

    ; 百位 = 高字节(05H)的低4位 = 5
    MOV  AX, BCD16
    MOV  AL, AH                 ; AL = 05H
    AND  AL, 0FH                ; 取低4位 = 05H
    ADD  AL, '0'
    MOV  DL, AL
    MOV  AH, 02H
    INT  21H

    ; 十位 = 低字节(06H)的高4位 = 0
    MOV  AX, BCD16
    AND  AL, 0F0H               ; AL = 06H AND F0H = 00H……不对
    ; 修正：直接取低字节，右移4位
    MOV  AL, BYTE PTR BCD16     ; AL = 06H
    MOV  CL, 4
    SHR  AL, CL                 ; AL = 00H
    ADD  AL, '0'
    MOV  DL, AL
    MOV  AH, 02H
    INT  21H

    ; 个位 = 低字节(06H)的低4位 = 6
    MOV  AL, BYTE PTR BCD16     ; AL = 06H
    AND  AL, 0FH                ; AL = 06H
    ADD  AL, '0'
    MOV  DL, AL
    MOV  AH, 02H
    INT  21H

    ; 换行
    MOV  DL, 0AH
    MOV  AH, 02H
    INT  21H

    ; 返回 DOS
    MOV  AH, 4CH
    INT  21H
CODE ENDS
    END START