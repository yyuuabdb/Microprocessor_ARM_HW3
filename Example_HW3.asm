
	.cdecls C, LIST, "Compiler.h"
;------------------------------------------------
;		.data
;------------------------------------------------
GPIO_BASE			.equ	0x40000000
NVIC_BASE			.equ	0xe0000000
RCGCGPIO			.equ	0x608
GPIOHBCTL			.equ	0x06C
GPIODIR				.equ	0x400
GPIOAFSEL			.equ	0x420
GPIOPUR				.equ	0x510
GPIODEN				.equ	0x51C
GPIOAMSEL			.equ	0x528
GPIOPCTL			.equ	0x52C
GPIOLOCK			.equ	0x520
GPIOCR				.equ	0x524

RCGCUART            .equ    0x618
UARTCTL             .equ    0x030
UART0_BASE          .equ    0xC000
UARTIBRD            .equ    0x024
UARTFBRD            .equ    0x028
UARTLCRH            .equ    0x02C
UARTFR				.equ    0x018
UARTDR				.equ    0x000

RCGC2				.equ    0x108
DR8R				.equ    0x508

GPIODATA			.equ	0x000
EN3					.equ	0x10C
GPIOIM				.equ	0x410
GPIOICR				.equ	0x41C

SW_ON			    .equ	0x1E
SW_OFF				.equ	0x1D
SW_SLOW             .equ    0x1B
SW_FAST             .equ    0x17
SW_RESET            .equ    0x0F
;--------------------------------------------------
             .text                           ; Program Start
             .global RESET                   ; Define entry point
             .align	4
			 .sect ".text"

			 .global UART_Init
             .global Switch_Init
             .global Switch_Input
             .global LED_Init
             .global LED_On
             .global LED_Off
             .global Blink_slow
             .global Blink_fast
	         .global num_1
     	     .global num_3

;------------------------------------------------
;			switch initializition
;------------------------------------------------

UART_Init:
		mov r0, #GPIO_BASE ;RCGCUART module 0 -> enable
		mov r1, #0xFE000
		add r1, r1, r0
		mov r0, #RCGCUART
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x01 ;Enable UART module 0
		str r0, [r1]
		nop
		nop

		mov r0, #GPIO_BASE ;RCGCGPIO PortA -> enable
		mov r1, #0xFE000
		add r1, r1, r0
		mov r0, #RCGCGPIO
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x01 ;Enable PortA
		str r0, [r1]
		nop
		nop

		mov r0, #GPIO_BASE ;GPIOAFSEL -> Peripheral Signal
		mov r1, #0x4000
		add r1, r1, r0
		mov r0, #GPIOAFSEL
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x03 ;PA0, PA1 -> Peripheral Signal
		str r0, [r1]

		mov r0, #GPIO_BASE ;GPIOPCTL -> Use U0Rx, U0Tx
		mov r1, #0x4000
		add r1, r1, r0
		mov r0, #GPIOPCTL
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x11 ;0x10 for PA1, 0x01 for PA0
		str r0, [r1]

		mov r0, #GPIO_BASE ;GPIODEN -> Enable
		mov r1, #0x4000
		add r1, r1, r0
		mov r0, #GPIODEN
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x03 ;Enable PA0, PA1
		str r0, [r1]

		mov r0, #GPIO_BASE ;GPIOAMSEL -> Disable
		mov r1, #0x4000
		add r1, r1, r0
		mov r0, #GPIOAMSEL
		add r1, r1, r0

		ldr r0, [r1]
		bic r0, r0, #0x03 ;Disable PA0, PA1
		str r0, [r1]

		mov r0, #GPIO_BASE ;UARTCTL -> Disable
		mov r1, #UART0_BASE
		add r1, r1, r0
		mov r0, #UARTCTL
		add r1, r1, r0

		ldr r0, [r1]
		bic r0, r0, #0x01 ;Disable UART0
		str r0, [r1]

		mov r0, #GPIO_BASE ;UARTIBRD -> Set Integer BaudRate
		mov r1, #UART0_BASE
		add r1, r1, r0
		mov r0, #UARTIBRD
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x08 ;Calculate Integer BaudRate and Set
		str r0, [r1]

		mov r0, #GPIO_BASE ;UARTFBRD -> Set Float BaudRate
		mov r1, #UART0_BASE
		add r1, r1, r0
		mov r0, #UARTFBRD
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x2C ;Calculate Float BaudRate and Set
		str r0, [r1]

		mov r0, #GPIO_BASE ;UARTLCRH -> Serial setting (8bit / No parity / 1 Stop-bit)
		mov r1, #UART0_BASE
		add r1, r1, r0
		mov r0, #UARTLCRH
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x60 ;{[6:5] = 0x3 (8bit)} + {[3] = 0x0 (1 Stop-bit)} + {[1] = 0x0 (No parity)} => 0x60
		str r0, [r1]


		mov r0, #GPIO_BASE ;UARTCTL -> Enable
		mov r1, #UART0_BASE
		add r1, r1, r0
		mov r0, #UARTCTL
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x01 ;Enable UART0
		orr r0, r0, #0x300 ;Enable Transmit & Recieve section
		str r0, [r1]

		;print LED MODE
		push {lr}
		mov r5, #'L'
		bl Print
		mov r5, #'E'
		bl Print
		mov r5, #'D'
		bl Print
		mov r5, #' '
		bl Print
		mov r5, #'M'
		bl Print
		mov r5, #'O'
		bl Print
		mov r5, #'D'
		bl Print
		mov r5, #'E'
		bl Print
		mov r5, #0x0A ;줄바꿈
		bl Print
		mov r5, #0x0D ;가장 앞줄로 이동
		bl Print
		pop {lr}
		bx lr

LED_Init:
		mov r0, #GPIO_BASE ;RCGC2 -> enable
		mov r1, #0xFE000
		add r1, r1, r0
		mov r0, #RCGC2
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x40 ;PG2 enable
		str r0, [r1]
		nop
		nop

		mov r0, #GPIO_BASE ;GPIODIR PG2 -> Output
		mov r1, #0x26000
		add r1, r1, r0
		mov r0, #GPIODIR
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x04 ;Set PG2 -> 1
		str r0, [r1]

		mov r0, #GPIO_BASE ;GPIOAFSEL -> 0 to use as GPIO
		mov r1, #0x26000
		add r1, r1, r0
		mov r0, #GPIOAFSEL
		add r1, r1, r0

		ldr r0, [r1]
		bic r0, r0, #0x04 ;Set PG2 GPIOAFSEL -> 0
		str r0, [r1]

		mov r0, #GPIO_BASE ;GPIODR8R -> 8mA
		mov r1, #0x26000
		add r1, r1, r0
		mov r0, #DR8R
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x04 ;Set PG2 GPIODR8R -> 1
		str r0, [r1]

		mov r0, #GPIO_BASE ;GPIODEN -> Enable
		mov r1, #0x26000
		add r1, r1, r0
		mov r0, #GPIODEN
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x04 ;Set PG2 GPIODEN -> 1 is enable
		str r0, [r1]

		bx lr

Switch_Init:
		mov r0, #GPIO_BASE	;RCGC : General-Purpose Input/Output Run Mode Clock Gating Control
		mov r1, #0xFE000
		add r1, r1, r0
		mov r0, #RCGCGPIO
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x800
		str r0, [r1]
		nop
		nop

		mov r0, #GPIO_BASE	;HBCTL : High-Performance Bus Control
		mov r1, #0xFE000
		add r1, r1, r0
		mov r0, #GPIOHBCTL
		add r1, r1, r0

		mov r0, #0x800
		str r0, [r1]
		nop
		nop

		mov r0, #GPIO_BASE	;DIR
		mov r1, #0x63000
		add r1, r1, r0
		mov r0, #GPIODIR
		add r1, r1, r0

		ldr r0, [r1]
		bic r0, r0, #0x1f
		str r0, [r1]

		mov r0, #GPIO_BASE	;AFSEL : Alternate Function Select
		mov r1, #0x63000
		add r1, r1, r0
		mov r0, #GPIOAFSEL
		add r1, r1, r0

		ldr r0, [r1]
		bic r0, r0, #0x1f
		str r0, [r1]

		mov r0, #GPIO_BASE	;PUR
		mov r1, #0x63000
		add r1, r1, r0
		mov r0, #GPIOPUR
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x1f
		str r0, [r1]

		mov r0, #GPIO_BASE	;DEN
		mov r1, #0x63000
		add r1, r1, r0
		mov r0, #GPIODEN
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x1f
		str r0, [r1]

		mov r0, #GPIO_BASE	;AMSEL : Analog Mode Select
		mov r1, #0x63000
		add r1, r1, r0
		mov r0, #GPIOAMSEL
		add r1, r1, r0

		mov r0, #0
		str r0, [r1]

		mov r0, #GPIO_BASE	;PCTL : Port Control
		mov r1, #0x63000
		add r1, r1, r0
		mov r0, #GPIOPCTL
		add r1, r1, r0

		ldr r0, [r1]
		orr r0, r0, #0x1f;#0x000f000f
		str r0, [r1]

		mov r0, #GPIO_BASE	;LOCK
		mov r1, #0x63000
		add r1, r1, r0
		mov r0, #GPIOLOCK
		add r1, r1, r0

		mov r0, #GPIO_BASE
		mov r2, #0xc400000
		add r2, r2, r0
		mov r0, #0xf4000
		add r2, r2, r0
		mov r0, #0x34b
		add r2, r2, r0

		ldr r0, [r1]
		orr r0, r0, r2
		str r0, [r1]

		mov r0, #GPIO_BASE	;CR
		mov r1, #0x63000
		add r1, r1, r0
		mov r0, #GPIOCR
		add r1, r1, r0

		ldr r0, [r1]
		mov r2, #0x00000000
		bic r0, r0, r2
		str r0, [r1]

		bx lr

Switch_Input:

		mov r5, #GPIO_BASE
		mov r1, #0x63000
		add r1, r1, r5
		mov r5, #0x7c
		add r1, r1, r5

		ldr r5, [r1]

DELAY:	MOVW r3,#0xffff

_DELAY_LOOP:
		CBZ r3,_DELAY_EXIT		;Compare and Branch on Zero
		sub r3,r3,#1
		B _DELAY_LOOP
_DELAY_EXIT:

		cmp r5, #SW_ON
		BEQ _on

		cmp r5, #SW_OFF
		BEQ _off

		cmp r5, #SW_SLOW
		BEQ _slow

		cmp r5, #SW_FAST
		BEQ _fast

		cmp r5, #SW_RESET
		BEQ _reset

		mov r1, #'A'
		b _EXIT

_on:
		push {lr}
		mov r5, #'-'
		bl Print
		mov r5, #'S'
		bl Print
		mov r5, #'W'
		bl Print
		mov r5, #' '
		bl Print
		mov r5, #'A'
		bl Print
		mov r5, #0x0A ;줄바꿈
		bl Print
		mov r5, #0x0D ;가장 앞줄로 이동
		bl Print
		pop {lr}
		mov r1, #'B'
		b _EXIT

_off:
		push {lr}
		mov r5, #'-'
		bl Print
		mov r5, #'S'
		bl Print
		mov r5, #'W'
		bl Print
		mov r5, #' '
		bl Print
		mov r5, #'B'
		bl Print
		mov r5, #0x0A ;줄바꿈
		bl Print
		mov r5, #0x0D ;가장 앞줄로 이동
		bl Print
		pop {lr}
		mov r1, #'C'
		b _EXIT

_slow:
		push {lr}
		mov r5, #'-'
		bl Print
		mov r5, #'S'
		bl Print
		mov r5, #'W'
		bl Print
		mov r5, #' '
		bl Print
		mov r5, #'C'
		bl Print
		mov r5, #0x0A ;줄바꿈
		bl Print
		mov r5, #0x0D ;가장 앞줄로 이동
		bl Print
		pop {lr}
		mov r1, #'D'
		b _EXIT

_fast:
		push {lr}
		mov r5, #'-'
		bl Print
		mov r5, #'S'
		bl Print
		mov r5, #'W'
		bl Print
		mov r5, #' '
		bl Print
		mov r5, #'D'
		bl Print
		mov r5, #0x0A ;줄바꿈
		bl Print
		mov r5, #0x0D ;가장 앞줄로 이동
		bl Print
		pop {lr}
		mov r1, #'E'
		b _EXIT

_reset:
		mov r1, #'F'
		b _EXIT

_EXIT:
		bx lr

num_1:
		mov r0, r1
		bx lr

num_3:
		mov r0, #'D'
		bx lr

Print:
		mov r0, #GPIO_BASE ;FIFO Buffer is full?
		mov r1, #UART0_BASE
		add r1, r1, r0
		mov r0, #UARTFR
		add r1, r1, r0

		ldr r0, [r1]
		and r0, r0, #0x20
		cmp r0, #0x20
		BEQ Print

		mov r0, #GPIO_BASE ;Write Date on UARTDR
		mov r1, #UART0_BASE
		add r1, r1, r0
		mov r0, #UARTDR
		add r1, r1, r0

		mov r0, r5 ;Print Char in r5
		str r0, [r1]
		bx lr

LED_On:
		mov r0, #GPIO_BASE
		mov r1, #0x26000
		add r1, r1, r0
		mov r0, #0x10
		add r1, r1, r0

		mov r0, #0x04
		str r0,[r1]
		bx lr

LED_Off:
		mov r0, #GPIO_BASE
		mov r1, #0x26000
		add r1, r1, r0
		mov r0, #0x10
		add r1, r1, r0

		mov r0, #0x00
		str r0,[r1]
		bx lr

Blink_slow:
		cmp r6, #0x0
		IT EQ
		MOVEQ r6, #0x05
		push {lr}
		bl LED_On
		pop {lr}

Delay_slow_on:
		mov r4, #0xffff
		mov r4, r4, LSL #0x05

Delay_slow_on_Loop:
		sub r4, r4, #0x01
		cmp r4, #0x00
		BEQ Turn_off_after_on_slow
		b Delay_slow_on_Loop

Turn_off_after_on_slow:
		push {lr}
		bl LED_Off
		pop {lr}

Delay_slow_off:
		mov r4, #0xffff
		mov r4, r4, LSL #0x05

Delay_slow_off_Loop:
		sub r4, r4, #0x01
		cmp r4, #0x00
		BEQ Check_5times_slow
		b Delay_slow_off_Loop

Check_5times_slow:
		sub r6, r6, #0x01
		cmp r6, #0x00
		BEQ _EXIT
		b Blink_slow

Blink_fast:
		cmp r6, #0x0
		IT EQ
		MOVEQ r6, #0x05
		push {lr}
		bl LED_On
		pop {lr}

Delay_fast_on:
		mov r4, #0xffff
		mov r4, r4, LSL #0x03

Delay_fast_on_Loop:
		sub r4, r4, #0x01
		cmp r4, #0x00
		BEQ Turn_off_after_on_fast
		b Delay_fast_on_Loop

Turn_off_after_on_fast:
		push {lr}
		bl LED_Off
		pop {lr}

Delay_slow_fast:
		mov r4, #0xffff
		mov r4, r4, LSL #0x03

Delay_fast_off_Loop:
		sub r4, r4, #0x01
		cmp r4, #0x00
		BEQ Check_5times_fast
		b Delay_fast_off_Loop

Check_5times_fast:
		sub r6, r6, #0x01
		cmp r6, #0x00
		BEQ _EXIT
		b Blink_fast

			.retain
			.retainrefs
