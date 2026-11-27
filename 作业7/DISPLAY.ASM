.MODEL MEDIUM
INCLUDE MACROS.ASM
PUBLIC PRINT_HEADER,NEW_LINE,PRINT_PADDING,PRINT_DATES,PRINT_STRING,PRINT_TITLE
.DATA
EXTRN year:WORD,month:WORD,daysInMonth:WORD,firstWeekday:WORD
EXTRN weekHeader:BYTE,monthNames:WORD
.CODE DISPLAY_CODE
ASSUME CS:DISPLAY_CODE
PRINT_HEADER PROC FAR
    SAVE_AX_DX

    MOV DX,OFFSET weekHeader
    MOV AH,09H
    INT 21H

    RESTORE_AX_DX
    RET
PRINT_HEADER ENDP
NEW_LINE PROC FAR
    SAVE_AX_DX

    MOV AH,02H
    MOV DL,13      ; 把光标移到行首
    INT 21H
    MOV DL,10      ; 把光标移到下一行
    INT 21H

    RESTORE_AX_DX
    RET
NEW_LINE ENDP

PRINT_PADDING PROC FAR
    PUSH AX
    PUSH CX
    PUSH DX

    MOV CX,firstWeekday
    JCXZ PADDING_DONE        ;星期日开始，不需要空格

PADDING_LOOP:
    MOV AH,02H
    MOV DL,' '
    INT 21H
    INT 21H
    INT 21H             ; 每个日期位置占3个字符
    LOOP PADDING_LOOP

PADDING_DONE:
    POP DX
    POP CX
    POP AX
    RET
PRINT_PADDING ENDP

PRINT_DAY PROC FAR
    PUSH BP
    MOV BP,SP
    PUSH AX
    PUSH BX
    PUSH DX

    MOV AX,[BP+6]       ; BP、返回 IP、返回 CS 之后是参数
    XOR DX,DX
    MOV BX,10
    DIV BX              ; AX是十位，DX是个位
    PUSH DX             ; 先保存个位，输出字符会使用DX

    CMP AX,0
    JE DAY_SPACE

    MOV DL,AL
    ADD DL,'0'          ; 十位转换成字符
    JMP SHORT DAY_TENS

DAY_SPACE:
    MOV DL,' '          ; 一位数的十位位置用空格填充

DAY_TENS:
    MOV AH,02H
    INT 21H

    POP DX              ; 取回个位
    ADD DL,'0'
    MOV AH,02H
    INT 21H

    MOV DL,' '          ; 日期后面留一个空格
    INT 21H

    POP DX
    POP BX
    POP AX
    POP BP
    RET 2               ; FAR 返回并释放 2 字节参数
PRINT_DAY ENDP

PRINT_DATES PROC FAR
    PUSH AX
    PUSH BX

    MOV AX,1            ; AX保存当前日期
    MOV BX,firstWeekday ; BX保存当前星期，0～6

DATES_LOOP:
    PUSH AX             ; 栈传参：压入当前日期
    CALL FAR PTR PRINT_DAY

    INC BX
    CMP BX,7
    JB DATES_NEXT       ; 还没到一周末尾，继续这一行

    CALL FAR PTR NEW_LINE       ; 刚打印完星期六，换行
    XOR BX,BX           ; 下一天从星期日开始

DATES_NEXT:
    INC AX
    CMP AX,daysInMonth
    JBE DATES_LOOP      ; 没超过本月天数，继续打印

    CMP BX,0
    JE DATES_DONE       ; 最后一天已经换行，就直接结束
    CALL FAR PTR NEW_LINE

DATES_DONE:
    POP BX
    POP AX
    RET
PRINT_DATES ENDP

; DS:DX 通过寄存器传入以 $ 结束的字符串。
PRINT_STRING PROC FAR
    PUSH AX
    MOV AH,09H
    INT 21H
    POP AX
    RET
PRINT_STRING ENDP

PRINT_TITLE PROC FAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    CALL FAR PTR NEW_LINE
    MOV AX,year
    MOV BX,10
    XOR CX,CX
TITLE_DIVIDE:
    XOR DX,DX
    DIV BX
    PUSH DX
    INC CX
    OR AX,AX
    JNZ TITLE_DIVIDE
TITLE_DIGIT:
    POP DX
    ADD DL,'0'
    MOV AH,02H
    INT 21H
    LOOP TITLE_DIGIT
    MOV DL,' '
    MOV AH,02H
    INT 21H
    MOV BX,month
    DEC BX
    SHL BX,1
    MOV DX,monthNames[BX]
    CALL FAR PTR PRINT_STRING
    CALL FAR PTR NEW_LINE
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_TITLE ENDP

END
