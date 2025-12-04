; PTR Use Case, move smaller to larger
.data
wordList WORD 5678h, 1234h
.code
mov eax, DWORD PTR wordList ; EAX = 12345678h

; PTR Use Case, move larger to smaller
.data
myDouble DWORD 12345678h
.code 
mov ax, WORD PTR myDouble ; AX = 5678h
mov ax, WORD PTR [myDouble+2] ; AX = 1234h
mov bl, BYTE PTR myDouble ; BL = 78h

; TYPE (return size of variable) Use Case
var1 BYTE 20h
var2 WORD 1000h
var3 DWORD ?
var4 BYTE 10, 20, 30, 40, 50
msg BYTE "File not found", 0
.code
mov ax, type var1 ; AX = 0001
mov ax, type var2 ; AX = 0002
mov ax, type var3 ; AX = 0004
mov ax, type var4 ; AX = 0001
mov ax, type msg  ; AX = 0001

; LENGTHOF (return number of elements in array) Use Case
.data
byte1 BYTE 10,20,30
array1 WORD 30 DUP(?),0,0
array2 WORD 5 DUP(3 DUP(?))
array3 DWORD 1,2,3,4
digitStr BYTE "12345678",0
LENGTHOF byte1 returns 3
LENGTHOF array1 returns 30+2
LENGTHOF array2 returns 5*3
LENGTHOF array3 returns 4
LENGTHOF digitStr returns 9

; SIZEOF (return total size in bytes of variable) Use Case
.data
intArray WORD 32 DUP(0)
.code
mov eax,SIZEOF intArray ; returns 64 = 32 * 2

; Enter & Leave
.code
main PROC
    push    5
    push    3
    call    AddTwoNumbers

    exit
main ENDP

AddTwoNumbers PROC
    ENTER 4, 0            ; create local space of 4 bytes

    ; stack frame after ENTER:
    ; EBP+8  → a
    ; EBP+12 → b
    ; EBP-4  → local variable (DWORD)

    ; localVar = a + b
    mov     eax, [ebp+8]      ; EAX = a
    add     eax, [ebp+12]     ; EAX = a + b
    mov     [ebp-4], eax      ; store into local variable

    mov     edx, OFFSET msg
    call    WriteString
    mov     eax, [ebp-4]
    call    WriteInt
    call    CrLf

    LEAVE                     ; equivalent to: mov esp, ebp / pop ebp
    ret     8
AddTwoNumbers ENDP

; Local Variable using sub esp, 8
.code
main PROC
    push    7          ; argument b
    push    4          ; argument a
    call    AddNums

    exit
main ENDP

AddNums PROC
    push    ebp
    mov     ebp, esp
    sub     esp, 8        ; create 2 local DWORDs

    ; Stack frame:
    ; EBP+8  = a
    ; EBP+12 = b
    ; EBP-4  = local1 (DWORD)
    ; EBP-8  = local2 (DWORD)

    ; local1 = a + b
    mov     eax, [ebp+8]      ; eax = a
    add     eax, [ebp+12]     ; eax = a + b
    mov     [ebp-4], eax      ; local1 = result

    ; local2 = local1 * 2
    mov     eax, [ebp-4]
    shl     eax, 1
    mov     [ebp-8], eax      ; local2 = result * 2

    ; print local2
    mov     edx, OFFSET msg
    call    WriteString

    mov     eax, [ebp-8]
    call    WriteInt
    call    CrLf

    mov     esp, ebp          ; destroy local variables
    pop     ebp
    ret     8                 ; clean arguments
AddNums ENDP

; Local Directive
INCLUDE Irvine32.inc
; Usman Abdullah 24k0568

.data
msg BYTE "Local Count = ",0

.code
main PROC
    push 10             ; argument n
    call ExampleProc

    exit
main ENDP

ExampleProc PROC
    LOCAL count:DWORD, flag:BYTE, temp:WORD

    ; After LOCAL, MASM internally creates:
    ; push ebp
    ; mov  ebp, esp
    ; sub  esp, <size>
    ;
    ; And gives symbolic names:
    ; count → [ebp - X]
    ; flag  → [ebp - Y]
    ; temp  → [ebp - Z]

    mov     eax, [ebp+8]   ; eax = n
    mov     count, eax     ; store n into local 'count'

    mov     flag, 1

    mov     temp, 1234h

    mov     edx, OFFSET msg
    call    WriteString

    mov     eax, count
    call    WriteInt
    call    CrLf

    ret     4       ; remove parameter
ExampleProc ENDP

END main

; INVOKE + PROTO Directive
.data
msg BYTE "Sum = ",0

AddNums PROTO a:DWORD, b:DWORD

.code
main PROC
    INVOKE AddNums, 7, 5      ; call using INVOKE

    exit
main ENDP

AddNums PROC a:DWORD, b:DWORD
    push    ebp
    mov     ebp, esp

    ; eax = a + b
    mov     eax, a
    add     eax, b

    ; print
    mov     edx, OFFSET msg
    call    WriteString

    call    WriteInt
    call    CrLf

    mov     esp, ebp
    pop     ebp
    ret     8
AddNums ENDP

; PTR PROC
MultiplyElement PROC num:DWORD, pArr:DWORD PTR
    push ebp
    mov  ebp, esp

    mov eax, num            ; multiplier

    mov edx, pArr           ; get pointer
    mov ecx, [edx]          ; read DWORD from array pointer
    imul eax, ecx           ; multiply

    pop ebp
    ret
MultiplyElement ENDP

; MOVSB REP 
.data
src BYTE 'H','e','l','l','o',0
dest BYTE 5 DUP(0)

.code
main PROC
    mov esi, OFFSET src      ; source address
    mov edi, OFFSET dest     ; destination address
    mov cx, 5                ; number of bytes to copy
    cld                      ; clear DF → forward direction
    rep movsb                ; repeat MOVSB CX times

    exit
main ENDP

; CMPSB REP
.code
main PROC
    mov esi, OFFSET str1     ; source
    mov edi, OFFSET str2     ; destination
    mov cx, 5                ; number of bytes to compare
    cld                      ; forward direction

    repe cmpsb               ; repeat compare while equal and CX>0

    ; check if strings were equal
    ; after REPE CMPSB:
    ; ZF=1 → last compared bytes equal → strings are equal
    ; ZF=0 → mismatch occurred
    jne NotEqual

    mov edx, OFFSET str1
    call WriteString
    call CrLf
    jmp Done

NotEqual:
    mov edx, OFFSET str2
    call WriteString
    call CrLf

Done:
    exit
main ENDP

; SCASB REP
.data
str BYTE 'HELLO',0
ch  BYTE 'L'

.code
main PROC
    mov edi, OFFSET str      ; string address
    mov al, ch              ; byte to search
    mov cx, 5               ; number of bytes to scan
    cld                      ; forward direction

    repne scasb             ; repeat until AL = [EDI] or CX=0

    ; check if character found
    ; after REPNE SCASB:
    ; ZF=0 → no match found
    ; ZF=1 → match found

    jz Found
    mov edx, OFFSET str
    call WriteString
    call CrLf
    jmp Done

Found:
    mov edx, OFFSET str
    call WriteString
    call CrLf

Done:
    exit
main ENDP

; STOSB REP
.data
arr BYTE 5 DUP(0)     ; destination array

.code
main PROC
    mov edi, OFFSET arr   ; destination address
    mov al, 'A'           ; value to store
    mov cx, 5             ; number of bytes
    cld                    ; forward direction

    rep stosb             ; store AL into arr[0..4]

    ; print array
    mov edx, OFFSET arr
    call WriteString
    call CrLf

    exit
main ENDP

; LODSB
.data
src BYTE 'HELLO',0

.code
main PROC
    mov esi, OFFSET src     ; source array
    mov cx, 5               ; number of bytes to process
    cld                      ; forward direction

ProcessLoop:
    lodsb                   ; load [ESI] → AL
    call WriteChar           ; print AL
    loop ProcessLoop         ; decrement CX and loop

    call CrLf
    exit
main ENDP

; STR_COMPARE
.data
str1 BYTE "HELLO",0
str2 BYTE "HELLO",0
str3 BYTE "WORLD",0

.code
main PROC
    mov esi, OFFSET str1
    mov edi, OFFSET str2
    cld
CompareStrings:
    mov al, [esi]
    mov bl, [edi]
    cmp al, bl
    jne NotEqual
    cmp al, 0
    je Equal
    inc esi
    inc edi
    jmp CompareStrings

NotEqual:
    mov edx, OFFSET str3
    call WriteString
    call CrLf
    jmp Done

Equal:
    mov edx, OFFSET str1
    call WriteString
    call CrLf

Done:
    exit
main ENDP

; STR_TRIM
.data
str BYTE "   HELLO",0

.code
main PROC
    mov esi, OFFSET str
    cld

TrimLoop:
    mov al, [esi]
    cmp al, ' '
    jne DoneTrim
    inc esi
    jmp TrimLoop

DoneTrim:
    ; ESI now points to first non-space character
    mov edx, esi
    call WriteString
    call CrLf

    exit
main ENDP

; STR_CPY
.data
src BYTE "HELLO",0
dest BYTE 20 DUP(0)

.code
main PROC
    mov esi, OFFSET src
    mov edi, OFFSET dest
    cld

CopyLoop:
    lodsb          ; load byte from src → AL
    stosb          ; store AL → dest
    cmp al, 0
    jne CopyLoop

    ; print copied string
    mov edx, OFFSET dest
    call WriteString
    call CrLf

    exit
main ENDP

; STR_LENGTH
.data
str BYTE "HELLO",0
len DWORD ?

.code
main PROC
    mov esi, OFFSET str
    mov ecx, 0             ; counter
cld
LengthLoop:
    lodsb
    cmp al, 0
    je DoneLength
    inc ecx
    jmp LengthLoop

DoneLength:
    mov len, ecx
    ; print length
    mov eax, len
    call WriteInt
    call CrLf
    exit
main ENDP

; STR_UCASE
.data
str BYTE "HeLLo WoRLd!",0   ; string to convert

.code
main PROC
    mov esi, OFFSET str    ; point to string
    cld                    ; forward direction

UpperLoop:
    lodsb                  ; load byte from [ESI] → AL
    cmp al, 0
    je DoneUpper           ; end of string

    cmp al, 'a'
    jb Skip                ; if < 'a', skip
    cmp al, 'z'
    ja Skip                ; if > 'z', skip
    sub al, 20h            ; convert to uppercase ('a'-'A' = 32 = 20h)

Skip:
    dec esi                ; move ESI back, because LODSB increments
    mov [esi], al          ; store converted byte back
    inc esi                ; restore ESI
    jmp UpperLoop

DoneUpper:
    mov edx, OFFSET str
    call WriteString
    call CrLf

    exit
main ENDP

; 2D ARRAY
.data
; 3 rows × 5 columns
tableB BYTE 10h, 20h, 30h, 40h, 50h
       BYTE 60h, 70h, 80h, 90h, 0A0h
       BYTE 0B0h, 0C0h, 0D0h, 0E0h, 0F0h

Rowsize  EQU ($ - tableB) / 3  ; bytes per row

.code
main PROC
    ; Access element at row 1, column 2 (zero-based)
    mov ebx, OFFSET tableB       ; base of array
    mov eax, 1                   ; row index
    imul eax, Rowsize             ; row offset
    add ebx, eax                  ; EBX now points to start of row

    mov esi, 2                   ; column index
    add ebx, esi                  ; EBX + column index → exact element

    mov al, [ebx]                 ; load element into AL
    call WriteHex                 ; print in hex
    call CrLf

    exit
main ENDP

; Bubble Sort
.data
arr DWORD 5, 3, 8, 1, 4       ; array to sort
n   DWORD 5                    ; number of elements

.code
main PROC
    mov ecx, n                 ; outer loop counter (i)
    dec ecx                     ; i = n-1

OuterLoop:
    push ecx                    ; save outer counter
    mov ecx, n
    dec ecx
    mov ebx, 0                  ; inner index j

InnerLoop:
    mov eax, arr[ebx*4]         ; eax = arr[j]
    mov edx, arr[ebx*4 + 4]     ; edx = arr[j+1]
    cmp eax, edx
    jbe NoSwap                  ; if arr[j] <= arr[j+1], no swap

    ; Swap arr[j] and arr[j+1]
    mov arr[ebx*4], edx
    mov arr[ebx*4 + 4], eax

NoSwap:
    inc ebx
    cmp ebx, ecx
    jl InnerLoop                ; loop j = 0 to n-i-2

    pop ecx                      ; restore outer counter
    dec ecx
    jge OuterLoop                ; loop i = n-2 down to 0

    ; Print sorted array
    mov ecx, n
    mov ebx, 0

PrintLoop:
    mov eax, arr[ebx*4]
    call WriteInt
    call CrLf
    inc ebx
    loop PrintLoop

    exit
main ENDP