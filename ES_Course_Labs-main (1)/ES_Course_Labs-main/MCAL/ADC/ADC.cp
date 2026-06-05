#line 1 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/ADC/ADC.c"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/adc/adc_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/adc/../../services/std_types.h"




typedef signed char s8;
typedef signed short int s16;
typedef signed long int s32;


typedef unsigned char u8;
typedef unsigned short int u16;
typedef unsigned long int u32;


typedef float f32;
typedef double f64;
typedef long double f128;
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/adc/../../services/bit_math.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/adc/adc_private.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/adc/../../services/std_types.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/adc/../../services/bit_math.h"
#line 18 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/adc/adc_interface.h"
void ADC_voidInit(void);


void ADC_voidSelectChannel(u8 copy_u8Channel);

u16 ADC_Read(void);
#line 3 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/ADC/ADC.c"
void ADC_voidInit(){

 (*((volatile unsigned char*)0x9F))  = 0x80;
 ( ( (*((volatile unsigned char*)0x1F)) ) |= (1U << ( 7 )) ) ;
 ( ( (*((volatile unsigned char*)0x1F)) ) &= ~(1U << ( 6 )) ) ;

 ( ( (*((volatile unsigned char*)0x1F)) ) &= ~(1U << ( 2 )) ) ;


 ( ( (*((volatile unsigned char*)0x1F)) ) |= (1U << ( 0 )) ) ;



}
void ADC_voidSelectChannel(u8 channel)
{
  ( ( (*((volatile unsigned char*)0x1F)) ) &= ~(1U << ( 3 )) ) ;
  ( ( (*((volatile unsigned char*)0x1F)) ) &= ~(1U << ( 4 )) ) ;
  ( ( (*((volatile unsigned char*)0x1F)) ) &= ~(1U << ( 5 )) ) ;

 if(channel & 0x01)  ( ( (*((volatile unsigned char*)0x1F)) ) |= (1U << ( 3 )) ) ;
 if(channel & 0x02)  ( ( (*((volatile unsigned char*)0x1F)) ) |= (1U << ( 4 )) ) ;
 if(channel & 0x04)  ( ( (*((volatile unsigned char*)0x1F)) ) |= (1U << ( 5 )) ) ;

 Delay_us(20);
}

u16 ADC_Read(void)
{
 u16 adc_value;


  ( ( (*((volatile unsigned char*)0x1F)) ) |= (1U << ( 2 )) ) ;


 while ( ( (( (*((volatile unsigned char*)0x1F)) ) >> ( 2 )) & 1U ) );


 adc_value = ((u16) (*((volatile unsigned char*)0x1E))  << 8) |  (*((volatile unsigned char*)0x9E)) ;

 return adc_value;
}
