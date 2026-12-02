.686
.model flat, stdcall
.stack 4096

includelib ucrt.lib
includelib legacy_stdio_definitions.lib
includelib kernel32.lib

printf PROTO C, :DWORD, :VARARG
scanf  PROTO C, :DWORD, :VARARG
ExitProcess PROTO, dwExitCode:DWORD

.data
    menuMsg     BYTE 0Dh, 0Ah, "=== Assembly Calculator ===", 0Dh, 0Ah
                BYTE "1. Add (+)", 0Dh, 0Ah
                BYTE "2. Sub (-)", 0Dh, 0Ah
                BYTE "3. Mul (*)", 0Dh, 0Ah
                BYTE "4. Div (/)", 0Dh, 0Ah
                BYTE "0. Exit", 0Dh, 0Ah
                BYTE "Select menu: ", 0

    num1Msg     BYTE "Enter first number : ", 0
    num2Msg     BYTE "Enter second number: ", 0
    fmtInt      BYTE "%d", 0
    resFmt      BYTE "Result    : %d", 0Dh, 0Ah, 0
    remFmt      BYTE "Remainder : %d", 0Dh, 0Ah, 0
    zeroErrMsg  BYTE "Error: Cannot divide by zero!", 0Dh, 0Ah, 0
    menuErrMsg  BYTE "Error: Invalid menu number!", 0Dh, 0Ah, 0
    exitMsg     BYTE "Program terminated.", 0Dh, 0Ah, 0

    menu        SDWORD ?            ; 선택한 메뉴 번호
    num1        SDWORD ?            ; 첫 번째 정수
    num2        SDWORD ?            ; 두 번째 정수

.code
main PROC
MenuLoop:
    ; 1. 메뉴 출력 및 번호 입력
    INVOKE printf, OFFSET menuMsg
    INVOKE scanf, OFFSET fmtInt, OFFSET menu

    mov eax, menu

    ; 0 입력 시 종료
    cmp eax, 0
    je ExitProg

    ; 메뉴 번호가 1~4 범위를 벗어나면 오류 메시지 출력 (예외 처리)
    cmp eax, 1
    jl InvalidMenu
    cmp eax, 4
    jg InvalidMenu

    ; 2. 두 정수 입력 받기
    call GetNumbers

    ; 3. 선택한 메뉴에 맞춰 연산으로 분기
    mov eax, menu
    cmp eax, 1
    je DoAdd
    cmp eax, 2
    je DoSub
    cmp eax, 3
    je DoMul
    cmp eax, 4
    je DoDiv

DoAdd:
    mov eax, num1
    add eax, num2                   ; EAX = num1 + num2
    call PrintResult
    jmp MenuLoop

DoSub:
    mov eax, num1
    sub eax, num2                   ; EAX = num1 - num2
    call PrintResult
    jmp MenuLoop

DoMul:
    mov eax, num1
    imul eax, num2                  ; EAX = num1 * num2 (부호 있는 곱셈)
    call PrintResult
    jmp MenuLoop

DoDiv:
    ; 0으로 나누기 예외 처리
    mov ebx, num2
    cmp ebx, 0
    je DivByZero

    mov eax, num1
    cdq                             ; EAX의 부호를 EDX로 확장 (EDX:EAX 64비트)
    idiv ebx                        ; 몫 -> EAX, 나머지 -> EDX

    ; printf 호출 시 EDX가 덮어써지므로 나머지를 스택에 잠시 보관
    push edx
    call PrintResult                ; 몫(EAX) 먼저 출력

    pop eax                         ; 보관했던 나머지를 스택에서 꺼내기
    INVOKE printf, OFFSET remFmt, eax
    jmp MenuLoop

DivByZero:
    INVOKE printf, OFFSET zeroErrMsg
    jmp MenuLoop

InvalidMenu:
    INVOKE printf, OFFSET menuErrMsg
    jmp MenuLoop

ExitProg:
    INVOKE printf, OFFSET exitMsg
    INVOKE ExitProcess, 0
main ENDP

;---------------------------------------------------------
; GetNumbers 프로시저: 두 정수를 입력받아 num1, num2에 저장
;---------------------------------------------------------
GetNumbers PROC
    INVOKE printf, OFFSET num1Msg
    INVOKE scanf, OFFSET fmtInt, OFFSET num1

    INVOKE printf, OFFSET num2Msg
    INVOKE scanf, OFFSET fmtInt, OFFSET num2
    ret
GetNumbers ENDP

;---------------------------------------------------------
; PrintResult 프로시저: EAX에 담긴 결과를 출력
;---------------------------------------------------------
PrintResult PROC
    INVOKE printf, OFFSET resFmt, eax
    ret
PrintResult ENDP

END main