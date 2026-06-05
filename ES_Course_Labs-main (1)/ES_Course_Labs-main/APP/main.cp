#line 1 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/APP/main.c"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../services/std_types.h"




typedef signed char s8;
typedef signed short int s16;
typedef signed long int s32;


typedef unsigned char u8;
typedef unsigned short int u16;
typedef unsigned long int u32;


typedef float f32;
typedef double f64;
typedef long double f128;
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../services/bit_math.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../hal/led/led_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../hal/led/../../services/std_types.h"
#line 10 "e:/es_course_labs-main (1)/es_course_labs-main/app/../hal/led/led_interface.h"
void LED_Init(u8 Port, u8 Pin);
void LED_On(u8 Port, u8 Pin);
void LED_Off(u8 Port, u8 Pin);
void LED_Toggle(u8 Port, u8 Pin);
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/gpio/gpio_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/gpio/../../services/std_types.h"
#line 31 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/gpio/gpio_interface.h"
void GPIO_SetPinDirection(unsigned char Port, u8 Pin, u8 Direction);
void GPIO_SetPinValue(u8 Port, u8 Pin, u8 Value);
u8 GPIO_GetPinValue(u8 Port, u8 Pin);
void GPIO_Init(void);
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/ext_int/ext_int_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/ext_int/../../services/std_types.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/ext_int/../gpio/gpio_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/ext_int/../../services/bit_math.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/ext_int/ext_int_config.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/ext_int/ext_int_private.h"
#line 22 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/ext_int/ext_int_interface.h"
void EXT_INT_Init(void);
void EXT_INT_Enable(void);
void EXT_INT_Disable(void);
void EXT_INT_SetEdge(u8 Edgetype);
void EXT_INT_SetCallback(void (*Callback)(void));
void EXT_INT_ISR(void);
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/sensors/sensors_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/sensors/../../services/std_types.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/sensors/../../services/bit_math.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/sensors/sensors_config.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/sensors/../gpio/gpio_interface.h"
#line 9 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/sensors/sensors_interface.h"
void Sensors_Init();
unsigned char Sensor_GetMotion();
unsigned char Sensor_GetSound();
unsigned char Sensor_GetFire();
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/timer_0/timer_0_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/timer_0/../../services/bit_math.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/timer_0/../../services/std_types.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/timer_0/timer_0_private.h"
#line 7 "e:/es_course_labs-main (1)/es_course_labs-main/app/../mcal/timer_0/timer_0_interface.h"
extern volatile u32 ms_counter;

void Timer0_initialize(void);
void Timer0_Enable(void);
void Timer0_Disable(void);
void Timer0_ISR(void);
void Timer0_Reset();
void Timer0_Set(u8 value);
u8 Tmr_get_flag();
void Tmr_set_flag();
void Tmr_clr_flag();
void TMR0_SetCallback(void (*ptr)(void));
#line 334 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/APP/main.c"
volatile u8 reset_flag = 0;

volatile u32 counter =0;

void int_Task(){
reset_flag=1;
}

void Servo_Move_180()
{
 unsigned char i;

 for(i=0; i<1; i++)
 {
 GPIO_SetPinValue( 3 ,  0 ,  1 );
 Delay_us(2000);

 GPIO_SetPinValue( 3 ,  0 ,  0 );
 Delay_ms(18);
 }
}
#line 407 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/APP/main.c"
void TMR_counter(){
counter++;
}
volatile unsigned char intruder_msg = 0;
volatile unsigned char gas_msg = 0;

void Check_UART(void)
{
 unsigned char _data;

 if(OERR_bit)
 {
 CREN_bit = 0;
 CREN_bit = 1;
 }

 if(UART1_Data_Ready())
 {
 _data = UART1_Read();

 if(_data == '1')
 {
 intruder_msg = 1;
 }
 else if(_data == '0')
 {
 intruder_msg = 0;
 }
 }
}
volatile u32 fire_counter =0;
volatile u8 fire_flag =0;
volatile u32 intrusion_counter =0;
volatile u8 intrusion_flag =0;
volatile u8 fire_flag_positive=0;
volatile u32 fire_debounce_counter=0;

void main(void)
{
 unsigned char fire=0;
 unsigned char motion=0;
 unsigned char sound=0;
 unsigned char frame = 0;



 Sensors_Init();
 UART1_Init(9600);
 Timer0_initialize();
 Timer0_Enable();
 TMR0_SetCallback(TMR_counter);
 EXT_INT_Init();
 EXT_INT_Enable();
 EXT_INT_SetCallBack(int_Task);


 Delay_ms(100);


 GPIO_SetPinDirection( 1 , 1, 0 );
 GPIO_SetPinValue( 1 ,1, 0 );
 GPIO_SetPinDirection( 1 ,5 ,  0 );
 GPIO_SetPinValue( 1 , 5,  0 );
 GPIO_SetPinDirection( 1 ,4, 0 );
 GPIO_SetPinValue( 1 , 4,  0 );

 GPIO_SetPinDirection( 3 ,1, 0 );
 GPIO_SetPinValue( 3 ,1, 1 );

 GPIO_SetPinDirection( 3 ,3, 0 );
 GPIO_SetPinValue( 3 ,3, 0 );
 GPIO_SetPinDirection( 3 ,  0 ,  0 );
 GPIO_SetPinValue( 3 ,  0 ,  0 );
 while (1)
 {
 check_UART();

 frame=0;

 fire = Sensor_GetFire();
 if(fire){
 GPIO_SetPinValue( 1 ,  5 ,  1 );


 GPIO_SetPinValue( 3 ,  3 ,  1 );
 reset_flag =0;
 fire_flag=0;
 if(fire_flag_positive== 0){
 fire_flag_positive=1;
 fire_debounce_counter=counter;
 }
 else if(counter-fire_debounce_counter>61){
 GPIO_SetPinValue( 3 ,  1 ,  0 );
 }


 }

 else{
 fire_flag_positive=0;
 if(fire_flag == 0){
 fire_counter = counter;
 fire_flag=1;
 }
 if(reset_flag || (counter - fire_counter > 244 && fire_flag)){

 GPIO_SetPinValue( 1 ,  5 ,  0 );
 GPIO_SetPinValue( 3 ,  1 ,  1 );
 GPIO_SetPinValue( 3 ,  3 ,  0 );
 fire_flag=0 ;

 }

 }

 motion = Sensor_GetMotion();
 sound = Sensor_GetSound();
 if(motion&&sound){
 GPIO_SetPinValue( 1 ,  4 ,  1 );

 reset_flag =0;
 intrusion_flag=0;
 }

 else{
 if(intrusion_flag == 0){
 intrusion_counter = counter;
 intrusion_flag=1;
 }
 if(reset_flag || (counter - intrusion_counter > 244 && intrusion_flag)){

 GPIO_SetPinValue( 1 ,  4 ,  0 );
 intrusion_flag=0 ;

 }

 }


 frame |= (!fire << 0);
 frame |= (motion << 1);
 frame |= (sound << 2);


 UART1_Write('0' + frame);
 UART1_Write('\r');
 UART1_Write('\n');
 Delay_ms(200);



 if(intruder_msg)
 {
 GPIO_SetPinValue( 1 ,  1 ,  1 );
 GPIO_SetPinValue( 3 ,  3 ,  1 );

 }
 else{
 GPIO_SetPinValue( 1 ,  1 ,  0 );
 GPIO_SetPinValue( 3 ,  3 ,  0 );

 }


 Servo_Move_180();
 Delay_ms(200);
 }
}
