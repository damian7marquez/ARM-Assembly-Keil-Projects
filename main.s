;****************** main.s ***************
; Program written by:        DAVID ARANDA and Francisco Rivera
; Date Created: 3/7/2026
; Last Modified: 3/10/2026
; Brief description of the program: we are simplified a Delta circuit 
;	

		  

	   THUMB


SYSCTL_CPACR_R	EQU	0xE000ED88	; Coprocessor Access Control Register (CPACR)


		AREA myConstants, DATA, READONLY, ALIGN=2
Vs		EQU		100
Res0	EQU		5
Resa	EQU		36
Resb	EQU		24
Resc	EQU		12	

Res4	EQU		6
Res5	EQU		20

;FLOATING POINT CONSTANTS 
VS		DCFS	100
RES0		DCFS	5
RESA		DCFS	36
RESB		DCFS	24
RESC		DCFS	12

RES4		DCFS	6
RES5		DCFS	20
	
	AREA	myVariables, DATA, READWRITE, ALIGN=4
	
Res1	SPACE	2
Res2	SPACE	2
Res3	SPACE	2
Current	SPACE	2
	
;VARIABLES FOR FLOATING POINTS 
RES1		SPACE	2
RES2		SPACE	2
RES3		SPACE	2
CURRENT		SPACE	2


	AREA    |.text|, CODE, READONLY, ALIGN=2		; Flash ROM
		  
		  	  
	EXPORT  Start		  

Start

; *************** place FPU enabling code here ***************

; Coprocessors 10 & 11 support the ARMv7-M FPU
;	access to these processors must be enabled

; Coprocessor Access Control Register (CPACR)
; CPACR is located at address 0xE000.ED88

	; Read CPACR
	LDR.W   R0, =SYSCTL_CPACR_R
	LDR     R1, [R0]
	
	; Set bits 20-23 to enable CP10 and CP11 coprocessors
	; --> full access on both (0x11)
	ORR     R1, R1, #(0xF << 20)
	
	; Write back the modified value to the CPACR
	STR     R1, [R0]
	
	; DSB = Data Snychronization Barrier
	; -> waits for memory instruction to complete
	DSB
	
	; ISB = Instruction Synchronization Barrier
	; -> flushes the pipeline in the processor
	; reset pipeline now that the FPU is enabled
	ISB
	
	NOP




; ******************** Task 1 [Partner 1] ********************
	MOV R0, #Res0; resistor 0 is now in regester 0
	
	MOV R9, #Resa; resistor a is now in regester 9
	
	MOV R10, #Resb; resistor b is now in regester 10
	
	MOV R11, #Resc;resistor c is now in regester 11
	
	MOV R4, #Res4;resistor 4 is now in regester 4
	
	MOV R5, #Res5; resistor 5 is now in regester 5
	
	MOV R6, #Vs; voltage value is now in regester 6
	
	ADD R12, R9, R10; ADD 36 AND 24
	ADD R12, R12, R11; ADD 12 TO 36 AND 24
	
	MUL R1, R9, R10; MULTIPLY Ra*Rb
	SDIV R1, R1, R12; DIVID (Ra*Rb)/(Ra+Rb+Rc)
	
	MUL R2, R10, R11; MULTIPLY Rb*Rc
	SDIV R2, R2, R12; DIVID (Ra*Rb)/(Ra+Rb+Rc)
	
	MUL R3, R9, R11; MULTIPLY Ra*Rc
	SDIV R3, R3, R12; DIVID (Ra*Rb)/(Ra+Rb+Rc)
	
	MOV R9, #0
	MOV R10, #0
	MOV R11, #0
	MOV R12, #0
	
	ADD R9, R3, R4; WE ARE ADDING RESISTORS 3 AND 4, THEY ARE IN SERIES
	ADD R10, R2, R5; WE ARE ADDING RESISTORS 2 AND 5, THEY ARE IN SERIES
	ADD R11, R9, R10; WE ARE ADDING 12 + 24 
	MUL R12, R9, R10; WE ARE MULTIPLING 12*24 
	SDIV R12, R12, R11; (12*24)/(12+24)
	
	MOV R9, #0
	MOV R10, #0
	MOV R11, #0
	
	ADD R9, R0, R1; ADD 5+12
	ADD R9, R9, R12; ADD (5+12+8)
	
	SDIV R7, R6, R9; DIVID THE VOLTAGE BY THE TOTAL RESISTANCE AND PUT IT IN R7, WHICH IS THE CURRENT 
	
	MOV R9, #0
	MOV R12, #0
	MOV R8, #0
	
	LDR R8, =Current
	STRB R7, [R8]
	
	MOV R8, #0
	
	NOP
	


; ******************** Task 2 [Partner 2] ********************

	NOP
	LDR	R8, =RES0
	VLDR S0, [R8]; WE ARE PUTTING THE VALUE OF RES0 INTO S0
	
	LDR R8, =RESA
	VLDR S8, [R8]; WE ARE PUTTING THE VALUE OF RESA INTO S8
	
	LDR R8, =RESB
	VLDR S9, [R8]; WE ARE PUTTING THE VALUE OF RESB INTO S9
	
	LDR R8, =RESC
	VLDR S10, [R8]; WE ARE PUTTING THE VALUE OF RESC INTO S10
	
	VADD.F32 S11, S8, S9; 24+36 = 60
	VADD.F32 S11, S11, S10; 12+24+36=72
	
	VMUL.F32 S1, S8, S9; WE ARE MULTIPLIING 36*24
	VDIV.F32 S1, S1, S11; (36*24)/(72)=12
	
	VMUL.F32 S2, S9, S10; WE ARE MULTIPLIING 24*12
	VDIV.F32 S2, S2, S11; (24*12)/(72)=4
	
	VMUL.F32 S3, S8, S10; WE ARE MULTIPLIING 36*12
	VDIV.F32 S3, S3, S11; (36*12)/(72)=6
	
	MOV	R8, #0
	VMOV.F32 S8, R8
	VMOV.F32 S9, R8
	VMOV.F32 S10, R8
	VMOV.F32 S11, R8
	
	LDR R8, =RES4
	VLDR S4, [R8]; WE ARE PUTTING THE VALUE OF RES4 INTO S4
	
	LDR R8, =RES5
	VLDR S5, [R8]; WE ARE PUTTING THE VALUE OF RES5 INTO S5
	
	LDR R8, =VS
	VLDR S6, [R8]; WE ARE PUTTING THE VALUE OF VS INTO S6
	
	VADD.F32 S8, S3, S4; ADDING RESISTORS 3 AND 4 (6+6=12)
	VADD.F32 S9, S2,S5; ADDING RESISOTRS 2 AND 5(4+20=24)
	VMUL.F32 S10, S8, S9; MULTIPLYING(12*24)
	VADD.F32 S12, S8, S9; ADDING (12+24)=36
	VDIV.F32 S10, S10, S12;
	VADD.F32 S11, S10, S1; ADDING 8+12=20
	VADD.F32 S11, S11, S0; ADDING 20+5=25
	VDIV.F32 S7, S6, S11; 100/25=4
	
	;LDR R8, = CURRENT
	;VSTR S7, [R8]; PUT VALUE IN THE VARIABLE OF CURRENT
	
	MOV R8, #0
	
	VMOV.32 S8,R8
	VMOV.32 S9,R8
	VMOV.32 S10,R8
	VMOV.32 S11,R8
	VMOV.32 S12,R8
	
	
	
	


	NOP			; place a break point here to check all values
       
    ALIGN     	; make sure the end of this section is aligned
    END        	; end of file

