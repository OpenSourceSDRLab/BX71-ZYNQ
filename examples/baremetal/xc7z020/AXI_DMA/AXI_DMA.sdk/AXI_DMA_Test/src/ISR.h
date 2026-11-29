#ifndef BX71_LIB_ISR_H_
#define BX71_LIB_ISR_H_

#include "COMMON.h"

extern volatile int TxDone;
extern volatile int RxDone;
extern volatile int Error;

void TxIntrHandler(void *Callback);
void RxIntrHandler(void *Callback);

void ScuTimer_IRQ_Handler(void *CallBackRef);

#endif /* BX71_LIB_ISR_H_ */
