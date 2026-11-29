#ifndef BX71_LIB_ISR_H_
#define BX71_LIB_ISR_H_

#include "COMMON.h"

//Flag used in the interrupt
extern volatile int Send_All_Flag;	//All-sent flag
extern volatile int Recv_All_Flag;	//All-received flag
extern volatile int TimeOut_Flag;	//Timeout flag

void ScuTimer_IRQ_Handler(void *CallBackRef);

void PS_UART1_IRQ_Handler(void *CallBackRef, uint32_t Event, unsigned int EventData);

#endif /* BX71_LIB_ISR_H_ */
