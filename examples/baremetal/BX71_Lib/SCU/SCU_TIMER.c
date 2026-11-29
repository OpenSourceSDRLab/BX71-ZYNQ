/**
  *****************************************************************************
  * 						Private timer library
  *****************************************************************************
  *
  * @File   : SCU_TIMER.c
  * @Version: V0.5
  * @Date   : 2022 / 05 / 30
  *
  *****************************************************************************
**/
#include "SCU_TIMER.h"

XScuTimer ScuTimer;		//Private timer


/**
  *****************************************************
  * @brief	Initialise the private timer
  * @param	Time_us		Timer interrupt period, unit is us
  * @usage	ScuTimer_Int_Init(20);	//Initialise the private timer to fire every 20us
  * @tag	This function starts the private timer with periodic interrupts; to stop it use XScuTimer_Stop(&ScuTimer);
  *****************************************************
**/
void ScuTimer_Int_Init(double Time_us)
{
	uint32_t Load_Val;
    //Timer initialisation
    XScuTimer_Config *Config;
    Config = XScuTimer_LookupConfig(XPAR_XSCUTIMER_0_DEVICE_ID);
    XScuTimer_CfgInitialize(&ScuTimer, Config,Config->BaseAddr);

    //Convert us to the timer load value
    Load_Val = ((float)CPU_CLK_HZ / 2 / 1000000 * Time_us) - 1;

    //Round for a more accurate result
    if(((uint32_t)(CPU_CLK_HZ / 2 / 100000 * Time_us))%10 >=5 )
        Load_Val++;

	//Set the auto-reload value and auto-reload mode
    XScuTimer_LoadTimer(&ScuTimer, Load_Val);
    XScuTimer_EnableAutoReload(&ScuTimer);

    //Connect to the interrupt controller
    Set_ScuGic_Link(XPAR_SCUTIMER_INTR, 0xA8, Rising_Edge_Sensitive, ScuTimer_IRQ_Handler, (void *)&ScuTimer);

    //Enable the timer interrupt
    XScuTimer_EnableInterrupt(&ScuTimer);

    //Start the counter
    XScuTimer_Start(&ScuTimer);
}
