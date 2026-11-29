/**
  *****************************************************************************
  * 					Holds the user interrupt handlers so they are managed in one place
  *****************************************************************************
  *
  * @File   : ISR.c
  * @Version: V0.5
  * @Date   : 2022 / 06 / 01
  *
  *****************************************************************************
**/

#include "ISR.h"

extern uint8_t Dig_Data[8][2];
extern uint8_t ADC_Channel;
static uint8_t i,Flag_200ms;	//200ms Flag


/**
  *****************************************************
  * @brief	Private timer interrupt handler
  * @tag	This function handles the private timer interrupt; add user code inside
  *****************************************************
**/
void ScuTimer_IRQ_Handler(void *CallBackRef)
{
	/* ↓↓↓User processing↓↓↓ */

    //Check the keys every 200ms
    if (Flag_200ms < 100) {
    	Flag_200ms++;
    } else {
    	Flag_200ms = 0;
    	if((!PS_GPIO_GetPort(54)) && ADC_Channel < 7)
    		ADC_Channel++;
    	else if ((!PS_GPIO_GetPort(55)) && ADC_Channel > 0)
    		ADC_Channel--;
    }

    //Every 2ms write digit i of the display over SPI
	PS_SPI_Transfer(&SPI1, 0, 0,Dig_Data[i], 2);
	if(i<8)
		i++;
	else
		i = 0;

	/* ↑↑↑Finish processing↑↑↑ */
    XScuTimer_ClearInterruptStatus(&ScuTimer);
}
