#ifndef BX71_LIB_ISR_H_
#define BX71_LIB_ISR_H_

#include "COMMON.h"

//Flag used in the interrupt
extern volatile int All_Send_Flag;	//All-sent flag
extern volatile int All_Recv_Flag;	//All-received flag

void ScuTimer_IRQ_Handler(void *CallBackRef);

void AXI_UART0_Send_IRQ_Handler(void *CallBackRef, unsigned int EventData);
void AXI_UART0_Recv_IRQ_Handler(void *CallBackRef, unsigned int EventData);

#endif /* BX71_LIB_ISR_H_ */
