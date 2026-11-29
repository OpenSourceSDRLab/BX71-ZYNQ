/*
 * Keys control LEDs using PS_GPIO:
 * PS side key pressed: PL side LED on, off when released
 * PL side key pressed: PS side LED on, off when released
*/
#include "COMMON.h"

int main(void)
{
    uint8_t State;   //Level of the key (MIO47): 0 low, 1 high

    PS_GPIO_Init(); //Initialise the PS MIO and EMIO
    //Set PS_LED (MIO7) as output, initially low
    PS_GPIO_SetMode(PS_LED, OUTPUT, 0);
    //Set PL_LED (EMIO0) as output, initially low
    PS_GPIO_SetMode(PL_LED, OUTPUT, 0);
    PS_GPIO_SetMode(PS_KEY, INPUT, 0); //Set PS_KEY (MIO47) as input
    PS_GPIO_SetMode(PL_KEY, INPUT, 0); //Set PL_KEY (EMIO1) as input

    while(1)
    {
        State = PS_GPIO_GetPort(PS_KEY);   //Read PS_KEY into State
        PS_GPIO_SetPort(PL_LED,!State);    //Output the inverse of State on PL_LED
        State = PS_GPIO_GetPort(PL_KEY);   //Read PL_KEY into State
        PS_GPIO_SetPort(PS_LED,!State);    //Output the inverse of State on PS_LED
    }
    return 0;
}
