; ============================================
;   ③ a转换为A —— 小写字母转大写字母
;   程序功能：从键盘输入一个小写字母，输出对应的大写字母
;   原理：ASCII码中，小写字母 'a'~'z' = 61H~7AH
;                    大写字母 'A'~'Z' = 41H~5AH
;         同一字母大小写的差值 = 20H
;         所以 大写 = 小写 - 20H
; ============================================

; -------- 数据段 --------
DATA SEGMENT
    ; 提示用户输入的字符串
    PROMPT1  DB  'Input a lowercase letter: $'
    ; 输出结果前的提示字符串
    ; 0DH,0AH 开头是为了在上一行输出后先换行再显示
    PROMPT2  DB  0DH, 0AH, 'Uppercase: $'
    ; 注意：每个字符串必须以 '$' 结尾，这是 DOS 09H 功能的要求
DATA ENDS

; -------- 代码段 --------
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA

START:
    ; 初始化 DS
    MOV  AX, DATA
    MOV  DS, AX

    ; ----- 显示输入提示 -----
    MOV  DX, OFFSET PROMPT1     ; DX = 提示字符串的偏移地址
    MOV  AH, 09H                ; 调用09H：显示字符串
    INT  21H

    ; ----- 接收键盘输入一个字符 -----
    ; DOS 的 01H 功能：等待用户按下一个键，把按键的ASCII码放入 AL
    ; 输入的内容会同时显示在屏幕上（回显）
    MOV  AH, 01H
    INT  21H                    ; AL = 用户输入的字符的ASCII码

    ; ----- 判断是否是 小写字母 -----
    ; 小写字母的范围：'a'(61H) <= 字符 <= 'z'(7AH)
    CMP  AL, 'a'                ; 和 'a' 比较
    JB   NOT_LOWER              ; 如果小于 'a'（JB=无符号小于则跳转），不是小写
    CMP  AL, 'z'                ; 和 'z' 比较
    JA   NOT_LOWER              ; 如果大于 'z'（JA=无符号大于则跳转），不是小写

    ; ----- 转换：大写 = 小写 - 20H -----
    ; 例：'a'(61H) - 20H = 41H = 'A'
    ;      'z'(7AH) - 20H = 5AH = 'Z'
    SUB  AL, 20H

NOT_LOWER:                      ; 如果输入的不是小写字母，直接跳到这（不转换）
    ; 先把转换结果保存起来（因为后面调用09H会改变AX）
    PUSH AX                     ; 把 AX（AL=结果字符）压入堆栈暂存

    ; ----- 显示输出提示 -----
    MOV  DX, OFFSET PROMPT2
    MOV  AH, 09H
    INT  21H

    ; ----- 输出转换后的大写字母 -----
    POP  AX                     ; 从堆栈恢复 AL = 要显示的字符
    MOV  DL, AL                 ; DOS 02H 功能要求字符放在 DL 中
    MOV  AH, 02H                ; 02H 功能：显示 DL 中的单个字符
    INT  21H

    ; ----- 输出换行 -----
    MOV  DL, 0AH                ; 换行符
    MOV  AH, 02H
    INT  21H

    ; ----- 返回 DOS -----
    MOV  AH, 4CH
    INT  21H
CODE ENDS
    END START