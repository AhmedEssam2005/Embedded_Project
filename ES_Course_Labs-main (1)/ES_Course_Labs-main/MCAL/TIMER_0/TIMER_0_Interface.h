#ifndef TIMER_0_INTERFACE_H
#define TIMER_0_INTERFACE_H
#include "../../SERVICES/BIT_MATH.h"
#include "../../SERVICES/STD_TYPES.h"
#include "TIMER_0_Private.h"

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
#endif