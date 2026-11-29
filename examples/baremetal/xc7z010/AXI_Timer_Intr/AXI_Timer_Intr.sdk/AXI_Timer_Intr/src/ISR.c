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

volatile uint16_t Cnt0 = 0;
volatile uint16_t Cnt1 = 0;

volatile uint16_t Cnt0_Flag = 0;
volatile uint16_t Cnt1_Flag = 0;

void AXI_Timer0_IRQ_Handler(void *CallBackRef, uint8_t TmrCtrNum)
{
	//Timer0 counter 0 interrupt
	if (TmrCtrNum == TIMER_CNTR_0) {
	/* ↓↓↓User processing↓↓↓ */
		Cnt0_Flag = 1;
		Cnt0++;

	/* ↑↑↑Finish processing↑↑↑ */
	}

	//Timer0 counter 1 interrupt
	if(TmrCtrNum == TIMER_CNTR_1) {
	/* ↓↓↓User processing↓↓↓ */
		Cnt1_Flag = 1;
		Cnt1++;

	/* ↑↑↑Finish processing↑↑↑ */

	}
}


/**
  *****************************************************
  * @brief	Private timer interrupt handler
  * @tag	This function handles the private timer interrupt; add user code inside
  *****************************************************
**/
void ScuTimer_IRQ_Handler(void *CallBackRef)
{
	/* ↓↓↓User processing↓↓↓ */


	/* ↑↑↑Finish processing↑↑↑ */
    XScuTimer_ClearInterruptStatus(&ScuTimer);
}

