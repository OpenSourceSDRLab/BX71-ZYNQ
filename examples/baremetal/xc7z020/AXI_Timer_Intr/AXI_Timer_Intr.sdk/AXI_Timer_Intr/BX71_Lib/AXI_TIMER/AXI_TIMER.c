/**
  *****************************************************************************
  * 					AXI TIMER IP core timer interrupt application library
  *****************************************************************************
  *
  * @File   : AXI_Timer.c
  * @Version: V1.0
  * @Date   : 2022 / 05 / 19
  *
  *****************************************************************************
**/

#include "../../BX71_Lib/AXI_TIMER/AXI_TIMER.h"

XTmrCtr AXI_Timer0;		//Timer instance


/**
  *****************************************************
  * @brief	Initialise the AXI_Timer device
  * @param	TmrCtrInstPtr	Timer Object pointer
  * @param	DevId			Timer Device ID
  * @usage	//Timer initialisation
  * 		AXI_Timer_Init(&Timer0,XPAR_TMRCTR_0_DEVICE_ID);
  *****************************************************
**/
void AXI_Timer_Init(XTmrCtr *TmrCtrInstPtr,uint16_t DevId)
{
	XTmrCtr_Initialize(TmrCtrInstPtr, DevId);
}


/**
  *****************************************************
  * @brief	Initialise the AXI_Timer interrupt
  * @param	TmrCtrInstPtr	Timer Object pointer
  * @param	IntDevId		Interrupt device ID
  * @param	IntrId			Interrupt ID
  * @param	Timer_Handler	Timer interrupt service routine
  * @usage	//Initialise the timer interrupt; the service routine is AXI_Timer0_Handler
  * 		AXI_Timer_Int_Init(&Timer0,TMRCTR_INTERRUPT_ID,AXI_Timer0_Handler);
  *****************************************************
**/
void AXI_Timer_Int_Init(XTmrCtr *TmrCtrInstPtr,uint16_t IntrId,XTmrCtr_Handler Timer_Handler)
{
	Set_ScuGic_Link(IntrId, 0xA8, HIGH_Level_Sensitive, XTmrCtr_InterruptHandler, TmrCtrInstPtr);
	XTmrCtr_SetHandler(TmrCtrInstPtr, Timer_Handler,TmrCtrInstPtr);
}

/**
  *****************************************************
  * @brief	Set the AXI_Timer configuration
  * @param	TmrCtrInstPtr	Timer Object pointer
  * @param	TmrCtrNum		AXI_Timer Counter: 0 for counter 0, 1 for counter 1
  * @param	Mode			Timer Mode configuration
  * Available modes: XTC_CASCADE_MODE_OPTION  enable cascade mode, only for TCSRO
  *					XTC_ENABLE_ALL_OPTION		Enable all timer counters at once
  *                 XTC_DOWN_COUNT_OPTION		count down (default is up)
  *                 XTC_CAPTURE_MODE_OPTION		input capture mode (default is compare mode)
  *                 XTC_INT_MODE_OPTION			Enable the timer interrupt, fired when counting down reaches 0 or counting up overflows
  *                 XTC_AUTO_RELOAD_OPTION		Enable auto reload
  *                 XTC_EXT_COMPARE_OPTION		Enable the external compare output
  * @param	Reload_Val		Load value; it counts up or down by 1 each CLK, supplied to the AXI_TIMER IP core externally
  * @usage	//Timer counter 0 in interrupt mode, auto reload, counting down
  * 		AXI_Timer_SetOption(&Timer0,TIMER_CNTR_0, XTC_INT_MODE_OPTION |
  *				XTC_AUTO_RELOAD_OPTION | XTC_DOWN_COUNT_OPTION,RELOAD_VALUE);
  *****************************************************
**/
void AXI_Timer_SetOption(XTmrCtr *TmrCtrInstPtr,uint8_t TmrCtrNum,uint32_t Mode,uint32_t Reload_Val)
{
	XTmrCtr_SetOptions(TmrCtrInstPtr, TmrCtrNum, Mode);

	//Set the reload value, loaded when the counter starts
	XTmrCtr_SetResetValue(TmrCtrInstPtr, TmrCtrNum, Reload_Val);

	//Start the counter
	XTmrCtr_Start(TmrCtrInstPtr, TmrCtrNum);
}
