/**
  *****************************************************************************
  * 						PS Partial UART library
  *****************************************************************************
  *
  * @File   : PS_UART.c
  * @Version: V1.3
  * @Date   : 2021 / 11 / 04
  *
  *****************************************************************************
**/


#include "../../BX71_Lib/PS_UART/PS_UART.h"

XUartPs UartPs1;			//UART Device instance



/***********************************************************************************************************
 * @brief:	Initialise the PS_UART device
 * @param:	UartInstPtr		UART Object
 * @param:	DeviceId		UART Device ID
 * @param:	UART_Mode		UART Mode selection
 * @param:	BaudRate		Set the baud rate
 * Available modes: XUARTPS_OPER_MODE_NORMAL  normal mode
 * 					XUARTPS_OPER_MODE_AUTO_ECHO		automatic echo mode
 * 					XUARTPS_OPER_MODE_LOCAL_LOOP	local loopback mode
 * 					XUARTPS_OPER_MODE_REMOTE_LOOP	remote loopback mode
 * 			//Initialise UartPs1 in normal mode, baud rate 115200
 * Sample:	PS_UART_Init(&UartPs1,XPAR_PS7_UART_1_DEVICE_ID, XUARTPS_OPER_MODE_NORMAL, 115200);
***********************************************************************************************************/
void PS_UART_Init(XUartPs *UartInstPtr,uint16_t DeviceId, uint8_t UART_Mode, uint32_t BaudRate)
{
	XUartPs_Config *Config;
	Config = XUartPs_LookupConfig(DeviceId);
	XUartPs_CfgInitialize(UartInstPtr, Config, Config->BaseAddress);

	//Set the baud rate
	XUartPs_SetBaudRate(UartInstPtr, BaudRate);

	//Set the UART mode
	XUartPs_SetOperMode(UartInstPtr, UART_Mode);
}

/***********************************************************************************************************
 * @brief:	Initialise the PS UART interrupt (the PS UART must be initialised first)
 * @param:	UartInstPtr	UART Object
 * @param:	UartIntrId		UART Interrupt ID
 * @param:	RecvTimeout		Receive timeout (when set to n, a timeout interrupt fires if no data arrives within nx4 character times;
 * 							0 disables it)
 * @return:	None
 * Sample:	PS_UART_Intr_Init(&UartPs1, PS_UART1_IRQ_ID, 8, (void *)PS_UART1_IRQ_Handler);
 * 			//Initialise the PS UART interrupt: object UartPs, interrupt ID UART1_IRQ_ID, receive timeout 32 characters
***********************************************************************************************************/
void PS_UART_Intr_Init(XUartPs *UartInstPtr,uint16_t UartIntrId, uint8_t RecvTimeout, Xil_InterruptHandler Handler)
{
	uint32_t IntrMask;

	Set_ScuGic_Link(UartIntrId, 0xA8, HIGH_Level_Sensitive,
			(Xil_ExceptionHandler)XUartPs_InterruptHandler, (void *)UartInstPtr);

	//Set the UART handler, called from interrupt context when data is sent or received;
	//pass a pointer to the UART driver instance as callback reference so the handler can access it
	XUartPs_SetHandler(UartInstPtr, (XUartPs_Handler)Handler, UartInstPtr);

	//Configure the UART interrupt mode
	IntrMask = XUARTPS_IXR_TOUT |	XUARTPS_IXR_PARITY | XUARTPS_IXR_FRAMING |
		XUARTPS_IXR_OVER | XUARTPS_IXR_TXEMPTY | XUARTPS_IXR_RXFULL | XUARTPS_IXR_RXOVR;
	XUartPs_SetInterruptMask(UartInstPtr, IntrMask);

	//Fifo Threshold set to 1
	XUartPs_SetFifoThreshold(&UartPs1, 1);

	//Receive timeout setting
	XUartPs_SetRecvTimeout(UartInstPtr, RecvTimeout);

}

/***********************************************************************************************************
 * @brief:	Send data with the PS UART, values 0~65535
 * @param:	UartInstPtr		UART Object
 * @param:	data			Data
 * @return:	None
 * Sample:	PS_Uart_SendData(&UartPs,12345); //Send data 12345
***********************************************************************************************************/
void PS_Uart_SendData(XUartPs *UartInstPtr,uint32_t data)
{
	uint8_t SendData[2];
	int data_H,data_L;
	data_H = data>>8;
	data_L = data&0x00ff;
	if(data_H == 0)//If the high bits are 0
	{
		SendData[0] = data;
		XUartPs_Send(UartInstPtr, SendData, 1);
	}
	else
	{
		SendData[0] = data_H;
		SendData[1] = data_L;
		XUartPs_Send(UartInstPtr, SendData, 2);
	}
}

/***********************************************************************************************************
 * @brief:	Send a string with the PS UART
 * @param:	UartInstPtr		UART Object
 * @param:	str				String address
 * @return:	None
 * Sample:	PS_Uart_SendString(&UartPs,"1234567"); //7 bytes sent
***********************************************************************************************************/
void PS_Uart_SendString(XUartPs *UartInstPtr, char *str)
{
	XUartPs_Send(UartInstPtr, (uint8_t *)str, strlen(str));
}

/***********************************************************************************************************
 * @brief:	Receive data with the PS UART
 * @param:	UartInstPtr		UART Object
 * @param:	Buffer			Receive buffer
 * @param:	Len				Receive length
 * @return:	None
 * Sample:	PS_Uart_RecvData(&UartPs, RecvBuffer,2);Receive two bytes into RecvBuffer
***********************************************************************************************************/
void PS_Uart_RecvData(XUartPs *UartInstPtr, uint8_t *Buffer,uint32_t Len)
{
	XUartPs_Recv(UartInstPtr, Buffer, Len);
}

