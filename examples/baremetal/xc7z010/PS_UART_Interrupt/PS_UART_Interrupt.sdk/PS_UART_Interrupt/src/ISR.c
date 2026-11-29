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
volatile int Send_All_Flag = 0;	//All-sent flag
volatile int Recv_All_Flag = 0;	//All-received flag
volatile int TimeOut_Flag = 0;	//Timeout flag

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

/***********************************************************************************************************
 * @brief:	PS_UART1 Interrupt handler
 * @param:	CallBackRef: callback reference from the driver, here the XUartPs driver instance pointer.
 * @param:	Event: the type of event that occurred.
 * @param:	EventData: number of bytes sent or received for send and receive events.
 * @return:	None.
***********************************************************************************************************/
void PS_UART1_IRQ_Handler(void *CallBackRef, uint32_t Event, unsigned int EventData)
{
	//Send complete
	if(Event == XUARTPS_EVENT_SENT_DATA){
		Send_All_Flag = 1;
	}

	//Receive complete
	if(Event == XUARTPS_EVENT_RECV_DATA){	//If the event is a UART receive interrupt
		Recv_All_Flag = 1;
	}

	//Timeout
	if(Event == XUARTPS_EVENT_RECV_TOUT){
		TimeOut_Flag = 1;
	}

}
