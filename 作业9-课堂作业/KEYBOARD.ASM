.MODEL SMALL
.STACK 100H

.CODE
START:
    ; DOS加载EXE时，DS最初指向PSP
    PUSH DS
    XOR AX,AX
    PUSH AX             ; 栈上保存PSP:0000，作为退出地址

CHECK_KEY:
    MOV AH,02H
    INT 16H             ; AL返回键盘状态

    TEST AL,03H         ; 检查最低两位：右shift和左shift
    JNZ EXIT_PROGRAM

    MOV AH,01H 
    INT 16H             ; 检查有没有按键
    JZ CHECK_KEY        ;没有就回去，继续检测Shift

    MOV AH,00H
    INT 16H             ; 取出按键，AL是字符，AH是扫码键

    CMP AL,00H        
    JE CHECK_KEY        ; 功能键没有普通字符，跳过显示

    MOV AH,0EH
    MOV BH,0            ; 显示在第0页
    MOV BL,07H          ; 图形模式下的颜色参数
    INT 10H             ; 输出AL中的字符

    JMP CHECK_KEY

EXIT_PROGRAM:
    RETF                ; 返回PSP:0000,那里是INT 20H

END START