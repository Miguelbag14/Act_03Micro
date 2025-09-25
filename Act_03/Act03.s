			area constantes, data, readonly
;--- Areas de variable y puertos ---
RCC_APB2ENR 	equ	0x40021018						;dirección del registro reloj
GPIOA_CRL		equ	0x40010800						;dirección de registro para configuración de puerto A
GPIOA_IDR		equ	0x40010808						;dirección de registro de datos de entrada del puerto A
GPIOC_CRH		equ	0x40011004						;registro para configuración de puerto C
GPIOC_ODR		equ 0x4001100C						;Puerto de salida del puerto C

SRAM_NUMALEATORIOS	equ	0x20000100					; Dirección de inicio para almacenar los 100 números
SRAM_BANDERA	equ	0x200000F0						; Dirección para la bandera que indica si los números se generaron
SRAM_INICIO	    equ	0x200000F4						; Dirección donde se guadaran los numeros
;--- AREA DE PROGRAMA ---
			area PROGRAMA, code, readonly 	; area de código de solo lectura
			entry
			export __main

__main
	ldr r0, =0x00000014		;guarda el valor que nos da el inicio de el reloj
	ldr r1, =RCC_APB2ENR
	str r0, [r1]			; Almacena el valor para habilitar ambos relojes

	ldr r0, =0x44444444		; Valor para configurar pines como entrada flotante
	ldr r1, =GPIOA_CRL		; r1 apunta al registro de configuración del Puerto A (parte baja)
	str r0, [r1]			; hace que en el registro de memoria de los pines les de la instrucciona para que sean inputs

	ldr r0, =0x44344444		; Valor para configurar PC13 como salida push-pull
	ldr r1, =GPIOC_CRH		; r1 apunta al registro de configuración del Puerto C
	str r0, [r1]

	ldr r0, =SRAM_BANDERA ; nos da un direccion para guardar los balores de la bandera
	mov r1, #0
	str r1, [r0]			; flag = 0

	ldr r0, =SRAM_INICIO
	ldr r1, =14022004		; LUGAR INICIAL PARA LOS NUMERO PSEUDOALEATORIOS
	str r1, [r0]
;BUCLE DONDE SE PONEN LAS COMPARACIONES
ciclo
	ldr r1, =GPIOA_IDR		; r1 apunta al registro de entrada del Puerto A
	ldr r0, [r1]			; r0 = valor leído de los pines de entrada
	and r0, r0, #0x03		; mascara para que el valor para aislar solo los bits 0 y 1

	cmp r0, #0x01
	bne comprobar_mostrar	; Si NO es 0x01, salta a la siguiente comprobación

	; --- INICIO DEL CÓDIGO DE GENERACIÓN ---
	ldr r0, =0x00000000      ; 3. Encender el LED
	ldr r1, =GPIOC_ODR
	str r0, [r1]

	ldr r2, =SRAM_NUMALEATORIOS ; r2 = Puntero a la dirección de memoria donde se guardarán los números
	mov r3, #100			 ; r3 = Contador para los 100 números
gen_loop
	bl numeros_aleatorios
	str r0, [r2]
	add r2, r2, #4
	subs r3, r3, #1
	bne gen_loop

	ldr r0, =SRAM_BANDERA
	mov r1, #1
	str r1, [r0]
	b ciclo					; Volver al bucle principal a esperar otra entrada


comprobar_mostrar
	cmp r0, #0x02
	bne accion_defecto		; Si NO es 0x02, salta al caso por defecto

	; --- INICIO DEL CÓDIGO DE MOSTRAR ---
	ldr r1, =SRAM_BANDERA
	ldr r0, [r1]
	cmp r0, #1
	bne bandera_no_lista

	ldr r0, =0x00000000		; Encender el LED
	ldr r1, =GPIOC_ODR
	str r0, [r1]
	b ciclo
bandera_no_lista
	ldr r0, =0x00002000		; Valor para poner en ALTO el pin PC13 (Apaga el LED)
	ldr r1, =GPIOC_ODR
	str r0, [r1]
	b ciclo					; Volver al bucle principal a esperar otra entrada
	

accion_defecto
	; --- INICIO DEL CÓDIGO POR DEFECTO ---
	ldr r0, =0x00002000		; Valor para poner en ALTO el pin PC13 (Apaga el LED)
	ldr r1, =GPIOC_ODR
	str r0, [r1]
	b ciclo

numeros_aleatorios
	push {r1-r2}
	ldr r1, =SRAM_INICIO
	ldr r0, [r1]
	ldr r2, =777
	mul r0, r2, r0
	ldr r2, =1013904223
	add r0, r0, r2
	str r0, [r1]
	pop {r1-r2}
	bx lr
;--- FIN DEL PROGRAMA ---
	end