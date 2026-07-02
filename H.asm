; ============================================
;   ⑧ 循环：数组中寻找目标数据，并输出结果或提示
;   程序功能：在预先定义好的字数组(WORD数组)中查找
;            指定的目标值，若找到输出索引号；
;            若未找到输出 "Not found!" 提示
;
;   搜索算法：线性搜索（顺序查找）
;   从数组第一个元素开始，逐个与目标值比较
;   找到则停止；遍历完都没找到则说明不存在
; ============================================

; -------- 数据段 --------
DATA SEGMENT
    ; 定义一个由8个16位数组成的数组
    ; DW 表示每个元素占2个字节（1个字）
    ARR      DW  12H, 34H, 56H, 78H, 9AH, 0BCH, 0DEH, 0F0H

    ; LEN = 数组长度（元素个数）
    ; $ 表示当前地址计数器的值（当前已分配的字节数）
    ; $ - ARR = 数组占的总字节数，除以2（每个元素2字节）= 元素个数
    LEN      EQU ($-ARR)/2      ; EQU是定义常量的伪指令（不占内存）

    TARGET   DW  56H             ; 要查找的目标值（可修改来测试）

    ; 提示信息
    MSG_FND  DB  'Found at index: $'    ; 找到了
    MSG_NF   DB  'Not found!', 0DH, 0AH, '$'  ; 没找到

    IDX_BUF  DB  '00', 0DH, 0AH, '$'  ; 索引号输出缓冲
DATA ENDS

; -------- 代码段 --------
CODE SEGMENT
    ASSUME CS:CODE, DS:DATA

START:
    MOV  AX, DATA
    MOV  DS, AX

    ; ----- 初始化 -----
    MOV  CX, LEN                 ; CX = 数组长度（作循环计数器）
    MOV  SI, 0                   ; SI = 偏移索引（从0开始，每次+2，因为DW占2字节）
    MOV  AX, TARGET              ; AX = 目标值

SEARCH_LOOP:
    ; 比较当前元素与目标值
    ; ARR[SI] 是寄存器相对寻址：地址 = ARR的起始地址 + SI的值
    CMP  AX, ARR[SI]            ; 目标值 与 数组第SI/2个元素比较
    JE   FOUND                  ; JE = Jump if Equal（相等则跳转，即ZF=1）

    ; 没找到：SI 后移2个字节（指向下一个WORD元素）
    ADD  SI, 2

    ; LOOP指令：CX=CX-1，若CX≠0则跳转
    LOOP SEARCH_LOOP            ; 继续下一轮比较

    ; ===== 循环结束仍未找到 =====
    MOV  DX, OFFSET MSG_NF       ; 指向 "Not found!"
    MOV  AH, 09H                 ; 显示字符串
    INT  21H
    JMP  EXIT                    ; 直接跳到退出

FOUND:
    ; ===== 找到目标数据 =====
    MOV  DX, OFFSET MSG_FND
    MOV  AH, 09H
    INT  21H

    ; 计算索引号 = SI/2（因为每个元素占2字节，SI是字节偏移）
    MOV  AX, SI
    SHR  AX, 1                   ; 逻辑右移1位 = 除以2

    ; 将索引号转换为ASCII字符并输出
    ; 假设索引号是 0~7，直接加'0'即可
    ADD  AL, '0'                 ; AL = AL + 30H → ASCII数字字符
    MOV  DL, AL
    MOV  AH, 02H                 ; 显示单个字符
    INT  21H

    ; 换行
    MOV  DL, 0AH
    MOV  AH, 02H
    INT  21H

EXIT:
    ; 返回DOS
    MOV  AH, 4CH
    INT  21H
CODE ENDS
    END START