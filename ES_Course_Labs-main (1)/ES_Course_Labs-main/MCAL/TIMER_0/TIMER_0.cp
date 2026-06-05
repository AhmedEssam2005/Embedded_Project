#line 1 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/TIMER_0/TIMER_0.c"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/timer_0/timer_0_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/timer_0/../../services/bit_math.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/timer_0/../../services/std_types.h"




typedef signed char s8;
typedef signed short int s16;
typedef signed long int s32;


typedef unsigned char u8;
typedef unsigned short int u16;
typedef unsigned long int u32;


typedef float f32;
typedef double f64;
typedef long double f128;
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/timer_0/timer_0_private.h"
#line 7 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/timer_0/timer_0_interface.h"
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
#line 3 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/TIMER_0/TIMER_0.c"
volatile u32 ms_counter = 0;
void Timer0_initialize()
{
 OPTION_REG &= 0xF8;
 OPTION_REG |= 0x07;
  ( (OPTION_REG) &= ~(1U << (3)) ) ;
  ( (OPTION_REG) &= ~(1U << (5)) ) ;
  ( (INTCON) &= ~(1U << (2)) ) ;
  (*(volatile u8*)0x01) =0;
}
void Timer0_Enable(void)
{
  ( (INTCON) |= (1U << (5)) ) ;
  ( (INTCON) |= (1U << (7)) ) ;
}
void Timer0_Disable(void)
{
  ( (INTCON) &= ~(1U << (5)) ) ;
}
static void (*TMR0_Callback)(void) = 0;

void TMR0_SetCallback(void (*ptr)(void))
{
 TMR0_Callback = ptr;
}
void Timer0_ISR(){

 Tmr_clr_flag();
 ms_counter++;
  (*(volatile u8*)0x01) =0;
 if(TMR0_Callback != 0)
 {
 TMR0_Callback();
 }


}


void Timer0_Reset(){
  (*(volatile u8*)0x01) =0;

}
void Timer0_Set(u8 value){
 (*(volatile u8*)0x01) =value;

}



u8 Tmr_get_flag(){
return  ( ((INTCON) >> (2)) & 1U ) ;
}
void Tmr_set_flag(){
 ( (INTCON) |= (1U << (2)) ) ;
}
void Tmr_clr_flag(){
 ( (INTCON) &= ~(1U << ( 2 )) ) ;

}
