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

//Flag used in the interrupt
volatile int All_Send_Flag = 0;	//All-sent flag
volatile int All_Recv_Flag = 0;	//All-received flag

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


void AXI_UART0_Send_IRQ_Handler(void *CallBackRef, unsigned int EventData)
{
	/* ↓↓↓User processing↓↓↓ */
	All_Send_Flag = 1;
	/* ↑↑↑Finish processing↑↑↑ */
}

void AXI_UART0_Recv_IRQ_Handler(void *CallBackRef, unsigned int EventData)
{
	/* ↓↓↓User processing↓↓↓ */
	All_Recv_Flag = 1;
	/* ↑↑↑Finish processing↑↑↑ */
}
