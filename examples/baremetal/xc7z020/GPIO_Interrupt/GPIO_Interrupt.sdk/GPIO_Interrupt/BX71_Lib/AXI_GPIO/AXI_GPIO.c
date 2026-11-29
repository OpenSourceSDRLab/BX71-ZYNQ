/**
  *****************************************************************************
  * 						AXI_GPIO Library (for the BX71 board)
  *****************************************************************************
  *
  * @File   : AXI_GPIO.c
  * @Version: V1.3
  * @Date   : 2021 / 12 / 23
  *
  *****************************************************************************
**/

#include "../../BX71_Lib/AXI_GPIO/AXI_GPIO.h"

//AXI GPIO Object
XGpio AXI_GPIO0;

/*****************************************************************************
**  @brief	Initialise AXI_GPIO
**  @param	InstPtr		GPIO Instance pointer
**  @param	DeviceId	GPIO Device ID
**	Sample:	AXI_GPIO_Init(&AXI_GPIO0,GPIO_0_ID);	//Initialise AXI GPIO0
*****************************************************************************/
void AXI_GPIO_Init(XGpio *InstPtr, uint16_t DeviceId)
{
	XGpio_Initialize(InstPtr, DeviceId);
}

/**
  *****************************************************
  * @brief	Initialise the AXI_GPIO interrupt
  * @param	InstPtr		AXI_GPIO Object pointer
  * @param	IntrId		Interrupt ID
  * @param	Mask		Channel mask
  * 					XGPIO_IR_CH1_MASK -> Channel 1
  * 					XGPIO_IR_CH2_MASK -> Channel 2
  * 					XGPIO_IR_MASK -> Channel 1 and channel 2
  * @param	Handler		Interrupt service routine
  * @usage	//AXI_GPIO Interrupt initialisation, only channel 1 enabled; the service routine is AXI_GPIO_IRQ_Handler
  * 		AXI_GPIO_Intc_Init(&AXI_GPIO0,XPAR_FABRIC_AXI_GPIO_0_IP2INTC_IRPT_INTR,
  * 				XGPIO_IR_CH1_MASK,AXI_GPIO_IRQ_Handler);
  *****************************************************
**/
void AXI_GPIO_Intc_Init(XGpio *InstPtr,uint16_t IntrId, uint32_t Mask,
		Xil_InterruptHandler Handler)
{
	Set_ScuGic_Link(IntrId, 0xA0, HIGH_Level_Sensitive,
			Handler, (void *)InstPtr);

	//Enable the GPIO channel interrupt and the GPIO device interrupt
	XGpio_InterruptEnable(InstPtr, Mask);
	XGpio_InterruptGlobalEnable(InstPtr);
}

/*****************************************************************************
**  @brief	Change the direction of one PIN of an AXI GPIO channel
**  @param	InstPtr		GPIO Instance pointer
**  @param	Channel		GPIO Channel, 1 or 2
**  @param	GPIO_Num	GPIO pin number, 0~31
**  @param	Dir			Direction: OUTPUT(0) or INPUT(1)
**  Sample:	//Set port 0 of channel 1 of Gpio0 as output
**  		AXI_GPIO_SetPin_Dir(&AXI_GPIO0, XGPIO_IR_CH1_MASK, 0, OUTPUT);
*****************************************************************************/
void AXI_GPIO_SetPin_Dir(XGpio *InstPtr, uint8_t Channel, uint8_t GPIO_Num, uint8_t Dir)
{
	uint32_t Mode;
	Mode = XGpio_GetDataDirection(InstPtr, Channel);
	if(Dir == INPUT)
		Mode = Mode | (1 << GPIO_Num);//Set the corresponding pin bit to 1
	else if(Dir == OUTPUT)
		Mode = Mode & (~(1 << GPIO_Num));//Set the corresponding pin bit to 0
	XGpio_SetDataDirection(InstPtr, Channel, Mode);
}

/*****************************************************************************
**  @brief	Drive a GPIO pin high/low; it must first be set to output mode
**  @param	InstPtr		GPIO Instance pointer
**  @param	Channel		GPIO Channel, 1 or 2
**  @param	GPIO_Num	GPIO Pin number, 0~31
**  @param	Data		Output level: 0 = low, 1 = high
**  Sample:	//Drive pin 1 of channel 1 of GPIO0 high
**  		AXI_GPIO_SetPort(&AXI_GPIO0, XGPIO_IR_CH1_MASK, 1, 1);
*****************************************************************************/
void AXI_GPIO_SetPin(XGpio *InstPtr, uint8_t Channel, uint8_t GPIO_Num, uint32_t Data)
{
	if(Data)
		XGpio_DiscreteSet(InstPtr,Channel,1 << GPIO_Num);
	else
		XGpio_DiscreteClear(InstPtr,Channel,1 << GPIO_Num);
}
/*****************************************************************************
**  @brief	Read the input level of a GPIO pin; it must first be set to input mode
**  @param	InstPtr		GPIO Instance pointer
**  @param	Channel		GPIO Channel, 1 or 2
**  @param	GPIO_Num	GPIO Pin number, starting at 0
**  @return Returns the sampled GPIO level, 0 = low, 1 = high
**  Sample:	//Sample pin 1 of channel 1 of GPIO0 and store it in state
**  		state = AXI_GPIO_GetPort(&Gpio0, XGPIO_IR_CH1_MASK, 1);
*****************************************************************************/
uint8_t AXI_GPIO_GetPin(XGpio *InstPtr, uint8_t Channel, uint8_t GPIO_Num)
{
	uint32_t State;
	State = XGpio_DiscreteRead(InstPtr,Channel);
	State = (State >> GPIO_Num) & 0x1;
	return State;
}

/*****************************************************************************
**  @brief	Set mode and state of an AXI GPIO channel
**  @param	InstPtr		GPIO Instance pointer
**  @param	Channel		GPIO Channel, 1 or 2
**  @param	Dir			Direction: 0 output, 1 input; one bit per pin
**  @param	Data		Output level: 0 low, 1 high; one bit per pin
**  Sample:	//Set all of channel 1 of Gpio0 as outputs, all low
**  		AXI_GPIO_Set_Channel(&AXI_GPIO0, XGPIO_IR_CH1_MASK, 0, 0);
*****************************************************************************/
void AXI_GPIO_Set_Channel(XGpio *InstPtr, uint8_t Channel, uint32_t Dri, uint32_t Data)
{
	XGpio_SetDataDirection(InstPtr, Channel, Dri);
	XGpio_DiscreteWrite(InstPtr, Channel, Data);
}
