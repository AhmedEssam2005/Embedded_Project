#ifndef SENSORS_INTERFACE_H
#define SENSORS_INTERFACE_H
#include "../../SERVICES/STD_TYPES.h"
#include "../../SERVICES/BIT_MATH.h"
#include "Sensors_config.h"
#include "../GPIO/GPIO_interface.h"


void Sensors_Init();
unsigned char Sensor_GetMotion();
unsigned char Sensor_GetSound();
unsigned char Sensor_GetFire();

#endif