/**
  *****************************************************************************
  * 						General interrupt controller library
  *****************************************************************************
  *
  * @File   : SCU_GIC.c
  * @Version: V0.5
  * @Date   : 2022 / 05 / 30
  *
  *****************************************************************************
**/
#include "../../BX71_Lib/SCU/SCU_GIC.h"

XScuGic ScuGic;	//General interrupt controller object

/**
  *****************************************************
  * @brief	Initialise the general interrupt controller
  * @usage	ScuGic_Init();	//Initialise the general interrupt controller
  * @tag	Interrupts can only be connected after the general interrupt controller is initialised
  *****************************************************
**/
void ScuGic_Init()
{
	XScuGic_Config *IntcConfig;
	IntcConfig = XScuGic_LookupConfig(XPAR_SCUGIC_SINGLE_DEVICE_ID);
	XScuGic_CfgInitialize(&ScuGic, IntcConfig,IntcConfig->CpuBaseAddress);

	Xil_ExceptionInit();
	Xil_ExceptionRegisterHandler(XIL_EXCEPTION_ID_INT,
			(Xil_ExceptionHandler)XScuGic_InterruptHandler,&ScuGic);
	Xil_ExceptionEnable();
}

/**
  *****************************************************
  * @brief	Connect the interrupt to the general interrupt controller
  * @param	IntrId		Interrupt request ID
  * @param	Priority	Interrupt priority, upper 5 bits valid; larger value means lower priority
  * @param	Trigger		Interrupt trigger mode:
  * 							High-level triggered -> HIGH_Level_Sensitive
  * 							Rising-edge triggered -> Rising_Edge_Sensitive
  * @param	Handler		Interrupt service routine
  * @param	CallBackRef	Callback reference, usually a pointer to the driver instance
  * @usage	//Connect XPAR_SCUTIMER_INTR to the interrupt controller; the interrupt service routine is ScuTimer_IRQ_Handler
  * 		Set_ScuGic_Link(XPAR_SCUTIMER_INTR, 0xA8, HIGH_Level_Sensitive,
  * 			ScuTimer_IRQ_Handler, (void *)&ScuTimer);
  *****************************************************
**/
void Set_ScuGic_Link(uint16_t IntrId, uint8_t Priority, uint8_t Trigger,
		Xil_InterruptHandler Handler, void *CallBackRef)
{
	XScuGic_SetPriorityTriggerType(&ScuGic, IntrId, Priority, Trigger);
	XScuGic_Connect(&ScuGic, IntrId,
			(Xil_ExceptionHandler)Handler,CallBackRef);
	XScuGic_Enable(&ScuGic, IntrId);
}
