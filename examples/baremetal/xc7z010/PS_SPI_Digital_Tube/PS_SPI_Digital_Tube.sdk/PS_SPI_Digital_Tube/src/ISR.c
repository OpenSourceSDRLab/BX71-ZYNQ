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

uint8_t Refresh_Flag = 0;	//7-segment digit refresh flag

/**
  *****************************************************
  * @brief	Private timer interrupt handler
  * @tag	This function handles the private timer interrupt; add user code inside
  *****************************************************
**/
void ScuTimer_IRQ_Handler(void *CallBackRef)
{
	/* ↓↓↓User processing↓↓↓ */
	Refresh_Flag = 1;

	/* ↑↑↑Finish processing↑↑↑ */
    XScuTimer_ClearInterruptStatus(&ScuTimer);
}
