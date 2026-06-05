#include "TIMER_0_INTERFACE.h"

volatile u32 ms_counter = 0;
void Timer0_initialize()
{
 OPTION_REG &= 0xF8;   // clear prescaler bits
 OPTION_REG |= 0x07;   // set 1:256
 CLR_BIT(OPTION_REG,3); //PSA
 CLR_BIT(OPTION_REG,5); //T0CS
 CLR_BIT(INTCON,2); //T0IF
 TMR0=0;
}
void Timer0_Enable(void)
{
    SET_BIT(INTCON,5);   // T0IE
    SET_BIT(INTCON,7);   // GIE
}
void Timer0_Disable(void)
{
    CLR_BIT(INTCON,5);   // T0IE
}
static void (*TMR0_Callback)(void) = 0;

void TMR0_SetCallback(void (*ptr)(void))
{
    TMR0_Callback = ptr;
}
void Timer0_ISR(){

     Tmr_clr_flag();
     ms_counter++;
     TMR0=0;
     if(TMR0_Callback != 0)
     {
      TMR0_Callback();
        }


}


void Timer0_Reset(){
     TMR0=0;

}
void Timer0_Set(u8 value){
TMR0=value;

}



u8 Tmr_get_flag(){
return GET_BIT(INTCON,2);
}
void Tmr_set_flag(){
SET_BIT(INTCON,2);
}
void Tmr_clr_flag(){
CLR_BIT(INTCON,T0IF);

}

/*void interrupt(){

  Tmr_clr_flag();
  //Timer0_Set(240);
  //ms_counter++;
  if(TMR0_Callback){
  
       TMR0_Callback();
  }
  
} */