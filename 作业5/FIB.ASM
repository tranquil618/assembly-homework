.MODEL SMALL
.STACK 1000H

DIGITS EQU 21

.DATA
    prompt DB 'Please input n (1-100): $'
    badInput DB 'Invalid input.',13,10,'$'
    newline DB 13,10,'$'
    inputBuf DB 16,0,16 DUP (0)
    ; 每项存 21 个十进制数位，最低位在前。F(0)、F(1) 预先填好。
    values DB DIGITS DUP (0),1,(DIGITS-1) DUP (0),99*DIGITS DUP (0)
    ready DB 1,1,99 DUP (0)

.CODE
START:
    MOV AX,@DATA
    MOV DS,AX

    MOV DX,OFFSET prompt
    MOV AH,09H
    INT 21H
    CALL READ_N
    JC INPUT_ERROR
    CALL FIB
    CALL PRINT_FIB
    MOV AX,4C00H
    INT 21H

INPUT_ERROR:
    MOV DX,OFFSET badInput
    MOV AH,09H
    INT 21H
    MOV AX,4C01H
    INT 21H

; DOS 0Ah 读取整行。成功时 AX=n、CF=0，失败时 CF=1。
READ_N PROC NEAR
    MOV DX,OFFSET inputBuf
    MOV AH,0AH
    INT 21H
    MOV DX,OFFSET newline
    MOV AH,09H
    INT 21H

    XOR CH,CH
    MOV CL,inputBuf[1]
    JCXZ READ_BAD
    CMP CX,3
    JA READ_BAD
    MOV SI,OFFSET inputBuf+2
    MOV BX,10
    XOR AX,AX
READ_DIGIT:
    MOV DL,[SI]
    SUB DL,'0'
    CMP DL,9
    JA READ_BAD
    MOV DH,0
    MOV DI,DX
    MUL BX
    ADD AX,DI
    CMP AX,100
    JA READ_BAD
    INC SI
    LOOP READ_DIGIT
    OR AX,AX
    JZ READ_BAD
    CLC
    RET
READ_BAD:
    STC
    RET
READ_N ENDP

; AX=n，返回 DS:SI 指向 F(n) 的数位。保护调用者的 BX 和 DI。
FIB PROC NEAR
    PUSH BX
    PUSH DI
    MOV BX,AX
    CMP ready[BX],0
    JNE FIB_CACHED

    DEC AX
    CALL FIB
    PUSH SI                  ; 暂存 F(n-1) 的地址
    MOV AX,BX
    SUB AX,2
    CALL FIB                 ; SI 指向 F(n-2)
    POP DI                   ; DI 指向 F(n-1)

    MOV ready[BX],1
    MOV AX,BX
    MOV CX,DIGITS
    MUL CX
    MOV BX,OFFSET values
    ADD BX,AX                ; BX 指向 F(n) 的存储位置
    XOR AH,AH                ; AH 保存十进制进位
FIB_ADD:
    MOV AL,[SI]
    ADD AL,[DI]
    ADD AL,AH
    MOV AH,0
    CMP AL,10
    JB FIB_STORE
    SUB AL,10
    INC AH
FIB_STORE:
    MOV [BX],AL
    INC SI
    INC DI
    INC BX
    LOOP FIB_ADD
    SUB BX,DIGITS
    MOV SI,BX
    JMP SHORT FIB_DONE

FIB_CACHED:
    MOV CX,DIGITS
    MUL CX
    MOV SI,OFFSET values
    ADD SI,AX
FIB_DONE:
    POP DI
    POP BX
    RET
FIB ENDP

; 从最高位向低位输出，略过开头的零，至少输出一位。
PRINT_FIB PROC NEAR
    ADD SI,DIGITS-1
    MOV CX,DIGITS
PRINT_SKIP:
    CMP CX,1
    JE PRINT_DIGIT
    CMP BYTE PTR [SI],0
    JNE PRINT_DIGIT
    DEC SI
    DEC CX
    JMP SHORT PRINT_SKIP
PRINT_DIGIT:
    MOV DL,[SI]
    ADD DL,'0'
    MOV AH,02H
    INT 21H
    DEC SI
    LOOP PRINT_DIGIT
    MOV DX,OFFSET newline
    MOV AH,09H
    INT 21H
    RET
PRINT_FIB ENDP

END START
