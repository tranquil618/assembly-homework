.MODEL MEDIUM
INCLUDE MACROS.ASM
PUBLIC GET_MONTH_DAYS,GET_FIRST_WEEKDAY
.DATA
EXTRN year:WORD,month:WORD,daysInMonth:WORD,firstWeekday:WORD
EXTRN monthDays:BYTE
.CODE CAL_CODE
ASSUME CS:CAL_CODE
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


END
