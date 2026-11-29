#include"COMMON.h"
int main(void)
{
	uint32_t State;
	AXI_GPIO_Init(&AXI_GPIO0,GPIO_0_ID);	//Initialise AXI GPIO0
	AXI_GPIO_Set_Channel(&AXI_GPIO0, XGPIO_IR_CH1_MASK, 0xFF, 0);//Set channel 1 as input

	while(1){
		State = XGpio_DiscreteRead(&AXI_GPIO0,XGPIO_IR_CH1_MASK);//Read channel 1
		AXI_GPIO_Set_Channel(&AXI_GPIO0, XGPIO_IR_CH2_MASK, 0, State);//Set channel 2 as output and output the value read from channel 1
	}
	return 0;
}
