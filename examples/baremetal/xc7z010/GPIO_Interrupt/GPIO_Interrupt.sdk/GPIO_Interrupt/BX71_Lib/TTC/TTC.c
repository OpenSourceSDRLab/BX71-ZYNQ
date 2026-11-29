/**
  *****************************************************************************
  * 						TTC Tick timer application
  *****************************************************************************
  *
  * @File   : TTC.c
  * @Version: V0.5
  * @Date   : 2022 / 05 / 30
  *
  *****************************************************************************
**/

#include "../../BX71_Lib/TTC/TTC.h"

XTtcPs TTC0_0_Timer,TTC0_1_Timer,TTC0_2_Timer;

/**
  *****************************************************
  * @brief	TTC Initialise and start the tick interrupt
  * @param	TTC_Inst	TTC Object pointer
  * @param	DeviceID	TTC Device ID
  * @param	IntrId		Interrupt ID
  * @param	Time_Us		Timer period, unit us
  * @param	Handler		Interrupt service routine
  * @usage	//Initialise TTC0_0 as tick timer, one interrupt every 10us
  * 		TTC_Tick_Init(&TTC0_0_Timer, XPAR_XTTCPS_0_DEVICE_ID, XPS_TTC0_0_INT_ID,
  * 				10, TTC0_0_IRQ_Handler);
  * @tag	After initialisation, start counting with TTC_Tick_Start
  *****************************************************
**/
void TTC_Tick_Init(XTtcPs *TTC_Inst,int DeviceID,uint16_t IntrId,
		uint32_t Time_Us, Xil_InterruptHandler Handler)
{
	XInterval Interval;
	uint8_t Prescaler = 0;
	uint32_t Load_Val;
	uint32_t Tmp_Presc;

	XTtcPs_Config *Config;
	Config = XTtcPs_LookupConfig(DeviceID);
	XTtcPs_CfgInitialize(TTC_Inst, Config, Config->BaseAddress);

	XTtcPs_SetOptions(TTC_Inst, XTTCPS_OPTION_INTERVAL_MODE | XTTCPS_OPTION_WAVE_DISABLE);

	//Compute the interval and prescaler values for the given frequency

	Load_Val = (((float)TTC_Inst->Config.InputClockHz / 1000000) * Time_Us - 1);

	//Whether prescaling is needed
	if(Load_Val > XTTCPS_MAX_INTERVAL_COUNT) {
		//Compute the ideal prescale factor
		Tmp_Presc = Load_Val / XTTCPS_MAX_INTERVAL_COUNT;
		if(Load_Val % XTTCPS_MAX_INTERVAL_COUNT) {
			Tmp_Presc++;
		}

		//Compute the actual prescale factor
		while((2 << Prescaler) < Tmp_Presc) {
			Prescaler++;
		}
		Tmp_Presc = (2 << Prescaler);

		//Compute the actual interval from the actual prescale factor
		Interval = Load_Val / Tmp_Presc;

	} else {
		//No prescaling
		Prescaler = XTTCPS_CLK_CNTRL_PS_DISABLE;
		Interval = Load_Val;
	}

	//Set the interval and prescaler values
	XTtcPs_SetInterval(TTC_Inst, Interval);
	XTtcPs_SetPrescaler(TTC_Inst, Prescaler);

	//Connect the interrupt service routine, interrupt priority 0xB0
	Set_ScuGic_Link(IntrId, 0xB0, HIGH_Level_Sensitive,
			(Xil_ExceptionHandler)Handler, (void *)TTC_Inst);

	//Enable the interval interrupt, fired when counting completes
	XTtcPs_EnableInterrupts(TTC_Inst, XTTCPS_IXR_INTERVAL_MASK);
}

/**
  *****************************************************
  * @brief	TTC Timer starts counting
  * @param	TTC_Inst	TTC Object pointer
  * @usage	//TTC0_0 Start counting
  * 		TTC_Tick_Start(&TTC0_0_Timer);
  *****************************************************
**/
void TTC_Tick_Start(XTtcPs *TTC_Inst)
{
	//Enable timing/counting
	XTtcPs_Start(TTC_Inst);
}

/**
  *****************************************************
  * @brief	TTC Timer stops counting
  * @param	TTC_Inst	TTC Object pointer
  * @usage	//TTC0_0 Stop counting
  * 		TTC_Tick_Stop(&TTC0_0_Timer);
  *****************************************************
**/
void TTC_Tick_Stop(XTtcPs *TTC_Inst)
{
	//Disable timing/counting
	XTtcPs_Stop(TTC_Inst);

	//Reset the count value
	XTtcPs_ResetCounterValue(TTC_Inst);
}
