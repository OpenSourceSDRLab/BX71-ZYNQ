#ifndef BX71_LIB_SCU_TIMER_H_
#define BX71_LIB_SCU_TIMER_H_

#include "COMMON.h"

XScuTimer ScuTimer;		//Private timer

void ScuTimer_Int_Init(uint32_t Load_Val);

#endif /* BX71_LIB_SCU_TIMER_H_ */
