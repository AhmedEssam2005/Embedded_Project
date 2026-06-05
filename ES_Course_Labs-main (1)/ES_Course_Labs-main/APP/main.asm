
_int_Task:

;main.c,338 :: 		void int_Task(){
;main.c,339 :: 		reset_flag=1;
	MOVLW      1
	MOVWF      _reset_flag+0
;main.c,340 :: 		}
L_end_int_Task:
	RETURN
; end of _int_Task

_Servo_Move_180:

;main.c,342 :: 		void Servo_Move_180()
;main.c,346 :: 		for(i=0; i<1; i++) // about 400 ms
	CLRF       Servo_Move_180_i_L0+0
L_Servo_Move_1800:
	MOVLW      1
	SUBWF      Servo_Move_180_i_L0+0, 0
	BTFSC      STATUS+0, 0
	GOTO       L_Servo_Move_1801
;main.c,348 :: 		GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN0, GPIO_HIGH);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	CLRF       FARG_GPIO_SetPinValue_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,349 :: 		Delay_us(2000);
	MOVLW      11
	MOVWF      R12+0
	MOVLW      98
	MOVWF      R13+0
L_Servo_Move_1803:
	DECFSZ     R13+0, 1
	GOTO       L_Servo_Move_1803
	DECFSZ     R12+0, 1
	GOTO       L_Servo_Move_1803
	NOP
;main.c,351 :: 		GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN0, GPIO_LOW);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	CLRF       FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,352 :: 		Delay_ms(18);
	MOVLW      94
	MOVWF      R12+0
	MOVLW      128
	MOVWF      R13+0
L_Servo_Move_1804:
	DECFSZ     R13+0, 1
	GOTO       L_Servo_Move_1804
	DECFSZ     R12+0, 1
	GOTO       L_Servo_Move_1804
	NOP
;main.c,346 :: 		for(i=0; i<1; i++) // about 400 ms
	INCF       Servo_Move_180_i_L0+0, 1
;main.c,353 :: 		}
	GOTO       L_Servo_Move_1800
L_Servo_Move_1801:
;main.c,354 :: 		}
L_end_Servo_Move_180:
	RETURN
; end of _Servo_Move_180

_TMR_counter:

;main.c,407 :: 		void TMR_counter(){
;main.c,408 :: 		counter++;
	MOVF       _counter+0, 0
	MOVWF      R0+0
	MOVF       _counter+1, 0
	MOVWF      R0+1
	MOVF       _counter+2, 0
	MOVWF      R0+2
	MOVF       _counter+3, 0
	MOVWF      R0+3
	INCF       R0+0, 1
	BTFSC      STATUS+0, 2
	INCF       R0+1, 1
	BTFSC      STATUS+0, 2
	INCF       R0+2, 1
	BTFSC      STATUS+0, 2
	INCF       R0+3, 1
	MOVF       R0+0, 0
	MOVWF      _counter+0
	MOVF       R0+1, 0
	MOVWF      _counter+1
	MOVF       R0+2, 0
	MOVWF      _counter+2
	MOVF       R0+3, 0
	MOVWF      _counter+3
;main.c,409 :: 		}
L_end_TMR_counter:
	RETURN
; end of _TMR_counter

_Check_UART:

;main.c,413 :: 		void Check_UART(void)
;main.c,417 :: 		if(OERR_bit)
	BTFSS      OERR_bit+0, BitPos(OERR_bit+0)
	GOTO       L_Check_UART5
;main.c,419 :: 		CREN_bit = 0;
	BCF        CREN_bit+0, BitPos(CREN_bit+0)
;main.c,420 :: 		CREN_bit = 1;
	BSF        CREN_bit+0, BitPos(CREN_bit+0)
;main.c,421 :: 		}
L_Check_UART5:
;main.c,423 :: 		if(UART1_Data_Ready())
	CALL       _UART1_Data_Ready+0
	MOVF       R0+0, 0
	BTFSC      STATUS+0, 2
	GOTO       L_Check_UART6
;main.c,425 :: 		_data = UART1_Read();
	CALL       _UART1_Read+0
	MOVF       R0+0, 0
	MOVWF      Check_UART__data_L0+0
;main.c,427 :: 		if(_data == '1')
	MOVF       R0+0, 0
	XORLW      49
	BTFSS      STATUS+0, 2
	GOTO       L_Check_UART7
;main.c,429 :: 		intruder_msg = 1;
	MOVLW      1
	MOVWF      _intruder_msg+0
;main.c,430 :: 		}
	GOTO       L_Check_UART8
L_Check_UART7:
;main.c,431 :: 		else if(_data == '0')
	MOVF       Check_UART__data_L0+0, 0
	XORLW      48
	BTFSS      STATUS+0, 2
	GOTO       L_Check_UART9
;main.c,433 :: 		intruder_msg = 0;
	CLRF       _intruder_msg+0
;main.c,434 :: 		}
L_Check_UART9:
L_Check_UART8:
;main.c,435 :: 		}
L_Check_UART6:
;main.c,436 :: 		}
L_end_Check_UART:
	RETURN
; end of _Check_UART

_main:

;main.c,444 :: 		void main(void)
;main.c,446 :: 		unsigned char fire=0;
	CLRF       main_fire_L0+0
	CLRF       main_motion_L0+0
	CLRF       main_sound_L0+0
	CLRF       main_frame_L0+0
;main.c,453 :: 		Sensors_Init();
	CALL       _Sensors_Init+0
;main.c,454 :: 		UART1_Init(9600);
	MOVLW      103
	MOVWF      SPBRG+0
	BSF        TXSTA+0, 2
	CALL       _UART1_Init+0
;main.c,455 :: 		Timer0_initialize();
	CALL       _Timer0_initialize+0
;main.c,456 :: 		Timer0_Enable();
	CALL       _Timer0_Enable+0
;main.c,457 :: 		TMR0_SetCallback(TMR_counter);
	MOVLW      _TMR_counter+0
	MOVWF      FARG_TMR0_SetCallback_ptr+0
	MOVLW      hi_addr(_TMR_counter+0)
	MOVWF      FARG_TMR0_SetCallback_ptr+1
	MOVLW      0
	MOVWF      FARG_TMR0_SetCallback_ptr+2
	MOVLW      0
	CALL       _TMR0_SetCallback+0
;main.c,458 :: 		EXT_INT_Init();
	CALL       _EXT_INT_Init+0
;main.c,459 :: 		EXT_INT_Enable();
	CALL       _EXT_INT_Enable+0
;main.c,460 :: 		EXT_INT_SetCallBack(int_Task);
	MOVLW      _int_Task+0
	MOVWF      FARG_EXT_INT_SetCallback_Callback+0
	MOVLW      hi_addr(_int_Task+0)
	MOVWF      FARG_EXT_INT_SetCallback_Callback+1
	MOVLW      0
	MOVWF      FARG_EXT_INT_SetCallback_Callback+2
	MOVLW      0
	CALL       _EXT_INT_SetCallback+0
;main.c,463 :: 		Delay_ms(100);
	MOVLW      3
	MOVWF      R11+0
	MOVLW      8
	MOVWF      R12+0
	MOVLW      119
	MOVWF      R13+0
L_main10:
	DECFSZ     R13+0, 1
	GOTO       L_main10
	DECFSZ     R12+0, 1
	GOTO       L_main10
	DECFSZ     R11+0, 1
	GOTO       L_main10
;main.c,466 :: 		GPIO_SetPinDirection(GPIO_PORTB, 1,GPIO_OUTPUT);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Port+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Pin+0
	CLRF       FARG_GPIO_SetPinDirection_Direction+0
	CALL       _GPIO_SetPinDirection+0
;main.c,467 :: 		GPIO_SetPinValue(GPIO_PORTB,1,GPIO_LOW);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,468 :: 		GPIO_SetPinDirection(GPIO_PORTB,5 , GPIO_OUTPUT);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Port+0
	MOVLW      5
	MOVWF      FARG_GPIO_SetPinDirection_Pin+0
	CLRF       FARG_GPIO_SetPinDirection_Direction+0
	CALL       _GPIO_SetPinDirection+0
;main.c,469 :: 		GPIO_SetPinValue(GPIO_PORTB, 5, GPIO_LOW);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      5
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,470 :: 		GPIO_SetPinDirection(GPIO_PORTB,4,GPIO_OUTPUT);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Port+0
	MOVLW      4
	MOVWF      FARG_GPIO_SetPinDirection_Pin+0
	CLRF       FARG_GPIO_SetPinDirection_Direction+0
	CALL       _GPIO_SetPinDirection+0
;main.c,471 :: 		GPIO_SetPinValue(GPIO_PORTB, 4, GPIO_LOW);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      4
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,473 :: 		GPIO_SetPinDirection(GPIO_PORTD,1,GPIO_OUTPUT);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinDirection_Port+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinDirection_Pin+0
	CLRF       FARG_GPIO_SetPinDirection_Direction+0
	CALL       _GPIO_SetPinDirection+0
;main.c,474 :: 		GPIO_SetPinValue(GPIO_PORTD,1,GPIO_HIGH);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,476 :: 		GPIO_SetPinDirection(GPIO_PORTD,3,GPIO_OUTPUT);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinDirection_Port+0
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinDirection_Pin+0
	CLRF       FARG_GPIO_SetPinDirection_Direction+0
	CALL       _GPIO_SetPinDirection+0
;main.c,477 :: 		GPIO_SetPinValue(GPIO_PORTD,3,GPIO_LOW);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,478 :: 		GPIO_SetPinDirection(GPIO_PORTD, GPIO_PIN0, GPIO_OUTPUT);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinDirection_Port+0
	CLRF       FARG_GPIO_SetPinDirection_Pin+0
	CLRF       FARG_GPIO_SetPinDirection_Direction+0
	CALL       _GPIO_SetPinDirection+0
;main.c,479 :: 		GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN0, GPIO_LOW);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	CLRF       FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,480 :: 		while (1)
L_main11:
;main.c,482 :: 		check_UART();
	CALL       _Check_UART+0
;main.c,484 :: 		frame=0;
	CLRF       main_frame_L0+0
;main.c,486 :: 		fire = Sensor_GetFire();
	CALL       _Sensor_GetFire+0
	MOVF       R0+0, 0
	MOVWF      main_fire_L0+0
;main.c,487 :: 		if(fire){
	MOVF       R0+0, 0
	BTFSC      STATUS+0, 2
	GOTO       L_main13
;main.c,488 :: 		GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN5, GPIO_HIGH); // LED ON
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      5
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,491 :: 		GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN3, GPIO_HIGH); //Buzzer
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,492 :: 		reset_flag =0;
	CLRF       _reset_flag+0
;main.c,493 :: 		fire_flag=0;
	CLRF       _fire_flag+0
;main.c,494 :: 		if(fire_flag_positive== 0){
	MOVF       _fire_flag_positive+0, 0
	XORLW      0
	BTFSS      STATUS+0, 2
	GOTO       L_main14
;main.c,495 :: 		fire_flag_positive=1;
	MOVLW      1
	MOVWF      _fire_flag_positive+0
;main.c,496 :: 		fire_debounce_counter=counter;
	MOVF       _counter+0, 0
	MOVWF      _fire_debounce_counter+0
	MOVF       _counter+1, 0
	MOVWF      _fire_debounce_counter+1
	MOVF       _counter+2, 0
	MOVWF      _fire_debounce_counter+2
	MOVF       _counter+3, 0
	MOVWF      _fire_debounce_counter+3
;main.c,497 :: 		}
	GOTO       L_main15
L_main14:
;main.c,498 :: 		else if(counter-fire_debounce_counter>61){
	MOVF       _counter+0, 0
	MOVWF      R1+0
	MOVF       _counter+1, 0
	MOVWF      R1+1
	MOVF       _counter+2, 0
	MOVWF      R1+2
	MOVF       _counter+3, 0
	MOVWF      R1+3
	MOVF       _fire_debounce_counter+0, 0
	SUBWF      R1+0, 1
	MOVF       _fire_debounce_counter+1, 0
	BTFSS      STATUS+0, 0
	INCFSZ     _fire_debounce_counter+1, 0
	SUBWF      R1+1, 1
	MOVF       _fire_debounce_counter+2, 0
	BTFSS      STATUS+0, 0
	INCFSZ     _fire_debounce_counter+2, 0
	SUBWF      R1+2, 1
	MOVF       _fire_debounce_counter+3, 0
	BTFSS      STATUS+0, 0
	INCFSZ     _fire_debounce_counter+3, 0
	SUBWF      R1+3, 1
	MOVF       R1+3, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main48
	MOVF       R1+2, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main48
	MOVF       R1+1, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main48
	MOVF       R1+0, 0
	SUBLW      61
L__main48:
	BTFSC      STATUS+0, 0
	GOTO       L_main16
;main.c,499 :: 		GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN1, GPIO_LOW); //close valve
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,500 :: 		}
L_main16:
L_main15:
;main.c,503 :: 		}
	GOTO       L_main17
L_main13:
;main.c,506 :: 		fire_flag_positive=0;
	CLRF       _fire_flag_positive+0
;main.c,507 :: 		if(fire_flag == 0){
	MOVF       _fire_flag+0, 0
	XORLW      0
	BTFSS      STATUS+0, 2
	GOTO       L_main18
;main.c,508 :: 		fire_counter = counter;
	MOVF       _counter+0, 0
	MOVWF      _fire_counter+0
	MOVF       _counter+1, 0
	MOVWF      _fire_counter+1
	MOVF       _counter+2, 0
	MOVWF      _fire_counter+2
	MOVF       _counter+3, 0
	MOVWF      _fire_counter+3
;main.c,509 :: 		fire_flag=1;
	MOVLW      1
	MOVWF      _fire_flag+0
;main.c,510 :: 		}
L_main18:
;main.c,511 :: 		if(reset_flag || (counter - fire_counter > 244 && fire_flag)){
	MOVF       _reset_flag+0, 0
	BTFSS      STATUS+0, 2
	GOTO       L__main41
	MOVF       _counter+0, 0
	MOVWF      R1+0
	MOVF       _counter+1, 0
	MOVWF      R1+1
	MOVF       _counter+2, 0
	MOVWF      R1+2
	MOVF       _counter+3, 0
	MOVWF      R1+3
	MOVF       _fire_counter+0, 0
	SUBWF      R1+0, 1
	MOVF       _fire_counter+1, 0
	BTFSS      STATUS+0, 0
	INCFSZ     _fire_counter+1, 0
	SUBWF      R1+1, 1
	MOVF       _fire_counter+2, 0
	BTFSS      STATUS+0, 0
	INCFSZ     _fire_counter+2, 0
	SUBWF      R1+2, 1
	MOVF       _fire_counter+3, 0
	BTFSS      STATUS+0, 0
	INCFSZ     _fire_counter+3, 0
	SUBWF      R1+3, 1
	MOVF       R1+3, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main49
	MOVF       R1+2, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main49
	MOVF       R1+1, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main49
	MOVF       R1+0, 0
	SUBLW      244
L__main49:
	BTFSC      STATUS+0, 0
	GOTO       L__main42
	MOVF       _fire_flag+0, 0
	BTFSC      STATUS+0, 2
	GOTO       L__main42
	GOTO       L__main41
L__main42:
	GOTO       L_main23
L__main41:
;main.c,513 :: 		GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN5, GPIO_LOW);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      5
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,514 :: 		GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN1, GPIO_HIGH);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,515 :: 		GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN3, GPIO_LOW);
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,516 :: 		fire_flag=0 ;
	CLRF       _fire_flag+0
;main.c,518 :: 		}
L_main23:
;main.c,520 :: 		}
L_main17:
;main.c,522 :: 		motion = Sensor_GetMotion();
	CALL       _Sensor_GetMotion+0
	MOVF       R0+0, 0
	MOVWF      main_motion_L0+0
;main.c,523 :: 		sound = Sensor_GetSound();
	CALL       _Sensor_GetSound+0
	MOVF       R0+0, 0
	MOVWF      main_sound_L0+0
;main.c,524 :: 		if(motion&&sound){
	MOVF       main_motion_L0+0, 0
	BTFSC      STATUS+0, 2
	GOTO       L_main26
	MOVF       main_sound_L0+0, 0
	BTFSC      STATUS+0, 2
	GOTO       L_main26
L__main40:
;main.c,525 :: 		GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN4, GPIO_HIGH); // LED ON
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      4
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,527 :: 		reset_flag =0;
	CLRF       _reset_flag+0
;main.c,528 :: 		intrusion_flag=0;
	CLRF       _intrusion_flag+0
;main.c,529 :: 		}
	GOTO       L_main27
L_main26:
;main.c,532 :: 		if(intrusion_flag == 0){
	MOVF       _intrusion_flag+0, 0
	XORLW      0
	BTFSS      STATUS+0, 2
	GOTO       L_main28
;main.c,533 :: 		intrusion_counter = counter;
	MOVF       _counter+0, 0
	MOVWF      _intrusion_counter+0
	MOVF       _counter+1, 0
	MOVWF      _intrusion_counter+1
	MOVF       _counter+2, 0
	MOVWF      _intrusion_counter+2
	MOVF       _counter+3, 0
	MOVWF      _intrusion_counter+3
;main.c,534 :: 		intrusion_flag=1;
	MOVLW      1
	MOVWF      _intrusion_flag+0
;main.c,535 :: 		}
L_main28:
;main.c,536 :: 		if(reset_flag || (counter - intrusion_counter > 244 && intrusion_flag)){
	MOVF       _reset_flag+0, 0
	BTFSS      STATUS+0, 2
	GOTO       L__main38
	MOVF       _counter+0, 0
	MOVWF      R1+0
	MOVF       _counter+1, 0
	MOVWF      R1+1
	MOVF       _counter+2, 0
	MOVWF      R1+2
	MOVF       _counter+3, 0
	MOVWF      R1+3
	MOVF       _intrusion_counter+0, 0
	SUBWF      R1+0, 1
	MOVF       _intrusion_counter+1, 0
	BTFSS      STATUS+0, 0
	INCFSZ     _intrusion_counter+1, 0
	SUBWF      R1+1, 1
	MOVF       _intrusion_counter+2, 0
	BTFSS      STATUS+0, 0
	INCFSZ     _intrusion_counter+2, 0
	SUBWF      R1+2, 1
	MOVF       _intrusion_counter+3, 0
	BTFSS      STATUS+0, 0
	INCFSZ     _intrusion_counter+3, 0
	SUBWF      R1+3, 1
	MOVF       R1+3, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main50
	MOVF       R1+2, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main50
	MOVF       R1+1, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main50
	MOVF       R1+0, 0
	SUBLW      244
L__main50:
	BTFSC      STATUS+0, 0
	GOTO       L__main39
	MOVF       _intrusion_flag+0, 0
	BTFSC      STATUS+0, 2
	GOTO       L__main39
	GOTO       L__main38
L__main39:
	GOTO       L_main33
L__main38:
;main.c,538 :: 		GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN4, GPIO_LOW);
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      4
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,539 :: 		intrusion_flag=0 ;
	CLRF       _intrusion_flag+0
;main.c,541 :: 		}
L_main33:
;main.c,543 :: 		}
L_main27:
;main.c,546 :: 		frame |= (!fire  << 0);
	MOVF       main_fire_L0+0, 0
	MOVLW      1
	BTFSS      STATUS+0, 2
	MOVLW      0
	MOVWF      R0+0
	MOVF       R0+0, 0
	IORWF      main_frame_L0+0, 0
	MOVWF      R2+0
	MOVF       R2+0, 0
	MOVWF      main_frame_L0+0
;main.c,547 :: 		frame |= (motion << 1);
	MOVF       main_motion_L0+0, 0
	MOVWF      R0+0
	RLF        R0+0, 1
	BCF        R0+0, 0
	MOVF       R0+0, 0
	IORWF      R2+0, 1
	MOVF       R2+0, 0
	MOVWF      main_frame_L0+0
;main.c,548 :: 		frame |= (sound  << 2);
	MOVF       main_sound_L0+0, 0
	MOVWF      R0+0
	RLF        R0+0, 1
	BCF        R0+0, 0
	RLF        R0+0, 1
	BCF        R0+0, 0
	MOVF       R2+0, 0
	IORWF      R0+0, 1
	MOVF       R0+0, 0
	MOVWF      main_frame_L0+0
;main.c,551 :: 		UART1_Write('0' + frame);   // Converts 0-7 to ASCII '0'-'7'
	MOVF       R0+0, 0
	ADDLW      48
	MOVWF      FARG_UART1_Write_data_+0
	CALL       _UART1_Write+0
;main.c,552 :: 		UART1_Write('\r');
	MOVLW      13
	MOVWF      FARG_UART1_Write_data_+0
	CALL       _UART1_Write+0
;main.c,553 :: 		UART1_Write('\n');
	MOVLW      10
	MOVWF      FARG_UART1_Write_data_+0
	CALL       _UART1_Write+0
;main.c,554 :: 		Delay_ms(200);
	MOVLW      5
	MOVWF      R11+0
	MOVLW      15
	MOVWF      R12+0
	MOVLW      241
	MOVWF      R13+0
L_main34:
	DECFSZ     R13+0, 1
	GOTO       L_main34
	DECFSZ     R12+0, 1
	GOTO       L_main34
	DECFSZ     R11+0, 1
	GOTO       L_main34
;main.c,558 :: 		if(intruder_msg)
	MOVF       _intruder_msg+0, 0
	BTFSC      STATUS+0, 2
	GOTO       L_main35
;main.c,560 :: 		GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN1, GPIO_HIGH); // intrusion LED
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,561 :: 		GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN3, GPIO_HIGH); // buzzer
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,563 :: 		}
	GOTO       L_main36
L_main35:
;main.c,565 :: 		GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN1, GPIO_LOW); // intrusion LED
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      1
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,566 :: 		GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN3, GPIO_LOW); // buzzer
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Port+0
	MOVLW      3
	MOVWF      FARG_GPIO_SetPinValue_Pin+0
	CLRF       FARG_GPIO_SetPinValue_Value+0
	CALL       _GPIO_SetPinValue+0
;main.c,568 :: 		}
L_main36:
;main.c,571 :: 		Servo_Move_180();
	CALL       _Servo_Move_180+0
;main.c,572 :: 		Delay_ms(200);
	MOVLW      5
	MOVWF      R11+0
	MOVLW      15
	MOVWF      R12+0
	MOVLW      241
	MOVWF      R13+0
L_main37:
	DECFSZ     R13+0, 1
	GOTO       L_main37
	DECFSZ     R12+0, 1
	GOTO       L_main37
	DECFSZ     R11+0, 1
	GOTO       L_main37
;main.c,573 :: 		}
	GOTO       L_main11
;main.c,574 :: 		}
L_end_main:
	GOTO       $+0
; end of _main
