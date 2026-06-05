
_interrupt:
	MOVWF      R15+0
	SWAPF      STATUS+0, 0
	CLRF       STATUS+0
	MOVWF      ___saveSTATUS+0
	MOVF       PCLATH+0, 0
	MOVWF      ___savePCLATH+0
	CLRF       PCLATH+0

;Interrupt_Manager.c,10 :: 		void interrupt()
;Interrupt_Manager.c,20 :: 		if(GET_BIT(INTCON , INTF_BIT))
	MOVF       395, 0
	MOVWF      R1+0
	RRF        R1+0, 1
	BCF        R1+0, 7
	BTFSS      R1+0, 0
	GOTO       L_interrupt0
;Interrupt_Manager.c,22 :: 		EXT_INT_ISR();
	CALL       _EXT_INT_ISR+0
;Interrupt_Manager.c,23 :: 		}
L_interrupt0:
;Interrupt_Manager.c,25 :: 		if(GET_BIT(INTCON,2))  {
	MOVF       395, 0
	MOVWF      R1+0
	RRF        R1+0, 1
	BCF        R1+0, 7
	RRF        R1+0, 1
	BCF        R1+0, 7
	BTFSS      R1+0, 0
	GOTO       L_interrupt1
;Interrupt_Manager.c,26 :: 		Timer0_ISR();
	CALL       _Timer0_ISR+0
;Interrupt_Manager.c,27 :: 		}
L_interrupt1:
;Interrupt_Manager.c,29 :: 		}
L_end_interrupt:
L__interrupt3:
	MOVF       ___savePCLATH+0, 0
	MOVWF      PCLATH+0
	SWAPF      ___saveSTATUS+0, 0
	MOVWF      STATUS+0
	SWAPF      R15+0, 1
	SWAPF      R15+0, 0
	RETFIE
; end of _interrupt

Interrupt_Manager____?ag:

L_end_Interrupt_Manager___?ag:
	RETURN
; end of Interrupt_Manager____?ag
