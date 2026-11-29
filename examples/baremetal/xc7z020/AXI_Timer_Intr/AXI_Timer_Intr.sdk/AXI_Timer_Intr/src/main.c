/**
  *****************************************************************************
  * 				Create an AXI TIMER IP core and use its timer interrupt
  *****************************************************************************
  *
  * @File   : main.c
  * @Version: V1.0
  * @Date   : 2022 / 05 / 19
  *
  *****************************************************************************
**/
#include "COMMON.h"


int main(void)
{
	//Initialise the general interrupt controller
	ScuGic_Init();
	//Timer initialisation
	AXI_Timer_Init(&AXI_Timer0,XPAR_TMRCTR_0_DEVICE_ID);
	//Timer interrupt initialisation
	AXI_Timer_Int_Init(&AXI_Timer0,TMRCTR_INTERRUPT_ID,AXI_Timer0_IRQ_Handler);
	//Timer counter 0: interrupt mode, auto reload, counting down, period 1s
	AXI_Timer_SetOption(&AXI_Timer0,TIMER_CNTR_0, XTC_INT_MODE_OPTION |
			XTC_AUTO_RELOAD_OPTION | XTC_DOWN_COUNT_OPTION,RELOAD_VAL_S(1));
	//Timer counter 1: interrupt mode, auto reload, counting down, period 0.5s
	AXI_Timer_SetOption(&AXI_Timer0,TIMER_CNTR_1, XTC_INT_MODE_OPTION |
			XTC_AUTO_RELOAD_OPTION | XTC_DOWN_COUNT_OPTION,RELOAD_VAL_S(0.5));

	while(1) {
		//Check the flag of counter 0
		if(Cnt0_Flag) {
			Cnt0_Flag = 0;	//Clear the flag

			printf("Timer0:%d\n",Cnt0);
		}
		//Check the flag of counter 1
		if(Cnt1_Flag) {
			Cnt1_Flag = 0;	//Clear the flag

			printf("Timer1:%d\n",Cnt1);
		}
	}
	return 0;
}
