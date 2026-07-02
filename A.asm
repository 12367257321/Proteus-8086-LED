; ============================================
;   ① 输出自己的姓名拼音 —— wangyilin
;   程序功能：在屏幕上输出"wangyilin"并换行
;   使用DOS中断 INT 21H 的 09H 号功能显示字符串
; ============================================

; -------- 数据段：定义要显示的数据 --------
DATA SEGMENT
    ; DB 是定义字节的伪指令，每个字符占1个字节
    ; 0DH 是回车符（回到行首），0AH 是换行符（下移一行）
    ; '$' 是 DOS 09H 号功能的字符串结束标志，必须加
    MSG  DB  'wangyilin', 0DH, 0AH, '$'
DATA ENDS

; -------- 代码段：程序执行代码 --------
CODE SEGMENT
    ; ASSUME 告诉编译器各段寄存器的对应关系
    ; CS:CODE 表示代码段寄存器指向 CODE 段
    ; DS:DATA 表示数据段寄存器指向 DATA 段
    ASSUME CS:CODE, DS:DATA

START:                          ; 程序入口，END START 会跳到这里
    ; 初始化 DS 寄存器 —— 这是8086的固定写法，不能少
    ; 因为8086不能直接用立即数给段寄存器赋值，要通过 AX 中转
    MOV  AX, DATA               ; 先把数据段地址放到 AX
    MOV  DS, AX                 ; 再从 AX 传给 DS

    ; 输出字符串：
    ; AH=09H 是DOS的功能号，意思是"显示以$结尾的字符串"
    ; DX 存放字符串首地址的偏移量（DS:DX 组成完整地址）
    MOV  DX, OFFSET MSG         ; OFFSET 取 MSG 的偏移地址（距段首的字节数）
    MOV  AH, 09H                ; 09H → 显示字符串功能
    INT  21H                    ; 调用DOS中断，执行显示

    ; 程序结束，返回DOS
    ; AH=4CH 是DOS的功能号，意思是"带返回码退出程序"
    ; AL=00H 是返回码（0表示正常退出）
    MOV  AH, 4CH                ; 4CH → 退出程序功能
    INT  21H                    ; 调用DOS中断，返回DOS提示符

CODE ENDS
    END START                   ; 告诉编译器入口在 START 标号处