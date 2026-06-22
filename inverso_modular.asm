; inverso_modular.asm
; IC3101 Arquitectura de Computadoras - Proyecto 1
; Calcula el inverso multiplicativo modular
; usando el Algoritmo Extendido de Euclides.
;
; Estudiantes: Valeria Bermúdez Arias, 2025085804
;              Johana Jiménez Mata, 2025094199
;              María Paula Rodríguez Alfaro, 2025092122


OPTION CASEMAP:NONE

EXTERN printf : PROC
EXTERN scanf  : PROC
EXTERN exit   : PROC

PUBLIC main

.DATA
    fmt_bienvenida BYTE "=== Inverso Multiplicativo Modular ===", 13, 10
                   BYTE "Nota: p debe ser primo.", 13, 10
                   BYTE "      a no debe ser multiplo de p.", 13, 10, 13, 10, 0
    fmt_pedir_a    BYTE "Ingrese el entero a: ", 0
    fmt_pedir_p    BYTE "Ingrese el primo p: ", 0
    fmt_leer_int   BYTE "%lld", 0
    fmt_no_inverso BYTE 13, 10, "El numero no tiene inverso multiplicativo modular.", 13, 10, 0
    fmt_resultado  BYTE 13, 10, "El inverso de %lld modulo %lld es: %lld", 13, 10, 0

.CODE

; PROCEDIMIENTO: leer_entero
; Muestra un mensaje y lee un entero de 64 bits del usuario.
; Parametros por pila:
; [rbp+16] = puntero al string del mensaje
; [rbp+24] = puntero donde escribir el entero leido
; Retorno:
; No retorna por registros. Escribe en el puntero recibido.

leer_entero PROC
    push rbp
    mov  rbp, rsp

    ; 32 bytes de shadow space para printf/scanf.
    ; Luego de push rbp, RSP queda alineado a 16.
    sub  rsp, 32

    ; printf(mensaje)
    mov  rcx, QWORD PTR [rbp+16]
    call printf

    ; scanf("%lld", destino)
    mov  rcx, OFFSET fmt_leer_int
    mov  rdx, QWORD PTR [rbp+24]
    call scanf

    mov  rsp, rbp
    pop  rbp
    ret  16
leer_entero ENDP


; PROCEDIMIENTO: euclides_extendido
; Implementa el Algoritmo Extendido de Euclides.
; Parametros por pila:
; [rbp+16] = a (INT64)
; [rbp+24] = b (INT64)
; [rbp+32] = ptr d (donde guardar el mcd)
; [rbp+40] = ptr x (coeficiente de a)
; [rbp+48] = ptr y (coeficiente de b)
; Retorno:
; No retorna por registros. Escribe d, x, y en los punteros recibidos.
; Variables locales:
; [rbp- 8] = a_actual
; [rbp-16] = b_actual
; [rbp-24] = b0
; [rbp-32] = x1
; [rbp-40] = x2
; [rbp-48] = y1
; [rbp-56] = y2
; [rbp-64] = q
; [rbp-72] = r
; [rbp-80] = x_temp
; [rbp-88] = y_temp

euclides_extendido PROC
    push rbp
    mov  rbp, rsp

    ; 88 bytes de variables + 8 de relleno = 96, alineado a 16.
    sub  rsp, 96

    ; a_actual = a
    mov  rax, QWORD PTR [rbp+16]
    mov  QWORD PTR [rbp-8], rax

    ; b_actual = b
    mov  rax, QWORD PTR [rbp+24]
    mov  QWORD PTR [rbp-16], rax

    ; if b == 0
    cmp  QWORD PTR [rbp-16], 0
    jne  caso_b_no_cero

    ; d = a
    mov  r10, QWORD PTR [rbp+32]
    mov  rax, QWORD PTR [rbp-8]
    mov  QWORD PTR [r10], rax

    ; x = 1
    mov  r10, QWORD PTR [rbp+40]
    mov  QWORD PTR [r10], 1

    ; y = 0
    mov  r10, QWORD PTR [rbp+48]
    mov  QWORD PTR [r10], 0

    jmp  fin_euclides


caso_b_no_cero:
    ; b0 = b
    mov  rax, QWORD PTR [rbp-16]
    mov  QWORD PTR [rbp-24], rax

    ; x1 = 0, x2 = 1, y1 = 1, y2 = 0
    mov  QWORD PTR [rbp-32], 0
    mov  QWORD PTR [rbp-40], 1
    mov  QWORD PTR [rbp-48], 1
    mov  QWORD PTR [rbp-56], 0


ciclo_euclides:
    ; while b > 0
    cmp  QWORD PTR [rbp-16], 0
    jle  fin_ciclo_euclides

    ; q = cociente(a,b), r = residuo(a,b)
    mov  rax, QWORD PTR [rbp-8]
    cqo                           ; Convierte un valor de doble a cuadruple de palabra
    idiv QWORD PTR [rbp-16]

    mov  QWORD PTR [rbp-64], rax  ; q
    mov  QWORD PTR [rbp-72], rdx  ; r

    ; x_temp = x2 - q*x1
    mov  rax, QWORD PTR [rbp-64]  ; q
    imul rax, QWORD PTR [rbp-32]  ; q*x1
    mov  r10, QWORD PTR [rbp-40]  ; x2
    sub  r10, rax
    mov  QWORD PTR [rbp-80], r10

    ; y_temp = y2 - q*y1
    mov  rax, QWORD PTR [rbp-64]  ; q
    imul rax, QWORD PTR [rbp-48]  ; q*y1
    mov  r10, QWORD PTR [rbp-56]  ; y2
    sub  r10, rax
    mov  QWORD PTR [rbp-88], r10

    ; a = b
    mov  rax, QWORD PTR [rbp-16]
    mov  QWORD PTR [rbp-8], rax

    ; b = r
    mov  rax, QWORD PTR [rbp-72]
    mov  QWORD PTR [rbp-16], rax

    ; x2 = x1
    mov  rax, QWORD PTR [rbp-32]
    mov  QWORD PTR [rbp-40], rax

    ; x1 = x_temp
    mov  rax, QWORD PTR [rbp-80]
    mov  QWORD PTR [rbp-32], rax

    ; y2 = y1
    mov  rax, QWORD PTR [rbp-48]
    mov  QWORD PTR [rbp-56], rax

    ; y1 = y_temp
    mov  rax, QWORD PTR [rbp-88]
    mov  QWORD PTR [rbp-48], rax

    jmp  ciclo_euclides


fin_ciclo_euclides:
    ; d = a
    mov  r10, QWORD PTR [rbp+32]
    mov  rax, QWORD PTR [rbp-8]
    mov  QWORD PTR [r10], rax

    ; y = y2
    mov  r10, QWORD PTR [rbp+48]
    mov  rax, QWORD PTR [rbp-56]
    mov  QWORD PTR [r10], rax

    ; if x2 < 0 then x = x2 + b0 else x = x2
    mov  rax, QWORD PTR [rbp-40]
    cmp  rax, 0
    jge  guardar_x
    add  rax, QWORD PTR [rbp-24]

guardar_x:
    mov  r10, QWORD PTR [rbp+40]
    mov  QWORD PTR [r10], rax


fin_euclides:
    mov  rsp, rbp
    pop  rbp
    ret  40
euclides_extendido ENDP


; PROCEDIMIENTO: calcular_inverso
; Llama a euclides_extendido y determina si existe el inverso.
; Parametros por pila:
; [rbp+16] = a (INT64)
; [rbp+24] = p (INT64)
; [rbp+32] = ptr resultado (donde escribir inverso o -1)
; Retorno:
; No retorna por registros. Escribe en ptr resultado.
; Variables locales:
; [rbp- 8] = d
; [rbp-16] = x
; [rbp-24] = y

calcular_inverso PROC
    push rbp
    mov  rbp, rsp

    ; 24 bytes de variables + 8 de relleno = 32, alineado a 16.
    sub  rsp, 32

    ; Inicializar d, x, y
    mov  QWORD PTR [rbp-8],  0
    mov  QWORD PTR [rbp-16], 0
    mov  QWORD PTR [rbp-24], 0

    ; Llamar euclides_extendido(a, p, &d, &x, &y)
    ; Hay 5 parametros de 8 bytes. Se agrega 8 bytes de relleno
    ; para que RSP quede alineado antes del CALL.
    sub  rsp, 8

    lea  rax, [rbp-24]
    push rax                         ; 5to parametro: &y

    lea  rax, [rbp-16]
    push rax                         ; 4to parametro: &x

    lea  rax, [rbp-8]
    push rax                         ; 3er parametro: &d

    mov  rax, QWORD PTR [rbp+24]
    push rax                         ; 2do parametro: p

    mov  rax, QWORD PTR [rbp+16]
    push rax                         ; 1er parametro: a

    call euclides_extendido
    add  rsp, 8                      ; quitar relleno de alineacion

    ; if d != 1, no existe inverso
    mov  rax, QWORD PTR [rbp-8]
    cmp  rax, 1
    jne  inverso_no_existe

    ; resultado = x
    mov  rax, QWORD PTR [rbp-16]
    mov  r10, QWORD PTR [rbp+32]
    mov  QWORD PTR [r10], rax
    jmp  fin_calcular_inverso


inverso_no_existe:
    mov  r10, QWORD PTR [rbp+32]
    mov  QWORD PTR [r10], -1


fin_calcular_inverso:
    mov  rsp, rbp
    pop  rbp
    ret  24
calcular_inverso ENDP


; PROCEDIMIENTO: main
; Coordina la entrada, llamada al calculo y salida.
; No realiza el calculo matematico del inverso.

main PROC
    push rbp
    mov  rbp, rsp

    ; Variables locales:
    ; [rbp- 8] = a
    ; [rbp-16] = p
    ; [rbp-24] = resultado
    ;
    ; 24 bytes de variables + 8 relleno + 32 shadow = 64.
    sub  rsp, 64

    ; Mensaje de bienvenida (shadow space incluido en los 64 bytes reservados)
    mov  rcx, OFFSET fmt_bienvenida
    call printf

    ; leer_entero("Ingrese el entero a: ", &a)
    lea  rax, [rbp-8]
    push rax                         ; 2do parametro: &a

    mov  rax, OFFSET fmt_pedir_a
    push rax                         ; 1er parametro: prompt

    call leer_entero

    ; leer_entero("Ingrese el primo p: ", &p)
    lea  rax, [rbp-16]
    push rax                         ; 2do parametro: &p

    mov  rax, OFFSET fmt_pedir_p
    push rax                         ; 1er parametro: prompt

    call leer_entero

    ; calcular_inverso(a, p, &resultado)
    ; Hay 3 parametros de 8 bytes. Se agrega 8 bytes de relleno
    ; para que RSP quede alineado antes del CALL.
    sub  rsp, 8

    lea  rax, [rbp-24]
    push rax                         ; 3er parametro: &resultado

    mov  rax, QWORD PTR [rbp-16]
    push rax                         ; 2do parametro: p

    mov  rax, QWORD PTR [rbp-8]
    push rax                         ; 1er parametro: a

    call calcular_inverso
    add  rsp, 8                      ; quitar relleno de alineacion

    ; if resultado == -1 mostrar mensaje de no inverso
    mov  rax, QWORD PTR [rbp-24]
    cmp  rax, -1
    je   mostrar_no_inverso

    ; printf("El inverso de %lld modulo %lld es: %lld", a, p, resultado)
    ; El shadow space ya esta reservado en el stack frame de main.
    mov  rcx, OFFSET fmt_resultado
    mov  rdx, QWORD PTR [rbp-8]
    mov  r8,  QWORD PTR [rbp-16]
    mov  r9,  QWORD PTR [rbp-24]
    call printf
    jmp  salir_programa


mostrar_no_inverso:
    ; printf("El numero no tiene inverso multiplicativo modular.")
    mov  rcx, OFFSET fmt_no_inverso
    call printf


salir_programa:
    ; exit(0)
    xor  rcx, rcx
    call exit

main ENDP

END
