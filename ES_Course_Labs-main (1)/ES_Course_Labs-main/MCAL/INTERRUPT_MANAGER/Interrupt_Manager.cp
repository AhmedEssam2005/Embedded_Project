#line 1 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/INTERRUPT_MANAGER/Interrupt_Manager.c"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../ext_int/ext_int_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../ext_int/../../services/std_types.h"




typedef signed char s8;
typedef signed short int s16;
typedef signed long int s32;


typedef unsigned char u8;
typedef unsigned short int u16;
typedef unsigned long int u32;


typedef float f32;
typedef double f64;
typedef long double f128;
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../ext_int/../gpio/gpio_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../ext_int/../gpio/../../services/std_types.h"
#line 31 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../ext_int/../gpio/gpio_interface.h"
void GPIO_SetPinDirection(unsigned char Port, u8 Pin, u8 Direction);
void GPIO_SetPinValue(u8 Port, u8 Pin, u8 Value);
u8 GPIO_GetPinValue(u8 Port, u8 Pin);
void GPIO_Init(void);
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../ext_int/../../services/bit_math.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../ext_int/ext_int_config.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../ext_int/ext_int_private.h"
#line 22 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../ext_int/ext_int_interface.h"
void EXT_INT_Init(void);
void EXT_INT_Enable(void);
void EXT_INT_Disable(void);
void EXT_INT_SetEdge(u8 Edgetype);
void EXT_INT_SetCallback(void (*Callback)(void));
void EXT_INT_ISR(void);
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../timer_0/timer_0_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../timer_0/../../services/bit_math.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../timer_0/../../services/std_types.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../timer_0/timer_0_private.h"
#line 7 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../timer_0/timer_0_interface.h"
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
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/interrupt_manager/../../services/bit_math.h"
#line 6 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/INTERRUPT_MANAGER/Interrupt_Manager.c"
extern void (*EXT_INT_Callback)(void);

extern void (*TMR0_Callback) (void);

void interrupt()
{
#line 20 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/INTERRUPT_MANAGER/Interrupt_Manager.c"
 if( ( (( (*((volatile u8*)0x18B)) ) >> ( 1 )) & 1U ) )
 {
 EXT_INT_ISR();
 }

 if( ( (( (*((volatile u8*)0x18B)) ) >> (2)) & 1U ) ) {
 Timer0_ISR();
 }

}
