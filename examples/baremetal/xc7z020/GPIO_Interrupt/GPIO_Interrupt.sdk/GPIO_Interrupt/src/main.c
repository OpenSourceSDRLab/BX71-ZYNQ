#include "COMMON.h"


int main(void)
{
	//GIC General interrupt controller initialisation
	ScuGic_Init();

	//LOG Debug initialisation
	Log_Debug_Init();

	//Initialise the AXI GPIO driver
	AXI_GPIO_Init(&AXI_GPIO0, XPAR_AXI_GPIO_0_DEVICE_ID);

	//Set the KEY_S1 direction
	AXI_GPIO_SetPin_Dir(&AXI_GPIO0,XGPIO_IR_CH1_MASK,KEY_S1,INPUT);

	//Initialise the AXI GPIO interrupt
	AXI_GPIO_Intc_Init(&AXI_GPIO0,XPAR_FABRIC_AXI_GPIO_0_IP2INTC_IRPT_INTR,
			XGPIO_IR_CH1_MASK, AXI_GPIO_IRQ_Handler);

	//Initialise the PS GPIO
	PS_GPIO_Init();

	//Set PS_KEY (MIO47) as input
	PS_GPIO_SetMode(PS_KEY, INPUT, 0);

	//Initialise the PS GPIO interrupt
	PS_GPIO_Int_Init(PS_GPIO_IRQ_Handler);

	//Set the PS_KEY interrupt as edge sensitive
	PS_GPIO_SetInt(PS_KEY,XGPIOPS_IRQ_TYPE_EDGE_BOTH);

	//Set TTC0_1 as tick timer for key debounce, 10ms interrupt period, not started yet
	TTC_Tick_Init(&TTC0_1_Timer, XPAR_XTTCPS_1_DEVICE_ID, XPS_TTC0_1_INT_ID,
			10000, TTC0_1_IRQ_Handler);

	while(1)
	{

	}
	return 0;
}
