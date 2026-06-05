
_Sensors_Init:

;Sensors.c,4 :: 		void Sensors_Init(void)
;Sensors.c,7 :: 		GPIO_SetPinDirection(GPIO_PORTB, MOTION_PIN, GPIO_INPUT);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Port+0
	MOVLW      7
	MOVWF      FARG_GPIO_SetPinDirection_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Direction+0
	CALL       _GPIO_SetPinDirection+0
;Sensors.c,10 :: 		GPIO_SetPinDirection(GPIO_PORTB, SOUND_PIN, GPIO_INPUT);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Port+0
	MOVLW      6
	MOVWF      FARG_GPIO_SetPinDirection_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Direction+0
	CALL       _GPIO_SetPinDirection+0
;Sensors.c,13 :: 		GPIO_SetPinDirection(GPIO_PORTB, FIRE_PIN, GPIO_INPUT);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Port+0
	MOVLW      2
	MOVWF      FARG_GPIO_SetPinDirection_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Direction+0
	CALL       _GPIO_SetPinDirection+0
;Sensors.c,14 :: 		}
L_end_Sensors_Init:
	RETURN
; end of _Sensors_Init

_Sensor_GetMotion:

;Sensors.c,17 :: 		unsigned char Sensor_GetMotion(void)
;Sensors.c,19 :: 		return GPIO_GetPinValue(GPIO_PORTB, MOTION_PIN);
	MOVLW      1
	MOVWF      FARG_GPIO_GetPinValue_Port+0
	MOVLW      7
	MOVWF      FARG_GPIO_GetPinValue_Pin+0
	CALL       _GPIO_GetPinValue+0
;Sensors.c,20 :: 		}
L_end_Sensor_GetMotion:
	RETURN
; end of _Sensor_GetMotion

_Sensor_GetSound:

;Sensors.c,23 :: 		unsigned char Sensor_GetSound(void)
;Sensors.c,25 :: 		return GPIO_GetPinValue(GPIO_PORTB, SOUND_PIN);
	MOVLW      1
	MOVWF      FARG_GPIO_GetPinValue_Port+0
	MOVLW      6
	MOVWF      FARG_GPIO_GetPinValue_Pin+0
	CALL       _GPIO_GetPinValue+0
;Sensors.c,26 :: 		}
L_end_Sensor_GetSound:
	RETURN
; end of _Sensor_GetSound

_Sensor_GetFire:

;Sensors.c,29 :: 		unsigned char Sensor_GetFire(void)
;Sensors.c,31 :: 		return !GPIO_GetPinValue(GPIO_PORTB, 2);
	MOVLW      1
	MOVWF      FARG_GPIO_GetPinValue_Port+0
	MOVLW      2
	MOVWF      FARG_GPIO_GetPinValue_Pin+0
	CALL       _GPIO_GetPinValue+0
	MOVF       R0+0, 0
	MOVLW      1
	BTFSS      STATUS+0, 2
	MOVLW      0
	MOVWF      R1+0
	MOVF       R1+0, 0
	MOVWF      R0+0
;Sensors.c,32 :: 		}
L_end_Sensor_GetFire:
	RETURN
; end of _Sensor_GetFire
