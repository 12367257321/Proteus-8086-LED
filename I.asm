; ============================================
;   ⑨ 循环：多位十六进制输出
;   程序功能：将任意一个16位数以十六进制形式逐位输出到屏幕
;   使用循环结构，每次处理4位二进制（=1位十六进制）
;   共循环4次，输出格式如 "0ABCDH"
;
;   原理：
;   ROL AX, 4 → 把AX的高4位移到低4位
;   AND AL, 0FH → 屏蔽高4位，只取当前那一位的值(0~15)
;   值 0~9 → ASCII '0'~'9'（加30H）
;   值 A~F → ASCII 'A'~'F'（加37H = 'A'-10）
; ============================================

; -------- 数据段 --------
DATA SEGMENT
    ; 待转换的16位上进制数（可以修改为任何值测试）
    NUM      DW  0ABCDH         ; 测试值 = 43981（十进制）

    ; 提示信息
    MSG      DB  'Hex = $'

    ; 输出缓冲区：4位十六进制数字 + 'H' + 换行 + '$'
    HEXBUF   DB  '0000H', 0DH, 0AH, '$'
DATA ENDS

; -------- 代码段 --------
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA

START:
    MOV  AX, DATA
    MOV  DS, AX

    ; ----- 显示提示文字 -----
    MOV  DX, OFFSET MSG
    MOV  AH, 09H
    INT  21H

    ; ----- 十六进制转换与输出（核心）-----
    MOV  AX, NUM                 ; AX = 要转换的数 0ABCDH
    MOV  BX, OFFSET HEXBUF      ; BX 指向输出缓冲区的起始位置
    MOV  CX, 4                   ; 循环4次（4位十六进制）

HEX_LOOP:
    ; 第一步：把 AX 循环左移4位
    ; 目的：把当前最高位的十六进制数字移到 AL 的低4位
    ; 例：AX = ABCD，执行后 AX = BCDA，AL = DAH，低4位 = AH (=10)
    ROL  AX, 1                   ; 左移1位
    ROL  AX, 1                   ; 左移1位
    ROL  AX, 1                   ; 左移1位
    ROL  AX, 1                   ; 共左移4位

    ; 第二步：保存移位后的AX
    PUSH AX

    ; 第三步：提取 AL 的低4位（这就是当前要处理的一位十六进制数）
    AND  AL, 0FH                 ; AL = AL AND 00001111B（高4位清零）

    ; 第四步：判断是 0~9 还是 A~F
    CMP  AL, 0AH                 ; AL 和 10（0AH）比较
    JB   DIGIT                   ; 小于10 → 是数字0~9

    ; 第五步A：A~F 的转换
    ; 公式：ASCII = AL - 0AH + 'A' = 'A' + AL - 10
    ; 例：AL=0CH(12) → 'C' = 41H + 2 = 43H
    ADD  AL, 'A' - 10
    JMP  STORE

DIGIT:
    ; 第五步B：0~9 的转换
    ; 公式：ASCII = AL + '0' = AL + 30H
    ; 例：AL=05H → '5' = 30H + 5 = 35H
    ADD  AL, '0'

STORE:
    ; 第六步：把转换好的ASCII字符存入缓冲区
    MOV  [BX], AL                ; 存入 BX 指向的位置
    INC  BX                     ; BX 指针后移一个字节（指向下一个字符位置）

    ; 第七步：恢复 AX（为下一次循环做准备）
    POP  AX

    ; LOOP 自动 CX=CX-1，CX≠0则跳转
    LOOP HEX_LOOP

    ; ----- 循环结束，显示整个缓冲区 -----
    MOV  DX, OFFSET HEXBUF      ; 指向缓冲区（此时内容是 "ABCDH\r\n$"）
    MOV  AH, 09H                 ; 显示字符串
    INT  21H

    ; ----- 返回 DOS -----
    MOV  AH, 4CH
    INT  21H
CODE ENDS
    END START