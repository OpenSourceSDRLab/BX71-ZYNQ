#ifndef BX71_LIB_SCU_GIC_H_
#define BX71_LIB_SCU_GIC_H_


#include "COMMON.h"


#define	HIGH_Level_Sensitive	0x01	//High-level sensitive (1)
#define	Rising_Edge_Sensitive	0x03	//Rising-edge sensitive (0->1)

XScuGic ScuGic;	//General interrupt controller

void ScuGic_Init();
void Set_ScuGic_Link(uint16_t IntrId, uint8_t Priority, uint8_t Trigger,
		Xil_InterruptHandler Handler, void *CallBackRef);

#endif /* BX71_LIB_SCU_GIC_H_ */
