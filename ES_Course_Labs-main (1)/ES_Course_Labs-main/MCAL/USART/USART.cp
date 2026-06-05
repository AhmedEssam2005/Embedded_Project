#line 1 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/USART/USART.c"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/usart/usart_interface.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/usart/usart_private.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/usart/usart_config.h"
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/usart/../../services/std_types.h"




typedef signed char s8;
typedef signed short int s16;
typedef signed long int s32;


typedef unsigned char u8;
typedef unsigned short int u16;
typedef unsigned long int u32;


typedef float f32;
typedef double f64;
typedef long double f128;
#line 1 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/usart/../../services/bit_math.h"
#line 10 "e:/es_course_labs-main (1)/es_course_labs-main/mcal/usart/usart_interface.h"
void UART_RX_Init(void);
void UART_TX_Init(void);


void UART_Write(u8 Data);
void UART_Write_Text(char *text);
u8 UART_Read(void);


u8 UART_TX_Empty(void);

void UART_SetCallback(void (*Callback)(u8));
void UART_ISR(void);
#line 8 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/USART/USART.c"
void (*UART_Callback)(u8) = 0;
#line 14 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/USART/USART.c"
void UART_RX_Init(void)
{

  ( (TXSTA) |= (1U << (BRGH)) ) ;

 SPBRG = 103;

  ( (TXSTA) &= ~(1U << (SYNC)) ) ;

  ( (RCSTA) |= (1U << (SPEN)) ) ;

  ( (RCSTA) |= (1U << (CREN)) ) ;

  ( (PIE1) |= (1U << (RCIE)) ) ;

  ( (INTCON) |= (1U << (PEIE)) ) ;
  ( (INTCON) |= (1U << (GIE)) ) ;
}
#line 37 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/USART/USART.c"
void UART_TX_Init(void)
{

  ( (TXSTA) |= (1U << (BRGH)) ) ;

 SPBRG = 103;

  ( (TXSTA) &= ~(1U << (SYNC)) ) ;

  ( (RCSTA) |= (1U << (SPEN)) ) ;

  ( (TXSTA) |= (1U << (TXEN)) ) ;
}
#line 55 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/USART/USART.c"
void UART_Write(u8 Data)
{

 while(! ( ((TXSTA) >> (TRMT)) & 1U ) );

 TXREG = Data;
}
#line 67 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/USART/USART.c"
u8 UART_Read(void)
{

 while(! ( ((PIR1) >> (RCIF)) & 1U ) );

 return RCREG;
}
#line 79 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/USART/USART.c"
u8 UART_TX_Empty(void)
{

 return  ( ((TXSTA) >> (TRMT)) & 1U ) ;
}
#line 89 "E:/ES_Course_Labs-main (1)/ES_Course_Labs-main/MCAL/USART/USART.c"
void UART_SetCallback(void (*Callback)(u8))
{

 if(Callback != 0)
 {
 UART_Callback = Callback;
 }

}


void UART_ISR(void)
{

 u8 UART_data = RCREG;
 if(UART_Callback != 0)
 {
 UART_Callback(UART_data);
 }

}
