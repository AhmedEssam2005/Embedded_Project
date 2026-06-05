#include "ADC_interface.h"

void ADC_voidInit(){

ADCON1 = 0x80;   //
SET_BIT(ADCON0, ADCS1);
CLR_BIT(ADCON0, ADCS0);
// No conversion running initially
CLR_BIT(ADCON0, GO_DONE);

// Enable ADC
SET_BIT(ADCON0, ADON);



}
void ADC_voidSelectChannel(u8 channel)
{
    CLR_BIT(ADCON0, CHS0);
    CLR_BIT(ADCON0, CHS1);
    CLR_BIT(ADCON0, CHS2);

    if(channel & 0x01) SET_BIT(ADCON0, CHS0);
    if(channel & 0x02) SET_BIT(ADCON0, CHS1);
    if(channel & 0x04) SET_BIT(ADCON0, CHS2);

    Delay_us(20);
}

u16 ADC_Read(void)
{
    u16 adc_value;

    // Start conversion
    SET_BIT(ADCON0, GO_DONE);

    // Wait until conversion finishes
    while (GET_BIT(ADCON0, GO_DONE));

    // Read result correctly
    adc_value = ((u16)ADRESH << 8) | ADRESL;

    return adc_value;
}
