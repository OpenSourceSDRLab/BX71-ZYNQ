/**
  *****************************************************************************
  * 						PS Partial GPIO application library
  *****************************************************************************
  *
  * @File   : PS_GPIO.c
  * @Version: V1.3
  * @Date   : 2022 / 06 / 01
  *
  *****************************************************************************
**/

#include "../../BX71_Lib/PS_GPIO/PS_GPIO.h"

#include "COMMON.h"

XGpioPs GpioPs;	//GPIO Instance object


/**
  *****************************************************
  * @brief	Initialise the PS MIO and EMIO
  * @usage	PS_GPIO_Init();	//Initialise the PS GPIO
  *****************************************************
**/
void PS_GPIO_Init()
{
	XGpioPs_Config *ConfigPtr;
	ConfigPtr = XGpioPs_LookupConfig(XPAR_XGPIOPS_0_DEVICE_ID);
	XGpioPs_CfgInitialize(&GpioPs, ConfigPtr, ConfigPtr->BaseAddr);
}


/**
  *****************************************************
  * @brief	Initialise the PS GPIO interrupt function
  * @param	Handler		GPIO Interrupt handler
  * @usage	//Initialise the PS GPIO interrupt function; the interrupt handler is PS_GPIO_IRQ_Handler
  * 		PS_GPIO_Int_Init((void *)PS_GPIO_IRQ_Handler);
  *****************************************************
**/
void PS_GPIO_Int_Init(XGpioPs_Handler Handler)
{
    //Connect to the interrupt controller
    Set_ScuGic_Link(XPAR_XGPIOPS_0_INTR, 0xA0, HIGH_Level_Sensitive,
    		(Xil_InterruptHandler)XGpioPs_IntrHandler, (void *)&GpioPs);

	//Set up the handler for the gpio interrupt
	XGpioPs_SetCallbackHandler(&GpioPs, (void *)&GpioPs, Handler);
}


/**
  *****************************************************
  * @brief	Enable the interrupt of a GPIO pin
  * @param	GPIO_Num	GPIO Number (MIO is 0~53, EMIO starts at 54)
  * @param	IntcMode	GPIO Interrupt trigger mode:
  * 					XGPIOPS_IRQ_TYPE_EDGE_RISING	Rising-edge triggered
  * 					XGPIOPS_IRQ_TYPE_EDGE_FALLING	Falling-edge triggered
  * 					XGPIOPS_IRQ_TYPE_EDGE_BOTH		Both-edge triggered
  * 					XGPIOPS_IRQ_TYPE_LEVEL_HIGH		High-level triggered
  * 					XGPIOPS_IRQ_TYPE_LEVEL_LOW		Low-level triggered
  * @usage	//Set MIO47 as a falling-edge interrupt
  * 		PS_GPIO_SetInt(47,XGPIOPS_IRQ_TYPE_EDGE_FALLING);
  *****************************************************
**/
void PS_GPIO_SetInt(uint8_t GPIO_Num,uint8_t IntcMode)
{
	//Set the pin interrupt mode
	XGpioPs_SetIntrTypePin(&GpioPs, GPIO_Num, IntcMode);

	//Enable the GPIO pin interrupt of the bank
	XGpioPs_IntrEnablePin(&GpioPs, GPIO_Num);
}

/**
  *****************************************************
  * @brief	Initialise mode and state of a GPIO pin
  * @param	GPIO_Num	GPIO Number (MIO is 0~53, EMIO starts at 54)
  * @param	Dir			Direction: OUTPUT or INPUT
  * @param	Data		Output level: 0 = low, 1 = high (ignored when set as input)
  * @usage	//Set GPIO46 as output, driving high
  * 		GPIO_SetMode(46, OUTPUT, 1);
  *****************************************************
**/
void PS_GPIO_SetMode(uint8_t GPIO_Num, uint8_t Dir, uint8_t Data)
{
	if(Dir == INPUT) {
		XGpioPs_SetDirectionPin(&GpioPs, GPIO_Num, 0);
	} else if(Dir == OUTPUT){
		XGpioPs_SetDirectionPin(&GpioPs, GPIO_Num, 1);
		XGpioPs_SetOutputEnablePin(&GpioPs, GPIO_Num, 1);
		XGpioPs_WritePin(&GpioPs, GPIO_Num, Data);
	}
}

/**
  *****************************************************
  * @brief	Drive a GPIO pin high/low; it must first be set to output mode with GPIO_SetMode
  * @param	GPIO_Num	GPIO Number (MIO is 0~53, EMIO starts at 54)
  * @param	Data		Output level: 0 = low, 1 = high
  * @usage	//Drive GPIO46 high
  * 		GPIO_SetPort(46, 1);
  *****************************************************
**/
void PS_GPIO_SetPort(uint8_t GPIO_Num, uint8_t Data)
{
	XGpioPs_WritePin(&GpioPs, GPIO_Num, Data);	//Output level, 0 = low, 1 = high
}

/**
  *****************************************************
  * @brief	Read the input level of a GPIO pin; it must first be set to input mode with GPIO_SetMode
  * @param	GPIO_Num	GPIO Number (MIO is 0~53, EMIO starts at 54)
  * @return	Returns the sampled GPIO level, 0 = low, 1 = high
  * @usage	//Sample the level of GPIO46 and store it in state
  * 		state = GPIO_GetPort(46, state);
  *****************************************************
**/
uint8_t PS_GPIO_GetPort(uint8_t GPIO_Num)
{
	return XGpioPs_ReadPin(&GpioPs, GPIO_Num);		//Output level, 0 = low, 1 = high
}

