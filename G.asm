; ============================================
;   ⑦ 分支：分段函数求Y
;   程序功能：根据输入 X 的值，用分支结构计算 Y
;   分段函数定义如下：
;       Y = X + 5     (当 X < 0)
;       Y = 2X        (当 0 <= X < 10)
;       Y = X * X     (当 X >= 10)
;   使用 CMP 比较指令 + 条件跳转实现分支选择
; ============================================

; -------- 分段函数详解 ---------
;   CMP: 比较指令，做减法但不保存结果，只影响标志位
;        标志位说明：
;        ZF(Zero Flag)  = 1 → 两数相等
;        SF(Sign Flag)  = 1 → 结果为负
;        CF(Carry Flag) = 1 → 有借位（无符号比较）
;        条件跳转指令：
;        JL  = Jump if Less（有符号小于则跳）SF≠OF
;        JG  = Jump if Greater（有符号大于则跳）
;        JGE = Jump if Greater or Equal（≥）
; --------------------------------

; -------- 数据段 --------
DATA SEGMENT
    X        DW  7              ; 输入值 X（修改此值测试不同分支！）
                                ; 测试示例：
                                ; X = -3 → CASE1 → Y = 2
                                ; X =  7 → CASE2 → Y = 14
                                ; X = 12 → CASE3 → Y = 144

    Y        DW  ?               ; 计算结果 Y（? 表示占位，运行时填入）

    ; 提示字符串
    MSG_X    DB  'X = $'
    MSG_Y    DB  0DH, 0AH, 'Y = $'

    ; 十六进制输出缓冲区
    BUF      DB  '0000H', 0DH, 0AH, '$'
DATA ENDS

; -------- 代码段 --------
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA

START:
    MOV  AX, DATA
    MOV  DS, AX

    ; ----- 显示输入值 X -----
    MOV  DX, OFFSET MSG_X
    MOV  AH, 09H
    INT  21H

    MOV  AX, X                  ; AX = X
    CALL PRINT_HEX              ; 输出X的十六进制值

    ; ===== 分段判断（核心部分）=====

    MOV  AX, X                  ; AX = X，准备判断

    ; --- 第一段判断：X < 0 ? ---
    CMP  AX, 0                  ; 用 AX - 0 的结果设置标志位
    JL   CASE1                  ; 如果 X < 0（有符号比较），跳到 CASE1

    ; --- 第二段判断：X < 10 ? ---
    ; （能走到这说明 X >= 0）
    CMP  AX, 10                 ; 用 AX - 10 的结果设置标志位
    JL   CASE2                  ; 如果 X < 10，跳到 CASE2

    ; --- 第三段：X >= 10 ---
    ; （能走到这说明 X >= 0 且 X >= 10，即 X >= 10）
    JMP  CASE3                  ; 无条件跳转到 CASE3

CASE1:
    ; Y = X + 5（X < 0 时）
    ADD  AX, 5                  ; AX = AX + 5
    JMP  OUTPUT                 ; 跳转到输出部分

CASE2:
    ; Y = 2X（0 <= X < 10 时）
    ; SHL = Shift Left（逻辑左移），左移1位 = 乘以2
    SHL  AX, 1                  ; AX = AX * 2
    JMP  OUTPUT

CASE3:
    ; Y = X * X（X >= 10 时）
    ; MUL 指令：AX * 操作数 → DX:AX
    ; 但16位×16位结果可能超过16位（X=32767时），这里假设不会超
    MOV  BX, AX                 ; BX = X
    MUL  BX                     ; AX = AX * BX（低16位结果）
    JMP  OUTPUT

OUTPUT:
    ; 保存计算结果
    MOV  Y, AX                  ; 把结果存入 Y 变量

    ; 显示 Y
    MOV  DX, OFFSET MSG_Y
    MOV  AH, 09H
    INT  21H

    MOV  AX, Y
    CALL PRINT_HEX              ; 输出Y的十六进制值

    ; 返回DOS
    MOV  AH, 4CH
    INT  21H


; ============================================
;   子程序：以十六进制输出 AX 的值
;   原理：取AX的高4位→转ASCII→输出，循环4次
; ============================================
PRINT_HEX PROC
    PUSH AX                     ; 保存AX
    PUSH BX                     ; 保存BX（缓冲区指针）
    PUSH CX                     ; 保存CX（循环计数器）

    MOV  BX, OFFSET BUF        ; 缓冲区起始地址
    MOV  CX, 4                  ; 4位十六进制

HEX_LP:
    ; 循环左移4位，把最高位hex数字移到低4位
    ROL  AX, 1
    ROL  AX, 1
    ROL  AX, 1
    ROL  AX, 1

    PUSH AX                     ; 保存移位后的值

    AND  AL, 0FH                ; 只取最低4位（0~15）
    CMP  AL, 0AH                ; 是否 >= 10 ?
    JB   IS_NUM                 ; 0~9 → 跳到数字处理

    ; 10~15 → 'A'~'F'
    ; 例：AL=0BH → 'B' = 'A' + (0BH - 0AH) = 41H+1 = 42H
    ADD  AL, 'A' - 10
    JMP  PUT_CH

IS_NUM:
    ; 0~9 → '0'~'9'
    ; 例：AL=05H → '5' = 30H + 5 = 35H
    ADD  AL, '0'

PUT_CH:
    MOV  [BX], AL               ; 存入缓冲区
    INC  BX                     ; 指针后移

    POP  AX                     ; 恢复AX
    LOOP HEX_LP                 ; CX--，不为0则继续

    ; 显示缓冲区
    MOV  DX, OFFSET BUF
    MOV  AH, 09H
    INT  21H

    POP  CX
    POP  BX
    POP  AX
    RET
PRINT_HEX ENDP

CODE ENDS
    END START