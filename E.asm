; ============================================
;   ⑤ 多位加减乘除 —— 两个16位数的四则运算
;   程序功能：对两个16位数 1234H 和 0064H(100) 进行
;            加法、减法、乘法、除法运算，并以十六进制输出结果
;   ADD指令：加法，结果存在第一个操作数
;   SUB指令：减法，结果存在第一个操作数
;   MUL指令：无符号乘法，AL/AX * 操作数 → DX:AX
;   DIV指令：无符号除法，DX:AX / 操作数 → AX(商) DX(余数)
; ============================================

; -------- 数据段 --------
DATA SEGMENT
    ; 定义两个16位操作数（DW = 16位字）
    NUM1     DW  1234H         ; 操作数1 = 4660（十进制）
    NUM2     DW  0064H         ; 操作数2 = 100（十进制）

    ; 提示字符串（0DH,0AH = 回车换行）
    MSG_ADD  DB  'ADD = $'
    MSG_SUB  DB  0DH, 0AH, 'SUB = $'
    MSG_MUL  DB  0DH, 0AH, 'MUL = $'
    MSG_DIV  DB  0DH, 0AH, 'DIV = $'
    MSG_REM  DB  ' ... $'      ; 除法余数提示

    ; 十六进制输出缓冲区（4位数字 + H + 回车换行 + $）
    HEXBUF   DB  '0000H', 0DH, 0AH, '$'
DATA ENDS

; -------- 代码段 --------
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA

START:
    MOV  AX, DATA
    MOV  DS, AX

    ; ===== 加法：NUM1 + NUM2 =====
    MOV  DX, OFFSET MSG_ADD     ; 显示 "ADD = "
    MOV  AH, 09H
    INT  21H

    MOV  AX, NUM1               ; AX = 1234H
    ADD  AX, NUM2               ; AX = AX + 0064H
    ; ADD指令会影响标志位：CF（进位）、ZF（零）、SF（符号）等
    CALL PRINT_HEX              ; 调用子程序输出AX的十六进制值

    ; ===== 减法：NUM1 - NUM2 =====
    MOV  DX, OFFSET MSG_SUB
    MOV  AH, 09H
    INT  21H

    MOV  AX, NUM1               ; AX = 1234H
    SUB  AX, NUM2               ; AX = AX - 0064H
    ; SUB指令：不够减时CF=1（借位），但这里1234H > 0064H，CF=0
    CALL PRINT_HEX

    ; ===== 乘法：NUM1 * NUM2 =====
    MOV  DX, OFFSET MSG_MUL
    MOV  AH, 09H
    INT  21H

    MOV  AX, NUM1               ; AX = 被乘数
    MOV  BX, NUM2               ; BX = 乘数
    MUL  BX                     ; DX:AX = AX * BX（16位×16位 → 32位结果）
    ; MUL指令执行后：DX存放高16位，AX存放低16位

    ; 先显示高16位（DX）
    PUSH AX                     ; 保存低16位
    MOV  AX, DX                 ; AX = 高16位
    CALL PRINT_HEX              ; 输出高16位十六进制
    POP  AX                     ; 恢复低16位
    CALL PRINT_HEX              ; 输出低16位十六进制

    ; ===== 除法：NUM1 / NUM2 =====
    MOV  DX, OFFSET MSG_DIV
    MOV  AH, 09H
    INT  21H

    ; 除法需要把32位被除数放在 DX:AX 中
    ; 这里NUM1只有16位，高16位补0
    MOV  AX, NUM1               ; AX = 低16位被除数
    MOV  DX, 0                  ; DX = 高16位（补0）
    MOV  BX, NUM2               ; BX = 除数
    DIV  BX                     ; AX = 商，DX = 余数
    ; 16位÷16位：DX:AX ÷ BX → AX(商), DX(余)

    PUSH DX                     ; 保存余数（后续输出）
    CALL PRINT_HEX              ; 输出商的十六进制值

    ; 输出余数
    MOV  DX, OFFSET MSG_REM
    MOV  AH, 09H
    INT  21H

    POP  AX                     ; AX = 余数
    CALL PRINT_HEX

    ; ----- 返回DOS -----
    MOV  AH, 4CH
    INT  21H


; ============================================
;   子程序：以十六进制输出 AX 的值
;   输入：AX = 要输出的16位数
;   原理：通过4次循环左移(ROL)，每次移出4位(一位十六进制)
;         转换成ASCII字符0~9或A~F，存入缓冲区并显示
;   寄存器保护：PUSH保存现场，POP恢复现场
; ============================================
PRINT_HEX PROC
    ; 第一步：保护寄存器现场（防止子程序破坏主程序正在使用的值）
    PUSH AX                     ; 保存AX（我们要修改它）
    PUSH BX                     ; 保存BX（用作缓冲区指针）
    PUSH CX                     ; 保存CX（用作循环计数器）
    PUSH DX                     ; 保存DX（09H功能要用）

    ; 第二步：设置缓冲区指针和循环次数
    MOV  BX, OFFSET HEXBUF     ; BX 指向缓冲区的第一个字节
    MOV  CX, 4                  ; CX = 4，表示要处理4位十六进制数

HEX_LOOP:
    ; 第三步：把AX的最高4位移到最低4位
    ; 执行4次 ROL AX,1 等价于把最高4位循环移到最低4位
    ROL  AX, 1                  ; 移一位
    ROL  AX, 1                  ; 移一位
    ROL  AX, 1                  ; 移一位
    ROL  AX, 1                  ; 移一位（共4位）
    ; 也可以用 ROL AX, CL 但这里 CL=4

    PUSH AX                     ; 保存移位后的AX

    ; 第四步：取出最低4位并转换为ASCII
    ; 取低4位：AND AL, 0FH（掩码 00001111B）
    AND  AL, 0FH                ; AL的高4位清零

    ; 判断是否 >= 10（0AH）
    CMP  AL, 0AH
    JB   DIGIT                  ; 小于10 → 是数字 0~9
    ; 否则是 A~F：'A'的ASCII码是41H
    ; 比如 AL=0BH → 'B' = 'A' + 1 = 'A' + (0BH - 0AH)
    ADD  AL, 'A' - 10           ; 转换为 'A'~'F'
    JMP  STORE

DIGIT:
    ; 数字0~9：'0'的ASCII码是30H
    ; 比如 AL=05H → '5' = 30H + 5 = 35H
    ADD  AL, '0'                ; 转换为 '0'~'9'

STORE:
    ; 第五步：把ASCII字符填入缓冲区
    ; [BX] 表示以 BX 的值为地址的那个内存单元
    MOV  [BX], AL               ; 把字符存入 HEBBUF 的第(BX起始位置)个位置
    INC  BX                     ; BX++，指向下一个字节

    POP  AX                     ; 恢复AX（继续循环时要用完整的16位值）
    LOOP HEX_LOOP               ; CX--, 若CX≠0则跳回继续

    ; 第六步：显示缓冲区（已是完整的4位十六进制 + "H\r\n$"）
    MOV  DX, OFFSET HEXBUF
    MOV  AH, 09H
    INT  21H

    ; 第七步：恢复寄存器现场
    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET                         ; 子程序返回
PRINT_HEX ENDP

CODE ENDS
    END START