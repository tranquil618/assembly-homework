.MODEL MEDIUM
.STACK 1000H

.DATA
    inputYear DB 'Please input year (1900-2099): $'
    inputMonth DB 'Please input month (1-12): $'
    weekHeader DB 'Su Mo Tu We Th Fr Sa',13,10,'$'
    monthDays DB 31,28,31,30,31,30,31,31,30,31,30,31
    daysInMonth DW 0
    year DW 0      ; 年份用16位保存
    month DW 0     ; 月份也用16为，方便后续的运算
    firstWeekday DW 0
    errorText DB 'Invalid input.',13,10,'$'
    monthNames DW OFFSET janName,OFFSET febName,OFFSET marName
               DW OFFSET aprName,OFFSET mayName,OFFSET junName
               DW OFFSET julName,OFFSET augName,OFFSET sepName
               DW OFFSET octName,OFFSET novName,OFFSET decName
    janName DB 'January$'
    febName DB 'February$'
    marName DB 'March$'
    aprName DB 'April$'
    mayName DB 'May$'
    junName DB 'June$'
    julName DB 'July$'
    augName DB 'August$'
    sepName DB 'September$'
    octName DB 'October$'
    novName DB 'November$'
    decName DB 'December$' 

.CODE
START:
    MOV AX,@DATA
    MOV DS,AX

    MOV DX,OFFSET inputYear
    CALL FAR PTR PRINT_STRING
    MOV BX,1900          ; BX、CX 传入允许的上下限
    MOV CX,2099
    CALL READ_NUMBER
    JC INPUT_ERROR
    MOV year,AX
    CALL FAR PTR NEW_LINE

    MOV DX,OFFSET inputMonth
    CALL FAR PTR PRINT_STRING
    MOV BX,1
    MOV CX,12
    CALL READ_NUMBER
    JC INPUT_ERROR
    MOV month,AX

    CALL GET_MONTH_DAYS
    CALL GET_FIRST_WEEKDAY
    CALL FAR PTR NEW_LINE
    CALL FAR PTR PRINT_TITLE
    CALL FAR PTR PRINT_HEADER
    CALL FAR PTR PRINT_PADDING
    CALL FAR PTR PRINT_DATES

    MOV AX,4C00H
    INT 21H

INPUT_ERROR:
    CALL FAR PTR NEW_LINE
    MOV DX,OFFSET errorText
    CALL FAR PTR PRINT_STRING
    MOV AX,4C01H
    INT 21H
;
GET_FIRST_WEEKDAY PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV SI,year
    DEC SI       ; SI=year-1
    MOV DI,SI    ; DI保存累积值

    MOV AX,SI
    XOR DX,DX
    MOV BX,4
    DIV BX
    ADD DI,AX    ; + y/4

    MOV AX,SI
    XOR DX,DX
    MOV BX,100
    DIV BX
    SUB DI,AX    ; - y/100

    MOV AX,SI
    XOR DX,DX
    MOV BX,400
    DIV BX
    ADD DI,AX    ; + y/400

    INC DI       ; + 1
    MOV AX,DI
    XOR DX,DX
    MOV BX,7
    DIV BX
    MOV firstWeekday,DX   ; 余数是这一年元旦的星期

    MOV DI,firstWeekday
    XOR SI,SI

    MOV CX,month
    DEC CX
    JCXZ MONTH_SUM_DONE

SUM_MONTHS:
    XOR AX,AX
    MOV AL,monthDays[SI]
    ADD DI,AX
    INC SI
    LOOP SUM_MONTHS

MONTH_SUM_DONE:
    CMP month,2
    JBE WEEKDAY_READY

    CMP year,1900
    JE WEEKDAY_READY

    MOV AX,year
    XOR DX,DX
    MOV BX,4
    DIV BX
    CMP DX,0
    JNE WEEKDAY_READY
    
    INC DI
WEEKDAY_READY:
    MOV AX,DI
    XOR DX,DX
    MOV BX,7
    DIV BX
    MOV firstWeekday,DX

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
GET_FIRST_WEEKDAY ENDP

; 从 year、month 读取参数，将天数写入 daysInMonth。
GET_MONTH_DAYS PROC NEAR
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

    MOV SI,month
    DEC SI           ; 月份1～12转成下标0～11

    XOR AX,AX
    MOV AL,monthDays[SI]  ; 读取这个月的常规天数
    MOV daysInMonth,AX

    CMP month,2
    JNE MONTH_DAYS_DONE         ; 其他月份直接使用表里的天数
    
    MOV AX,year
    XOR DX,DX
    MOV BX,400
    DIV BX
    CMP DX,0
    JE IS_LEAP            ; 能被400整除，是闰年

    MOV AX,year
    XOR DX,DX
    MOV BX,100
    DIV BX
    CMP DX,0
    JE MONTH_DAYS_DONE          ; 能被100整除但不能被400整除，是平年

    MOV AX,year
    XOR DX,DX
    MOV BX,4
    DIV BX
    CMP DX,0
    JNE MONTH_DAYS_DONE         ; 不能被4整除，是平年
IS_LEAP:
    MOV daysInMonth,29

MONTH_DAYS_DONE:
    POP SI
    POP DX
    POP BX
    POP AX
    RET
GET_MONTH_DAYS ENDP


; BX=下限，CX=上限，AX 返回数值，CF=1 表示错误。
READ_NUMBER PROC NEAR
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP
    XOR SI,SI
    XOR BP,BP
READ_NUMBER_LOOP:
    MOV AH,01H
    INT 21H
    CMP AL,13
    JE READ_NUMBER_END
    CMP AL,'0'
    JB READ_NUMBER_BAD
    CMP AL,'9'
    JA READ_NUMBER_BAD
    SUB AL,'0'
    XOR AH,AH
    MOV DI,AX
    CMP SI,6553
    JA READ_NUMBER_BAD
    MOV AX,SI
    MOV DX,10
    MUL DX
    ADD AX,DI
    JC READ_NUMBER_BAD
    CMP AX,CX
    JA READ_NUMBER_BAD
    MOV SI,AX
    INC BP
    JMP READ_NUMBER_LOOP
READ_NUMBER_END:
    CMP BP,0
    JE READ_NUMBER_BAD
    CMP SI,BX
    JB READ_NUMBER_BAD
    MOV AX,SI
    CLC
    JMP SHORT READ_NUMBER_RETURN
READ_NUMBER_BAD:
    STC
READ_NUMBER_RETURN:
    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    RET
READ_NUMBER ENDP

; 第二个代码段。FAR 过程由 CALL/RETF 保存、恢复 CS 和 IP。
.CODE DISPLAY_CODE
ASSUME CS:DISPLAY_CODE
PRINT_HEADER PROC FAR
    PUSH AX
    PUSH DX

    MOV DX,OFFSET weekHeader
    MOV AH,09H
    INT 21H

    POP DX
    POP AX
    RET
PRINT_HEADER ENDP
NEW_LINE PROC FAR
    PUSH AX
    PUSH DX

    MOV AH,02H
    MOV DL,13      ; 把光标移到行首
    INT 21H
    MOV DL,10      ; 把光标移到下一行
    INT 21H

    POP DX
    POP AX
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

END START
