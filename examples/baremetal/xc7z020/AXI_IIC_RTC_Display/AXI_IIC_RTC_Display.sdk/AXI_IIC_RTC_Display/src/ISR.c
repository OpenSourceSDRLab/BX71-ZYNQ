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

uint8_t Tube_Refresh_Flag = 1;	//7-segment digit refresh flag
uint8_t RTC_Refresh_Flag = 1;	//7-segment digit refresh flag
uint32_t Times_500ms = 0;	//500ms Timing flag

/**
  *****************************************************
  * @brief	Private timer interrupt handler
  * @tag	This function handles the private timer interrupt; add user code inside
  *****************************************************
**/
void ScuTimer_IRQ_Handler(void *CallBackRef)
{
	/* ↓↓↓User processing↓↓↓ */
	Tube_Refresh_Flag = 1;

	if(Times_500ms >= 499) {
		RTC_Refresh_Flag = 1;
		Times_500ms = 0;
	} else {
		Times_500ms++;
	}
	/* ↑↑↑Finish processing↑↑↑ */
    XScuTimer_ClearInterruptStatus(&ScuTimer);
}

