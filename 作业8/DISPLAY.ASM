PUBLIC DISPLAY_TABLE

TABLE_SEG SEGMENT PARA PUBLIC 'DATA'
    EXTRN records:BYTE
TABLE_SEG ENDS

CODE_SEG SEGMENT PARA PUBLIC 'CODE'
    ASSUME CS:CODE_SEG,ES:TABLE_SEG

DISPLAY_TABLE PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV SI,OFFSET records
    MOV BX,21            ; BX 控制行数

DISPLAY_ROW:
    MOV DI,SI            ; DI 临时遍历年份，SI 保持为本行起点
    MOV CX,4

PRINT_YEAR:
    MOV DL,ES:[DI]
    MOV AH,02H
    INT 21H
    INC DI
    LOOP PRINT_YEAR

    CALL NEXT_COLUMN

    MOV AX,ES:[SI+5]
    MOV DX,ES:[SI+7]
    CALL PRINT_U32       ; 输出 32 位总收入
    CALL NEXT_COLUMN

    MOV AX,ES:[SI+0AH]
    XOR DX,DX
    CALL PRINT_U32       ; 输出雇员数
    CALL NEXT_COLUMN

    MOV AX,ES:[SI+0DH]
    XOR DX,DX
    CALL PRINT_U32       ; 输出人均收入
    CALL NEW_LINE

    ADD SI,16            ; 转到下一条记录
    DEC BX
    JNZ DISPLAY_ROW

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DISPLAY_TABLE ENDP

PRINT_U32 PROC NEAR
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV BX,10
    XOR CX,CX          ; 记录十进制数字个数

SPLIT_U32:
    MOV SI,AX          ; 暂存原数的低16位
    MOV AX,DX          ; 先处理高16位
    XOR DX,DX
    DIV BX             ; 高位/10
    MOV DI,AX          ; DI保存商的高16位

    MOV AX,SI          ; DX保留上次除法的余数
    DIV BX             ; 余数：原低位，再除以10
                       ; AX是商的低16位，DX是最终余数

    PUSH DX            ; 保存当前十进制的个位
    INC CX
    MOV DX,DI          ; DX:AX 组成完整的商

    MOV SI,AX
    OR SI,DX
    JNZ SPLIT_U32      ; 商非零，继续拆位

OUTPUT_U32:
    POP DX
    ADD DL,'0'
    MOV AH,02H
    INT 21H
    LOOP OUTPUT_U32

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_U32 ENDP

NEXT_COLUMN PROC NEAR
    PUSH AX
    PUSH DX

    MOV AH,02H
    MOV DL,09H
    INT 21H
    INT 21H              ; 两次制表，进入下一个 16 字符列

    POP DX
    POP AX
    RET
NEXT_COLUMN ENDP

NEW_LINE PROC NEAR
    PUSH AX
    PUSH DX

    MOV AH,02H
    MOV DL,13
    INT 21H
    MOV DL,10
    INT 21H

    POP DX
    POP AX
    RET
NEW_LINE ENDP

CODE_SEG ENDS
END
