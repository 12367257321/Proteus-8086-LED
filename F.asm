; ============================================
;   ⑥ 分支：双字负数补码
;   程序功能：对一个32位有符号数求补码（取反再加1）
;   补码(2's complement)是计算机表示负数的方式：
;   正数的补码 = 它本身
;   负数的补码 = 按位取反 + 1
;   例：-1 → 0001→取反=FFFE→加1=FFFFH
;
;   32位数据需要分两次处理：先低16位，再高16位
;   NOT：按位取反（0变1，1变0）
;   NEG：取补码（等价于NOT后INC/ADD 1）
; ============================================

; -------- 数据段 --------
DATA SEGMENT
    ; DD = Define Doubleword，定义32位(4字节)变量
    ; 存储方式：低16位在低地址，高16位在高地址（小端序）
    NUM32    DD   -12345678     ; 32位负数（汇编器自动转为补码形式存储）

    ; 结果变量，同样占32位
    RESULT   DD   ?             ; ? 表示未初始化，程序运行时填入

    ; 提示字符串
    MSG1     DB   'Original:  $'
    MSG2     DB   0DH, 0AH, 'Complement: $'

    ; 8位十六进制输出缓冲区
    BUF      DB   '00000000H', 0DH, 0AH, '$'
DATA ENDS

; -------- 代码段 --------
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA

START:
    MOV  AX, DATA
    MOV  DS, AX

    ; ===== 显示原始值 =====
    MOV  DX, OFFSET MSG1
    MOV  AH, 09H
    INT  21H

    ; 32位数分两次显示：先高16位，再低16位
    ; WORD PTR 告诉编译器"把这个地址当作16位来读写"
    MOV  AX, WORD PTR NUM32+2   ; 取高16位（地址偏移+2）
    CALL PRINT_HEX32_HI         ; 显示高16位（不换行）

    MOV  AX, WORD PTR NUM32     ; 取低16位（低地址）
    CALL PRINT_HEX32_LO         ; 显示低16位并换行


    ; ===== 求补码：对32位数取反 + 1 =====
    ; 原理：　补码 = NOT(原码) + 1
    ; 分两步处理（因为8086一次最多处理16位）：

    ; 第一步：低16位取反并加1
    MOV  AX, WORD PTR NUM32     ; AX = 低16位
    NOT  AX                     ; AX = 按位取反（0→1, 1→0）
    ADD  AX, 1                  ; AX = AX + 1
    ; 如果加1产生了进位，CF=1，会影响高16位的处理
    MOV  WORD PTR RESULT, AX   ; 保存结果的低16位

    ; 第二步：高16位取反并加上低16位的进位（如果有）
    MOV  AX, WORD PTR NUM32+2   ; AX = 高16位
    NOT  AX                     ; AX = 按位取反
    ADC  AX, 0                  ; AX = AX + 0 + CF（加上低16位的进位）
    ; ADC = Add with Carry（带进位加法）
    MOV  WORD PTR RESULT+2, AX ; 保存结果的高16位


    ; ===== 显示补码结果 =====
    MOV  DX, OFFSET MSG2
    MOV  AH, 09H
    INT  21H

    ; 显示高16位
    MOV  AX, WORD PTR RESULT+2
    CALL PRINT_HEX32_HI

    ; 显示低16位并换行
    MOV  AX, WORD PTR RESULT
    CALL PRINT_HEX32_LO

    ; ----- 返回DOS -----
    MOV  AH, 4CH
    INT  21H


; ============================================
;   子程序：显示高16位（填缓冲区前4个字符，不显示）
; ============================================
PRINT_HEX32_HI PROC
    ; 保存寄存器
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV  BX, OFFSET BUF        ; BX 指向缓冲区的第0个位置
    MOV  CX, 4                  ; 循环4次

HI_LOOP:
    ROL  AX, 1
    ROL  AX, 1
    ROL  AX, 1
    ROL  AX, 1                  ; 最高4位移到最低4位
    PUSH AX
    AND  AL, 0FH                ; 取低4位
    CMP  AL, 0AH
    JB   HI_DIG
    ADD  AL, 'A' - 10
    JMP  HI_STO
HI_DIG:
    ADD  AL, '0'
HI_STO:
    MOV  [BX], AL               ; 存入缓冲区
    INC  BX
    POP  AX
    LOOP HI_LOOP

    ; 恢复寄存器
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
PRINT_HEX32_HI ENDP


; ============================================
;   子程序：显示低16位（填缓冲区后4个字符，并完整输出）
; ============================================
PRINT_HEX32_LO PROC
    ; 保存寄存器
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    ; BX 指向缓冲区的第4个位置（偏移 +4）
    MOV  BX, OFFSET BUF + 4
    MOV  CX, 4

LO_LOOP:
    ROL  AX, 1
    ROL  AX, 1
    ROL  AX, 1
    ROL  AX, 1                  ; 循环左移4位
    PUSH AX
    AND  AL, 0FH                ; 取低4位
    CMP  AL, 0AH                ; ≥10 则是 A~F
    JB   LO_DIG
    ADD  AL, 'A' - 10
    JMP  LO_STO
LO_DIG:
    ADD  AL, '0'                ; <10 则是 0~9
LO_STO:
    MOV  [BX], AL
    INC  BX
    POP  AX
    LOOP LO_LOOP

    ; 显示完整的8位十六进制字符串 + "H\r\n$"
    MOV  DX, OFFSET BUF
    MOV  AH, 09H
    INT  21H

    ; 恢复寄存器
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
PRINT_HEX32_LO ENDP

CODE ENDS
    END START