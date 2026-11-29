#ifndef BX71_LIB_ISR_H_
#define BX71_LIB_ISR_H_

#include "COMMON.h"

extern uint8_t Refresh_Flag;

void ScuTimer_IRQ_Handler(void *CallBackRef);


#endif /* BX71_LIB_ISR_H_ */
