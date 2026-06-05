
_ADC_voidInit:

;ADC.c,3 :: 		void ADC_voidInit(){
;ADC.c,5 :: 		ADCON1 = 0x80;   //
	MOVLW      128
	MOVWF      159
;ADC.c,6 :: 		SET_BIT(ADCON0, ADCS1);
	BSF        31, 7
;ADC.c,7 :: 		CLR_BIT(ADCON0, ADCS0);
	MOVLW      191
	ANDWF      31, 1
;ADC.c,9 :: 		CLR_BIT(ADCON0, GO_DONE);
	MOVLW      251
	ANDWF      31, 1
;ADC.c,12 :: 		SET_BIT(ADCON0, ADON);
	BSF        31, 0
;ADC.c,16 :: 		}
L_end_ADC_voidInit:
	RETURN
; end of _ADC_voidInit

_ADC_voidSelectChannel:

;ADC.c,17 :: 		void ADC_voidSelectChannel(u8 channel)
;ADC.c,19 :: 		CLR_BIT(ADCON0, CHS0);
	MOVLW      247
	ANDWF      31, 1
;ADC.c,20 :: 		CLR_BIT(ADCON0, CHS1);
	MOVLW      239
	ANDWF      31, 1
;ADC.c,21 :: 		CLR_BIT(ADCON0, CHS2);
	MOVLW      223
	ANDWF      31, 1
;ADC.c,23 :: 		if(channel & 0x01) SET_BIT(ADCON0, CHS0);
	BTFSS      FARG_ADC_voidSelectChannel_channel+0, 0
	GOTO       L_ADC_voidSelectChannel0
	BSF        31, 3
L_ADC_voidSelectChannel0:
;ADC.c,24 :: 		if(channel & 0x02) SET_BIT(ADCON0, CHS1);
	BTFSS      FARG_ADC_voidSelectChannel_channel+0, 1
	GOTO       L_ADC_voidSelectChannel1
	BSF        31, 4
L_ADC_voidSelectChannel1:
;ADC.c,25 :: 		if(channel & 0x04) SET_BIT(ADCON0, CHS2);
	BTFSS      FARG_ADC_voidSelectChannel_channel+0, 2
	GOTO       L_ADC_voidSelectChannel2
	BSF        31, 5
L_ADC_voidSelectChannel2:
;ADC.c,27 :: 		Delay_us(20);
	MOVLW      26
	MOVWF      R13+0
L_ADC_voidSelectChannel3:
	DECFSZ     R13+0, 1
	GOTO       L_ADC_voidSelectChannel3
	NOP
;ADC.c,28 :: 		}
L_end_ADC_voidSelectChannel:
	RETURN
; end of _ADC_voidSelectChannel

_ADC_Read:

;ADC.c,30 :: 		u16 ADC_Read(void)
;ADC.c,35 :: 		SET_BIT(ADCON0, GO_DONE);
	BSF        31, 2
;ADC.c,38 :: 		while (GET_BIT(ADCON0, GO_DONE));
L_ADC_Read4:
	MOVF       31, 0
	MOVWF      R1+0
	RRF        R1+0, 1
	BCF        R1+0, 7
	RRF        R1+0, 1
	BCF        R1+0, 7
	BTFSS      R1+0, 0
	GOTO       L_ADC_Read5
	GOTO       L_ADC_Read4
L_ADC_Read5:
;ADC.c,41 :: 		adc_value = ((u16)ADRESH << 8) | ADRESL;
	MOVF       158, 0
	MOVWF      R0+0
;ADC.c,43 :: 		return adc_value;
;ADC.c,44 :: 		}
L_end_ADC_Read:
	RETURN
; end of _ADC_Read
