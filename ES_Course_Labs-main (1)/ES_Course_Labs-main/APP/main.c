/*#include "../SERVICES/STD_TYPES.h"
#include "../SERVICES/BIT_MATH.h"
#include "../HAL/LED/LED_interface.h"
#include "../MCAL/GPIO/GPIO_interface.h"
#include "../MCAL/USART/USART_Interface.h"
#include "../MCAL/EXT_INT/EXT_INT_Interface.h"
#include "../MCAL/SENSORS/Sensors_Interface.h"
//#include "../MCAL/ADC/ADC_Interface.h"
#include "../MCAL/TIMER_0/TIMER_0_Interface.h"
#define _XTAL_FREQ 8000000 */

/*
volatile u8 reset_flag = 0;
void UART_Init(unsigned int baud) {
    unsigned int x;
    TRISC.F6 = 0;
    TRISC.F7 = 1;
    x = (_XTAL_FREQ / (16 * baud)) - 1;
    SPBRG = x;
    TXSTA = 0x24;
    RCSTA = 0x90;
}

void UART_Write(char UART_data) {
    while (!TXSTA.F1);       // Wait for TRMT bit = TSR fully empty
    TXREG = UART_data;
}

void UART_Write_Text(char *text) {
    while (*text) {
        UART_Write(*text++);
    }
}
void int_Task(){

reset_flag=1;

}

    */
/*u32 last_motion = 0;
u32 last_fire   = 0;
u32 last_sound  = 0;
//u8 USART_data = 0; */
/*void Bluetooth_UART_Callback(u8 UART_data)
{
    /* //UART_Write(UART_data);
    if (UART_data == 'f')  // forward
    {
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN1, GPIO_HIGH);
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN2, GPIO_LOW);
        GPIO_SetPinValue(LED_PORT, LED_PIN, GPIO_HIGH);
    }
    else if (UART_data == 's') // stop
    {
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN1, GPIO_LOW);
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN2, GPIO_LOW);
        GPIO_SetPinValue(LED_PORT, LED_PIN, GPIO_LOW);
    }



}
/*void Timer_task(){
    // Motion task (every 500 ms)
    if (ms_counter - last_motion >= 500)
    {
        last_motion = ms_counter;
        Sensor_GetMotion();
    }

    // Fire task (every 200 ms)
    if (ms_counter - last_fire >= 200)
    {
        last_fire = ms_counter;
        Sensor_GetFire();
    }

    // Sound task (every 50 ms)
    if (ms_counter - last_sound >= 50)
    {
        last_sound = ms_counter;
        Sensor_GetSound();
    }



}


*/
 /*
void main(void)
{
    unsigned char fire;
    unsigned char motion;
    unsigned char sound;

    // -------- INIT --------
    Sensors_Init();
    EXT_INT_Init();
    EXT_INT_Enable();
    
    EXT_INT_SetCallBack(int_Task);
    UART_Init(9600);
    Delay_ms(100);

    // LED on RB5
    GPIO_SetPinDirection(GPIO_PORTB,5 , GPIO_OUTPUT);
    GPIO_SetPinValue(GPIO_PORTB, 5, GPIO_LOW);
    GPIO_SetPinDirection(GPIO_PORTB,4,GPIO_OUTPUT);
    GPIO_SetPinValue(GPIO_PORTB, 4, GPIO_LOW);

    while (1)
    {
        // ---------------- FIRE / SMOKE ----------------
        //UART_Write_Text("Running\r\n");
        fire = Sensor_GetFire();
        //GPIO_SetPinValue(GPIO_PORTB, 4, GPIO_HIGH);
        if (fire&&!reset_flag)
        {
            GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN5, GPIO_HIGH); // LED ON
            UART_Write_Text("FIRE!\r\n");
        }
        else
        {
            reset_flag=0;
            GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN5, GPIO_LOW);  // LED OFF
        }

        // ---------------- MOTION ----------------
        motion = Sensor_GetMotion();

        if (motion)
        {
            GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN4, GPIO_HIGH); // LED ON
            UART_Write_Text("MOTION:1\r\n");
        }
        else
        {
              GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN4, GPIO_LOW); // LED OFF
        }

        // ---------------- SOUND ----------------
        sound = Sensor_GetSound();

        if (sound)
        {
            UART_Write_Text("SOUND:1\r\n");
        }
        else
        {
            //UART_Write_Text("SOUND:0\r\n");
        }

        Delay_ms(200);
    }
}  */


//Timer Test
/*
volatile unsigned char overflow_count=0;
volatile unsigned char overflow_count2=0;



void interrupt_task(){
       if(overflow_count<30){
        Timer0_Reset();
        overflow_count++;

        }
        else if(overflow_count==30){
            Timer0_set(125);
            overflow_count++; }
            else{
            overflow_count=0;
            LED_Toggle(GPIO_PORTB,GPIO_PIN1);
            if(overflow_count2<2){
            overflow_count2++;

            }
            else{
            overflow_count2=0;
            LED_Toggle(GPIO_PORTB,GPIO_PIN2);

            }


        }



  }
void UART_task(void){
UART_Write("Fuck");
}

void main()
{
    u32 last_led1 = 0;
    u32 last_led2 = 0;
    u32 last_uart = 0;

    LED_Init(GPIO_PORTB, GPIO_PIN1);
    LED_Init(GPIO_PORTB, GPIO_PIN2);

    Timer0_initialize();
    Timer0_Enable();

    //TMR0_SetCallback(Timer0_ISR);

    UART_TX_init();
    UART_RX_init();

    while(1)
    {
        // -------- LED 1: 500 ms --------
        if(ms_counter - last_led1 >= 31)
        {
            last_led1 = ms_counter;
            LED_Toggle(GPIO_PORTB, GPIO_PIN1);
        }

        // -------- LED 2: 2 seconds --------
        if(ms_counter - last_led2 >= 62)
        {
            last_led2 = ms_counter;
            LED_Toggle(GPIO_PORTB, GPIO_PIN2);
        }

        // -------- UART test: 1 second --------
        if(ms_counter - last_uart >= 31)
        {
            last_uart = ms_counter;
            UART_Write('A');
        }
    }
}   */







/*void UART_Init(unsigned int baud) {
    unsigned int x;
    TRISC.F6 = 0;
    TRISC.F7 = 1;
    x = (_XTAL_FREQ / (16 * baud)) - 1;
    SPBRG = x;
    TXSTA = 0x24;
    RCSTA = 0x90;
}

void UART_Write(char UART_data) {
    while (!TXSTA.F1);       // Wait for TRMT bit = TSR fully empty
    TXREG = UART_data;
}

void UART_Write_Text(char *text) {
    while (*text) {
        UART_Write(*text++);
    }
}  */



/*u32 last_motion = 0;
u32 last_fire   = 0;
u32 last_sound  = 0;
//u8 USART_data = 0; */
/*void Bluetooth_UART_Callback(u8 UART_data)
{
    /* //UART_Write(UART_data);
    if (UART_data == 'f')  // forward
    {
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN1, GPIO_HIGH);
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN2, GPIO_LOW);
        GPIO_SetPinValue(LED_PORT, LED_PIN, GPIO_HIGH);
    }
    else if (UART_data == 's') // stop
    {
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN1, GPIO_LOW);
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN2, GPIO_LOW);
        GPIO_SetPinValue(LED_PORT, LED_PIN, GPIO_LOW);
    }



}
/*void Timer_task(){
    // Motion task (every 500 ms)
    if (ms_counter - last_motion >= 500)
    {
        last_motion = ms_counter;
        Sensor_GetMotion();
    }

    // Fire task (every 200 ms)
    if (ms_counter - last_fire >= 200)
    {
        last_fire = ms_counter;
        Sensor_GetFire();
    }

    // Sound task (every 50 ms)
    if (ms_counter - last_sound >= 50)
    {
        last_sound = ms_counter;
        Sensor_GetSound();
    }



}


*/

#include "../SERVICES/STD_TYPES.h"
#include "../SERVICES/BIT_MATH.h"
#include "../HAL/LED/LED_interface.h"
#include "../MCAL/GPIO/GPIO_interface.h"
//#include "../MCAL/USART/USART_Interface.h"
#include "../MCAL/EXT_INT/EXT_INT_Interface.h"
#include "../MCAL/SENSORS/Sensors_Interface.h"
//#include "../MCAL/ADC/ADC_Interface.h"
#include "../MCAL/TIMER_0/TIMER_0_Interface.h"
#define _XTAL_FREQ 16000000

volatile u8 reset_flag = 0;

volatile u32 counter =0;

void int_Task(){
reset_flag=1;
}

void Servo_Move_180()
{
    unsigned char i;

    for(i=0; i<1; i++) // about 400 ms
    {
        GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN0, GPIO_HIGH);
        Delay_us(2000);

        GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN0, GPIO_LOW);
        Delay_ms(18);
    }
}
/*u32 last_motion = 0;
u32 last_fire   = 0;
u32 last_sound  = 0;
//u8 USART_data = 0; */
/*void Bluetooth_UART_Callback(u8 UART_data)
{
    /* //UART_Write(UART_data);
    if (UART_data == 'f')  // forward
    {
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN1, GPIO_HIGH);
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN2, GPIO_LOW);
        GPIO_SetPinValue(LED_PORT, LED_PIN, GPIO_HIGH);
    }
    else if (UART_data == 's') // stop
    {
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN1, GPIO_LOW);
        GPIO_SetPinValue(MOTOR_PORT, MOTOR_PIN2, GPIO_LOW);
        GPIO_SetPinValue(LED_PORT, LED_PIN, GPIO_LOW);
    }



}
/*void Timer_task(){
    // Motion task (every 500 ms)
    if (ms_counter - last_motion >= 500)
    {
        last_motion = ms_counter;
        Sensor_GetMotion();
    }

    // Fire task (every 200 ms)
    if (ms_counter - last_fire >= 200)
    {
        last_fire = ms_counter;
        Sensor_GetFire();
    }

    // Sound task (every 50 ms)
    if (ms_counter - last_sound >= 50)
    {
        last_sound = ms_counter;
        Sensor_GetSound();
    }



}


*/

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
    // -------- INIT --------
    //UART_TX_Init();
    //UART_RX_Init();
    Sensors_Init();
    UART1_Init(9600);
    Timer0_initialize();
    Timer0_Enable();
    TMR0_SetCallback(TMR_counter);
    EXT_INT_Init();
    EXT_INT_Enable();
    EXT_INT_SetCallBack(int_Task);
    //UART_SetCallback(UART_Task);

    Delay_ms(100);

    // LED on RB5,RB4,RB1(managed by rpi)
    GPIO_SetPinDirection(GPIO_PORTB, 1,GPIO_OUTPUT);
    GPIO_SetPinValue(GPIO_PORTB,1,GPIO_LOW);
    GPIO_SetPinDirection(GPIO_PORTB,5 , GPIO_OUTPUT);
    GPIO_SetPinValue(GPIO_PORTB, 5, GPIO_LOW);
    GPIO_SetPinDirection(GPIO_PORTB,4,GPIO_OUTPUT);
    GPIO_SetPinValue(GPIO_PORTB, 4, GPIO_LOW);
    // Relay
    GPIO_SetPinDirection(GPIO_PORTD,1,GPIO_OUTPUT);
    GPIO_SetPinValue(GPIO_PORTD,1,GPIO_HIGH);
    // Buzzer
    GPIO_SetPinDirection(GPIO_PORTD,3,GPIO_OUTPUT);
    GPIO_SetPinValue(GPIO_PORTD,3,GPIO_LOW);
    GPIO_SetPinDirection(GPIO_PORTD, GPIO_PIN0, GPIO_OUTPUT);
    GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN0, GPIO_LOW);
    while (1)
    {
        check_UART();

        frame=0;
        // ---------------- FIRE / SMOKE ----------------
        fire = Sensor_GetFire();
        if(fire){
            GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN5, GPIO_HIGH); // LED ON
            //UART_Write_Text("FIRE!\r\n");
            //GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN1,GPIO_LOW);
            GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN3, GPIO_HIGH); //Buzzer
            reset_flag =0;
            fire_flag=0;
            if(fire_flag_positive== 0){
                fire_flag_positive=1;
                fire_debounce_counter=counter;
            }
            else if(counter-fire_debounce_counter>61){
                     GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN1, GPIO_LOW); //close valve
            }
            

        }

        else{
             fire_flag_positive=0;
             if(fire_flag == 0){
                fire_counter = counter;
                fire_flag=1;
             }
             if(reset_flag || (counter - fire_counter > 244 && fire_flag)){

                 GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN5, GPIO_LOW);
                 GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN1, GPIO_HIGH);
                 GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN3, GPIO_LOW);
                 fire_flag=0 ;

             }

        }

        motion = Sensor_GetMotion();
        sound = Sensor_GetSound();
        if(motion&&sound){
            GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN4, GPIO_HIGH); // LED ON
            //UART_Write_Text("Possible intrusion!\r\n");
            reset_flag =0;
            intrusion_flag=0;
        }

        else{
             if(intrusion_flag == 0){
                intrusion_counter = counter;
                intrusion_flag=1;
             }
             if(reset_flag || (counter - intrusion_counter > 244 && intrusion_flag)){

                 GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN4, GPIO_LOW);
                 intrusion_flag=0 ;

             }

        }


        frame |= (!fire  << 0);
        frame |= (motion << 1);
        frame |= (sound  << 2);

        // Send via UART
        UART1_Write('0' + frame);   // Converts 0-7 to ASCII '0'-'7'
        UART1_Write('\r');
        UART1_Write('\n');
        Delay_ms(200);
        //receive UART data from RPI
         // UART messages from RPi

        if(intruder_msg)
        {
        GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN1, GPIO_HIGH); // intrusion LED
        GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN3, GPIO_HIGH); // buzzer

        }
        else{
           GPIO_SetPinValue(GPIO_PORTB, GPIO_PIN1, GPIO_LOW); // intrusion LED
           GPIO_SetPinValue(GPIO_PORTD, GPIO_PIN3, GPIO_LOW); // buzzer
        
        }
        //Delay_ms(200);
    //MOTOR
    Servo_Move_180();
    Delay_ms(200);
    }
}

/*void main() {

    ADCON1 = 0x06;      // Make pins digital

    UART_TX_Init();        // Initialize UART
    Delay_ms(100);      // Allow UART to stabilize

    while(1) {

        UART_Write('a');

        Delay_ms(1000);
    }
}   */