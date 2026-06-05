
_Timer0_initialize:

;TIMER_0.c,4 :: 		void Timer0_initialize()
;TIMER_0.c,6 :: 		OPTION_REG &= 0xF8;   // clear prescaler bits
	MOVLW      248
	ANDWF      OPTION_REG+0, 1
;TIMER_0.c,7 :: 		OPTION_REG |= 0x07;   // set 1:256
	MOVLW      7
	IORWF      OPTION_REG+0, 1
;TIMER_0.c,8 :: 		CLR_BIT(OPTION_REG,3); //PSA
	MOVLW      247
	ANDWF      OPTION_REG+0, 1
;TIMER_0.c,9 :: 		CLR_BIT(OPTION_REG,5); //T0CS
	MOVLW      223
	ANDWF      OPTION_REG+0, 1
;TIMER_0.c,10 :: 		CLR_BIT(INTCON,2); //T0IF
	MOVLW      251
	ANDWF      INTCON+0, 1
;TIMER_0.c,11 :: 		TMR0=0;
	CLRF       1
;TIMER_0.c,12 :: 		}
L_end_Timer0_initialize:
	RETURN
; end of _Timer0_initialize

_Timer0_Enable:

;TIMER_0.c,13 :: 		void Timer0_Enable(void)
;TIMER_0.c,15 :: 		SET_BIT(INTCON,5);   // T0IE
	BSF        INTCON+0, 5
;TIMER_0.c,16 :: 		SET_BIT(INTCON,7);   // GIE
	BSF        INTCON+0, 7
;TIMER_0.c,17 :: 		}
L_end_Timer0_Enable:
	RETURN
; end of _Timer0_Enable

_Timer0_Disable:

;TIMER_0.c,18 :: 		void Timer0_Disable(void)
;TIMER_0.c,20 :: 		CLR_BIT(INTCON,5);   // T0IE
	MOVLW      223
	ANDWF      INTCON+0, 1
;TIMER_0.c,21 :: 		}
L_end_Timer0_Disable:
	RETURN
; end of _Timer0_Disable

_TMR0_SetCallback:

;TIMER_0.c,24 :: 		void TMR0_SetCallback(void (*ptr)(void))
;TIMER_0.c,26 :: 		TMR0_Callback = ptr;
	MOVF       FARG_TMR0_SetCallback_ptr+0, 0
	MOVWF      TIMER_0_TMR0_Callback+0
	MOVF       FARG_TMR0_SetCallback_ptr+1, 0
	MOVWF      TIMER_0_TMR0_Callback+1
	MOVF       FARG_TMR0_SetCallback_ptr+2, 0
	MOVWF      TIMER_0_TMR0_Callback+2
	MOVF       FARG_TMR0_SetCallback_ptr+3, 0
;TIMER_0.c,27 :: 		}
L_end_TMR0_SetCallback:
	RETURN
; end of _TMR0_SetCallback

_Timer0_ISR:

;TIMER_0.c,28 :: 		void Timer0_ISR(){
;TIMER_0.c,30 :: 		Tmr_clr_flag();
	CALL       _Tmr_clr_flag+0
;TIMER_0.c,31 :: 		ms_counter++;
	MOVF       _ms_counter+0, 0
	MOVWF      R0+0
	MOVF       _ms_counter+1, 0
	MOVWF      R0+1
	MOVF       _ms_counter+2, 0
	MOVWF      R0+2
	MOVF       _ms_counter+3, 0
	MOVWF      R0+3
	INCF       R0+0, 1
	BTFSC      STATUS+0, 2
	INCF       R0+1, 1
	BTFSC      STATUS+0, 2
	INCF       R0+2, 1
	BTFSC      STATUS+0, 2
	INCF       R0+3, 1
	MOVF       R0+0, 0
	MOVWF      _ms_counter+0
	MOVF       R0+1, 0
	MOVWF      _ms_counter+1
	MOVF       R0+2, 0
	MOVWF      _ms_counter+2
	MOVF       R0+3, 0
	MOVWF      _ms_counter+3
;TIMER_0.c,32 :: 		TMR0=0;
	CLRF       1
;TIMER_0.c,33 :: 		if(TMR0_Callback != 0)
	MOVF       TIMER_0_TMR0_Callback+0, 0
	MOVWF      R1+0
	MOVF       TIMER_0_TMR0_Callback+1, 0
	MOVWF      R1+1
	MOVF       TIMER_0_TMR0_Callback+2, 0
	MOVWF      R1+2
	MOVF       TIMER_0_TMR0_Callback+3, 0
	MOVWF      R1+3
	MOVLW      0
	MOVWF      R0+0
	XORWF      R1+3, 0
	BTFSS      STATUS+0, 2
	GOTO       L__Timer0_ISR6
	MOVF       R0+0, 0
	XORWF      R1+2, 0
	BTFSS      STATUS+0, 2
	GOTO       L__Timer0_ISR6
	MOVF       R0+0, 0
	XORWF      R1+1, 0
	BTFSS      STATUS+0, 2
	GOTO       L__Timer0_ISR6
	MOVF       R1+0, 0
	XORLW      0
L__Timer0_ISR6:
	BTFSC      STATUS+0, 2
	GOTO       L_Timer0_ISR0
;TIMER_0.c,35 :: 		TMR0_Callback();
	MOVF       TIMER_0_TMR0_Callback+0, 0
	MOVWF      ___DoICPAddr+0
	MOVF       TIMER_0_TMR0_Callback+1, 0
	MOVWF      ___DoICPAddr+1
	CALL       _____DoIFC+0
;TIMER_0.c,36 :: 		}
L_Timer0_ISR0:
;TIMER_0.c,39 :: 		}
L_end_Timer0_ISR:
	RETURN
; end of _Timer0_ISR

_Timer0_Reset:

;TIMER_0.c,42 :: 		void Timer0_Reset(){
;TIMER_0.c,43 :: 		TMR0=0;
	CLRF       1
;TIMER_0.c,45 :: 		}
L_end_Timer0_Reset:
	RETURN
; end of _Timer0_Reset

_Timer0_Set:

;TIMER_0.c,46 :: 		void Timer0_Set(u8 value){
;TIMER_0.c,47 :: 		TMR0=value;
	MOVF       FARG_Timer0_Set_value+0, 0
	MOVWF      1
;TIMER_0.c,49 :: 		}
L_end_Timer0_Set:
	RETURN
; end of _Timer0_Set

_Tmr_get_flag:

;TIMER_0.c,53 :: 		u8 Tmr_get_flag(){
;TIMER_0.c,54 :: 		return GET_BIT(INTCON,2);
	MOVF       INTCON+0, 0
	MOVWF      R0+0
	RRF        R0+0, 1
	BCF        R0+0, 7
	RRF        R0+0, 1
	BCF        R0+0, 7
	MOVLW      1
	ANDWF      R0+0, 1
;TIMER_0.c,55 :: 		}
L_end_Tmr_get_flag:
	RETURN
; end of _Tmr_get_flag

_Tmr_set_flag:

;TIMER_0.c,56 :: 		void Tmr_set_flag(){
;TIMER_0.c,57 :: 		SET_BIT(INTCON,2);
	BSF        INTCON+0, 2
;TIMER_0.c,58 :: 		}
L_end_Tmr_set_flag:
	RETURN
; end of _Tmr_set_flag

_Tmr_clr_flag:

;TIMER_0.c,59 :: 		void Tmr_clr_flag(){
;TIMER_0.c,60 :: 		CLR_BIT(INTCON,T0IF);
	MOVLW      251
	ANDWF      INTCON+0, 1
;TIMER_0.c,62 :: 		}
L_end_Tmr_clr_flag:
	RETURN
; end of _Tmr_clr_flag
