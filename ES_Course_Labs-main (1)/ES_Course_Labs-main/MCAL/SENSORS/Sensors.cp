#line 1 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/SENSORS/Sensors.c"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/sensors/sensors_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/sensors/../../services/std_types.h"




typedef signed char s8;
typedef signed short int s16;
typedef signed long int s32;


typedef unsigned char u8;
typedef unsigned short int u16;
typedef unsigned long int u32;


typedef float f32;
typedef double f64;
typedef long double f128;
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/sensors/../../services/bit_math.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/sensors/sensors_config.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/sensors/../gpio/gpio_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/sensors/../gpio/../../services/std_types.h"
#line 31 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/sensors/../gpio/gpio_interface.h"
void GPIO_SetPinDirection(unsigned char Port, u8 Pin, u8 Direction);
void GPIO_SetPinValue(u8 Port, u8 Pin, u8 Value);
u8 GPIO_GetPinValue(u8 Port, u8 Pin);
void GPIO_Init(void);
#line 9 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/sensors/sensors_interface.h"
void Sensors_Init();
unsigned char Sensor_GetMotion();
unsigned char Sensor_GetSound();
unsigned char Sensor_GetFire();
#line 4 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/SENSORS/Sensors.c"
void Sensors_Init(void)
{

 GPIO_SetPinDirection( 1 ,  7 ,  1 );


 GPIO_SetPinDirection( 1 ,  6 ,  1 );


 GPIO_SetPinDirection( 1 ,  2 ,  1 );
}


unsigned char Sensor_GetMotion(void)
{
 return GPIO_GetPinValue( 1 ,  7 );
}


unsigned char Sensor_GetSound(void)
{
 return GPIO_GetPinValue( 1 ,  6 );
}


unsigned char Sensor_GetFire(void)
{
 return !GPIO_GetPinValue( 1 , 2);
}
