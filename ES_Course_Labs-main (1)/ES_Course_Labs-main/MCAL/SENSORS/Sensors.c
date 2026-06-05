#include "Sensors_Interface.h"

// ---------------- INIT ----------------
void Sensors_Init(void)
{
    // Motion
    GPIO_SetPinDirection(GPIO_PORTB, MOTION_PIN, GPIO_INPUT);

    // Sound (Digital)
    GPIO_SetPinDirection(GPIO_PORTB, SOUND_PIN, GPIO_INPUT);

    // Fire (Digital)
    GPIO_SetPinDirection(GPIO_PORTB, FIRE_PIN, GPIO_INPUT);
}

// ---------------- MOTION ----------------
unsigned char Sensor_GetMotion(void)
{
    return GPIO_GetPinValue(GPIO_PORTB, MOTION_PIN);
}

// ---------------- SOUND ----------------
unsigned char Sensor_GetSound(void)
{
    return GPIO_GetPinValue(GPIO_PORTB, SOUND_PIN);
}

// ---------------- FIRE ----------------
unsigned char Sensor_GetFire(void)
{
    return !GPIO_GetPinValue(GPIO_PORTB, 2);
}