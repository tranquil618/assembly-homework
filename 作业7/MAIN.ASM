.MODEL MEDIUM
INCLUDE MACROS.ASM
 .STACK 1000H
; 这些变量在本文件定义，PUBLIC 允许其他 OBJ 引用。
PUBLIC year,month,monthDays,daysInMonth,firstWeekday,weekHeader,monthNames
; 这里仅声明过程名称与类型，定义分别位于其他源文件。
EXTRN READ_NUMBER:NEAR,GET_MONTH_DAYS:NEAR,GET_FIRST_WEEKDAY:NEAR
EXTRN PRINT_STRING:FAR,NEW_LINE:FAR,PRINT_TITLE:FAR
EXTRN PRINT_HEADER:FAR,PRINT_PADDING:FAR,PRINT_DATES:FAR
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

.CODE CAL_CODE
ASSUME CS:CAL_CODE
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
END START
